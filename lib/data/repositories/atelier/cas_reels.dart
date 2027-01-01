part of '../atelier_repository.dart';

/// Cas réels de l'atelier : FIN par erreur, 1ère pièce, urgence, transfert, relève, problème.
extension CasReelsAtelier on AtelierRepository {
  // ---------------------------------------------------------------- Cas réels (v9)
  /// L'ouvrier a appuyé sur FIN par erreur : tant que le contrôle n'a rien décidé
  /// après cette FIN, il reprend le travail (la FIN est annulée, rien n'est effacé :
  /// la ligne est marquée supprimée et l'action est dans l'historique).
  Future<void> annulerFin(String affectationId, {required Acteur acteur}) => db.transaction(() async {
    final a = await _affectation(affectationId);
    if (a.statut != 'terminee') throw const FluxException(ErreurFlux.pasEnCours);
    final f =
        await (db.select(db.pointages)
              ..where((x) => x.affectationId.equals(affectationId) & x.supprime.equals(false))
              ..orderBy([(x) => OrderingTerm.desc(x.horodatage)])
              ..limit(1))
            .getSingleOrNull();
    if (f == null || f.type != 'fin') throw const FluxException(ErreurFlux.pasEnCours);
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    final p = await flux.piece(op.pieceId);
    // Un contrôle a déjà été fait depuis cette FIN : seul le responsable peut revenir (Retour arrière).
    final ctl = await db
        .customSelect(
          'SELECT 1 FROM controle WHERE piece_id = ?1 AND supprime = 0 AND julianday(date) >= julianday(?2) LIMIT 1',
          variables: [Variable.withString(p.id), Variable.withString(f.horodatage.toIso8601String())],
        )
        .getSingleOrNull();
    if (ctl != null || (p.etapeActuelle != EtapeCode.fabrication.name && p.etapeActuelle != EtapeCode.controle.name)) {
      throw const FluxException(ErreurFlux.dejaControlee);
    }
    final now = horloge.maintenant();
    await (db.update(db.pointages)..where((x) => x.id.equals(f.id))).write(
      PointagesCompanion(supprime: const Value(true), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await _pointer(a, 'reprise', acteur, saisie: acteur.utilisateurId != a.ouvrierId, note: 'fin_annulee');
    await (db.update(db.affectations)..where((x) => x.id.equals(a.id))).write(
      AffectationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    // L'opération (et les suivantes) ne sont plus finies.
    await (db.update(db.operations)
          ..where((o) => o.pieceId.equals(p.id) & o.ordre.isBiggerOrEqualValue(op.ordre) & o.statut.equals('terminee')))
        .write(OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
    final ops = await flux.operations(p.id);
    if (ops.isNotEmpty && ops.last.id == op.id && !a.retouche) {
      await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
        PiecesCompanion(
          quantiteFaite: Value(await faitePieceBornee(p.id, op.id, acteur)),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
    }
    if (p.etapeActuelle == EtapeCode.controle.name) {
      await flux.revenirEnFabrication(p.id, acteur: acteur, motif: 'fin_annulee');
    }
    await historique.journaliser(
      acteur: acteur,
      entite: 'affectation',
      entiteId: a.id,
      pieceId: p.id,
      action: 'fin_annulee',
      details: {'quantite': f.quantiteFaite},
    );
  });

  // ------------------------------------------------ Contrôle de la 1ère pièce
  /// L'ouvrier a fait la 1ère pièce : la machine s'arrête (pause « attente contrôle »)
  /// et le contrôleur reçoit la demande.
  Future<void> premierePrete(String affectationId, {required Acteur acteur}) => db.transaction(() async {
    final a = await _affectation(affectationId);
    final d = await _dernier(affectationId);
    if (d != 'debut' && d != 'reprise' && d != 'reglage') throw const FluxException(ErreurFlux.pasEnCours);
    final motif = await (db.select(db.motifs)..where((m) => m.type.equals('pause') & m.code.equals('attente_controle'))).getSingleOrNull();
    // Depuis le PC (ouvrier sans téléphone) : le temps reste celui de l'ouvrier.
    final bureau = acteur.utilisateurId != a.ouvrierId;
    await _pointer(
      a,
      'pause',
      acteur,
      motifPauseId: motif?.id,
      note: 'premiere_piece',
      saisie: bureau,
      source: bureau ? PointageBureau.sourcePc : null,
    );
    final now = horloge.maintenant();
    await (db.update(db.affectations)..where((x) => x.id.equals(a.id))).write(
      AffectationsCompanion(premiereStatut: const Value('attente'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    await notifications.envoyer(
      type: TypeNotification.premiere,
      pieceId: op.pieceId,
      affectationId: a.id,
      texte: op.description,
      acteur: acteur,
    );
    await historique.journaliser(acteur: acteur, entite: 'affectation', entiteId: a.id, pieceId: op.pieceId, action: 'premiere_prete');
  });

  /// Le contrôleur valide (la série continue) ou refuse (avec le motif : l'ouvrier
  /// corrige et renvoie une 1ère pièce) la 1ère pièce.
  Future<void> validerPremiere(
    String affectationId, {
    required bool conforme,
    String? motifId,
    String? motifTexte,
    required Acteur acteur,
  }) => db.transaction(() async {
    final a = await _affectation(affectationId);
    if (a.premiereStatut != 'attente') throw const FluxException(ErreurFlux.pasEnCours);
    if (!conforme && motifId == null && (motifTexte == null || motifTexte.trim().isEmpty)) {
      throw const FluxException(ErreurFlux.motifObligatoire);
    }
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    final now = horloge.maintenant();
    await db
        .into(db.controles)
        .insert(
          ControlesCompanion.insert(
            pieceId: op.pieceId,
            controleurId: acteur.utilisateurId ?? '',
            resultat: conforme ? 'conforme' : 'non_conforme',
            motifId: Value(motifId),
            motifTexte: Value(motifTexte?.trim().isEmpty ?? true ? null : motifTexte!.trim()),
            quantiteControlee: 1,
            quantiteRejetee: Value(conforme ? 0 : 1),
            mode: '100',
            date: now,
            type: const Value('premiere'),
            operationId: Value(op.id),
            affectationId: Value(a.id),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await (db.update(db.affectations)..where((x) => x.id.equals(a.id))).write(
      AffectationsCompanion(
        premiereStatut: Value(conforme ? 'validee' : 'refusee'),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    String? texte = motifTexte;
    if (!conforme && motifId != null) {
      final m = await (db.select(db.motifs)..where((x) => x.id.equals(motifId))).getSingleOrNull();
      texte = [m?.libelle ?? m?.code, motifTexte].whereType<String>().where((x) => x.trim().isNotEmpty).join(' · ');
    }
    if (a.ouvrierId != null) {
      await notifications.envoyer(
        type: conforme ? TypeNotification.premiereValidee : TypeNotification.premiereRefusee,
        destinataireId: a.ouvrierId,
        pieceId: op.pieceId,
        affectationId: a.id,
        texte: conforme ? op.description : texte,
        acteur: acteur,
      );
    }
    // La demande au bureau est traitée.
    await (db.update(db.notificationsAtelier)
          ..where((n) => n.affectationId.equals(a.id) & n.type.equals(TypeNotification.premiere) & n.lu.equals(false)))
        .write(NotificationsAtelierCompanion(lu: const Value(true), statut: const Value('traite'), updatedAt: Value(now)));
    await historique.journaliser(
      acteur: acteur,
      entite: 'affectation',
      entiteId: a.id,
      pieceId: op.pieceId,
      action: conforme ? 'premiere_validee' : 'premiere_refusee',
      motif: motifId ?? motifTexte,
    );
  });

  /// 1ères pièces qui attendent le contrôleur.
  Stream<List<TravailEnFile>> surveillerPremieresEnAttente() => db
      .customSelect("${AtelierRepository._selectTravail} AND a.premiere_statut = 'attente' ORDER BY a.updated_at", readsFrom: _tables)
      .watch()
      .map((rows) => [for (final r in rows) _travail(r)]);

  // ------------------------------------------------ Urgence, transfert, relève
  /// Interrompre pour une urgence : le travail en cours est arrêté avec la quantité
  /// déjà faite ; le RESTE retourne dans la file de la même machine, juste après le
  /// premier travail en attente (l'urgence mise « en premier »).
  Future<String?> interrompre(String affectationId, {required int quantiteFaite, required Acteur acteur}) => db.transaction(() async {
    final a = await _affectation(affectationId);
    if (a.statut != 'en_cours') throw const FluxException(ErreurFlux.pasEnCours);
    if (quantiteFaite < 0 || quantiteFaite > a.quantite) throw const FluxException(ErreurFlux.quantiteInvalide);
    await fin(affectationId, quantite: quantiteFaite, acteur: acteur, saisie: true, note: 'interruption', source: 'pc');
    final reste = a.quantite - quantiteFaite;
    String? id;
    if (reste > 0 && await _enFabrication(a)) {
      id = await _copier(a, quantite: reste, acteur: acteur);
      // Juste après le premier travail en attente de la machine (l'urgence).
      final file =
          await (db.select(db.affectations)
                ..where((x) => x.machineId.equals(a.machineId) & x.supprime.equals(false) & x.statut.isIn(['en_file', 'en_cours']))
                ..orderBy([(x) => OrderingTerm.asc(x.rangFile)]))
              .get();
      final nouveau = file.firstWhere((x) => x.id == id);
      final liste = [...file]..removeWhere((x) => x.id == id);
      final pos = liste.where((x) => x.statut == 'en_cours').length + (liste.any((x) => x.statut == 'en_file') ? 1 : 0);
      liste.insert(pos.clamp(0, liste.length), nouveau);
      await _renumeroter(liste, acteur);
    }
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    if (a.ouvrierId != null) {
      await notifications.envoyer(
        type: TypeNotification.interruption,
        destinataireId: a.ouvrierId,
        pieceId: op.pieceId,
        affectationId: a.id,
        texte: '$quantiteFaite / ${a.quantite}',
        acteur: acteur,
      );
    }
    await historique.journaliser(
      acteur: acteur,
      entite: 'affectation',
      entiteId: a.id,
      pieceId: op.pieceId,
      action: 'interruption_urgence',
      details: {'faite': quantiteFaite, 'reste': reste},
    );
    return id;
  });

  /// Nouvelle affectation (même opération) pour [quantite], à la fin de la file de
  /// [machineId] (par défaut la même machine), pour [ouvrierId] (par défaut le même).
  Future<String> _copier(Affectation a, {required int quantite, String? machineId, String? ouvrierId, required Acteur acteur}) async {
    final now = horloge.maintenant();
    final m = machineId ?? a.machineId;
    final dernierRang = await db
        .customSelect(
          "SELECT IFNULL(MAX(rang_file), 0) AS r FROM affectation WHERE machine_id = ?1 AND supprime = 0 AND statut IN ('en_file','en_cours')",
          variables: [Variable.withString(m)],
        )
        .getSingle();
    return (await db
            .into(db.affectations)
            .insertReturning(
              AffectationsCompanion.insert(
                operationId: a.operationId,
                lotId: Value(a.lotId),
                machineId: m,
                ouvrierId: Value(ouvrierId ?? a.ouvrierId),
                quantite: quantite,
                rangFile: dernierRang.read<int>('r') + 1,
                retouche: Value(a.retouche),
                // 1ère pièce déjà validée : la série continue sans nouvelle demande.
                premiereStatut: Value(a.premiereStatut == 'validee' ? 'validee' : null),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ),
            ))
        .id;
  }

  Future<void> _renumeroter(List<Affectation> liste, Acteur acteur) async {
    final now = horloge.maintenant();
    for (var k = 0; k < liste.length; k++) {
      if (liste[k].rangFile != k + 1) {
        await (db.update(db.affectations)..where((x) => x.id.equals(liste[k].id))).write(
          AffectationsCompanion(rangFile: Value(k + 1), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
    }
  }

  Future<void> _verifierPoste(String machineId, String ouvrierId) async {
    final machine = await (db.select(db.machines)..where((m) => m.id.equals(machineId))).getSingle();
    if (machine.statut == 'en_panne') throw const FluxException(ErreurFlux.machineEnPanne);
    final habilite = await (db.select(
      db.utilisateurMachines,
    )..where((l) => l.utilisateurId.equals(ouvrierId) & l.machineId.equals(machineId) & l.supprime.equals(false))).getSingleOrNull();
    if (habilite == null) throw const FluxException(ErreurFlux.ouvrierNonHabilite);
  }

  /// Transférer un travail à un autre ouvrier (absent, parti, autre poste) et/ou une
  /// autre machine. Pas commencé : il change simplement de file. Commencé : son temps
  /// est fermé avec la quantité faite, le RESTE part chez le nouvel ouvrier (en tête
  /// de sa file). Les deux ouvriers sont prévenus.
  Future<String?> transferer(
    String affectationId, {
    required String ouvrierId,
    String? machineId,
    int quantiteFaite = 0,
    bool enTete = true,
    required Acteur acteur,
  }) => db.transaction(() async {
    final a = await _affectation(affectationId);
    if (a.statut != 'en_file' && a.statut != 'en_cours') throw const FluxException(ErreurFlux.affectationTerminee);
    final m = machineId ?? a.machineId;
    if (m == a.machineId && ouvrierId == a.ouvrierId) throw const FluxException(ErreurFlux.machineIdentique);
    await _verifierPoste(m, ouvrierId);
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    final now = horloge.maintenant();
    String? id;
    if (a.statut == 'en_file' && await _dernier(a.id) == null) {
      // Pas commencé : on change la file (fin de la file de la nouvelle machine).
      final dernierRang = await db
          .customSelect(
            "SELECT IFNULL(MAX(rang_file), 0) AS r FROM affectation WHERE machine_id = ?1 AND supprime = 0 AND statut IN ('en_file','en_cours')",
            variables: [Variable.withString(m)],
          )
          .getSingle();
      await (db.update(db.affectations)..where((x) => x.id.equals(a.id))).write(
        AffectationsCompanion(
          machineId: Value(m),
          ouvrierId: Value(ouvrierId),
          rangFile: Value(m == a.machineId ? a.rangFile : dernierRang.read<int>('r') + 1),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      id = a.id;
    } else {
      if (quantiteFaite < 0 || quantiteFaite > a.quantite) throw const FluxException(ErreurFlux.quantiteInvalide);
      await fin(a.id, quantite: quantiteFaite, acteur: acteur, saisie: true, note: 'transfert', source: 'pc');
      final reste = a.quantite - quantiteFaite;
      if (reste > 0 && await _enFabrication(a)) id = await _copier(a, quantite: reste, machineId: m, ouvrierId: ouvrierId, acteur: acteur);
    }
    if (id != null && enTete) await mettreEnPremier(id, acteur: acteur);
    final ouvrier = await (db.select(db.utilisateurs)..where((u) => u.id.equals(ouvrierId))).getSingleOrNull();
    if (a.ouvrierId != null && a.ouvrierId != ouvrierId) {
      await notifications.envoyer(
        type: TypeNotification.transfert,
        destinataireId: a.ouvrierId,
        pieceId: op.pieceId,
        affectationId: a.id,
        texte: ouvrier?.nom,
        acteur: acteur,
      );
    }
    if (id != null && ouvrierId != acteur.utilisateurId && ouvrierId != a.ouvrierId) {
      await notifications.envoyer(
        type: TypeNotification.transfert,
        destinataireId: ouvrierId,
        pieceId: op.pieceId,
        affectationId: id,
        acteur: acteur,
      );
    }
    await historique.journaliser(
      acteur: acteur,
      entite: 'affectation',
      entiteId: a.id,
      pieceId: op.pieceId,
      action: 'transfert',
      details: {'vers_ouvrier': ouvrierId, 'vers_machine': m, 'faite': quantiteFaite, if (id != null && id != a.id) 'nouvelle': id},
    );
    return id;
  });

  /// Déplacer toute la file d'une machine (ex. en panne) — ou les travaux choisis —
  /// vers une autre machine. Seuls les travaux PAS commencés bougent (un travail
  /// commencé se transfère : [transferer]). [ouvrierId] null : chacun garde son
  /// ouvrier (il doit être habilité sur la nouvelle machine).
  Future<int> deplacerFile(
    String machineSource, {
    required String machineCible,
    String? ouvrierId,
    List<String>? affectationIds,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (machineSource == machineCible) throw const FluxException(ErreurFlux.machineIdentique);
    final file =
        await (db.select(db.affectations)
              ..where((x) => x.machineId.equals(machineSource) & x.supprime.equals(false) & x.statut.equals('en_file'))
              ..orderBy([(x) => OrderingTerm.asc(x.rangFile)]))
            .get();
    var n = 0;
    for (final a in file) {
      if (affectationIds != null && !affectationIds.contains(a.id)) continue;
      if (await _dernier(a.id) != null) continue;
      final o = ouvrierId ?? a.ouvrierId;
      if (o == null) throw const FluxException(ErreurFlux.ouvrierNonHabilite);
      await transferer(a.id, ouvrierId: o, machineId: machineCible, enTete: false, acteur: acteur);
      n++;
    }
    return n;
  });

  /// Relève d'équipe : l'ouvrier de la nouvelle équipe prend le travail en cours sur
  /// une de SES machines. Le temps de l'équipe précédente est fermé avec sa quantité,
  /// le reste démarre aussitôt à son nom.
  Future<String?> prendreReleve(String affectationId, {required int quantiteFaitePrecedent, required Acteur acteur}) =>
      db.transaction(() async {
        final moi = acteur.utilisateurId;
        if (moi == null) throw const FluxException(ErreurFlux.ouvrierNonHabilite);
        final a = await _affectation(affectationId);
        final id = await transferer(affectationId, ouvrierId: moi, quantiteFaite: quantiteFaitePrecedent, acteur: acteur);
        if (id != null) await debut(id, acteur: acteur);
        final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
        await historique.journaliser(
          acteur: acteur,
          entite: 'affectation',
          entiteId: a.id,
          pieceId: op.pieceId,
          action: 'releve',
          details: {'faite_avant': quantiteFaitePrecedent},
        );
        return id;
      });

  /// Travaux EN COURS d'autres ouvriers sur les machines de [ouvrierId] (relève possible).
  Stream<List<TravailEnFile>> surveillerRelevesPossibles(String ouvrierId) => db
      .customSelect(
        "${AtelierRepository._selectTravail} AND a.statut = 'en_cours' AND IFNULL(a.ouvrier_id, '') <> ?1 "
        'AND a.machine_id IN (SELECT um.machine_id FROM utilisateur_machine um WHERE um.utilisateur_id = ?1 AND um.supprime = 0) '
        'ORDER BY m.nom',
        variables: [Variable.withString(ouvrierId)],
        readsFrom: {..._tables, db.utilisateurMachines},
      )
      .watch()
      .map((rows) => [for (final r in rows) _travail(r)]);

  // ------------------------------------------------ Problème signalé par l'ouvrier
  /// L'ouvrier signale un problème (plan faux, cote impossible, matière différente…) :
  /// le bureau le reçoit ; si la machine travaillait, elle passe en pause « attente ingénieur ».
  Future<String> signalerProbleme(String affectationId, {required String texte, String? photo, required Acteur acteur}) =>
      db.transaction(() async {
        if (texte.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
        final a = await _affectation(affectationId);
        final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
        final d = await _dernier(a.id);
        if (d == 'debut' || d == 'reprise' || d == 'reglage') {
          final motif = await (db.select(
            db.motifs,
          )..where((m) => m.type.equals('pause') & m.code.equals('attente_ingenieur'))).getSingleOrNull();
          await _pointer(a, 'pause', acteur, motifPauseId: motif?.id, note: 'probleme');
        }
        final id = await notifications.envoyer(
          type: TypeNotification.probleme,
          pieceId: op.pieceId,
          affectationId: a.id,
          texte: texte,
          photo: photo,
          acteur: acteur,
        );
        await historique.journaliser(
          acteur: acteur,
          entite: 'affectation',
          entiteId: a.id,
          pieceId: op.pieceId,
          action: 'probleme_signale',
          details: {'texte': texte.trim()},
        );
        return id;
      });
}
