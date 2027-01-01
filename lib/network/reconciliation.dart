import 'package:drift/drift.dart';

import '../core/util/horloge.dart';
import '../data/db/database.dart';
import '../data/repositories/atelier_repository.dart';
import '../data/repositories/flux_repository.dart';
import '../data/repositories/historique_repository.dart';
import '../data/repositories/notifications_repository.dart';
import '../domain/etapes.dart';

/// Codes du texte d'une notification [TypeNotification.conflitSynchro] (traduits à l'affichage).
abstract final class CodeConflit {
  /// Travail pointé (DÉBUT/FIN) hors ligne sur une affectation que le bureau avait retirée.
  static const travailSurRetiree = 'travail_sur_retiree';

  /// « FIN par erreur » arrivée après le contrôle (ou une autre étape) : refusée.
  static const finAnnuleeRefusee = 'fin_annulee_refusee';

  /// Deux FIN pour la même affectation (téléphone + fiche papier) : une seule est gardée.
  static const finDoublon = 'fin_doublon';

  /// Paiements de deux appareils hors ligne : le BL est payé plus que son montant.
  static const tropPercu = 'trop_percu';

  /// R7 — modification d'un poste refusée : l'utilisateur n'en a pas le droit
  /// (`droits_refuses:paiement|prix|facture|nom`).
  static const droitsRefuses = 'droits_refuses';
}

/// Côté Serveur, après un envoi d'appareil (simulation d'atelier 2026-12-16).
///
/// Les appareils travaillent hors ligne sur une copie : ils ne voient pas ce que font
/// les autres. Le Serveur ne fait donc PAS confiance à l'état calculé par un appareil
/// (étape de la pièce, quantité faite, opération terminée) ; il le recalcule à partir
/// des faits reçus (pointages DÉBUT/FIN, paiements) et signale au bureau les conflits
/// au lieu de les écraser en silence.
class ReconciliationServeur {
  ReconciliationServeur(this.db, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme() {
    historique = HistoriqueRepository(db, horloge: this.horloge);
    flux = FluxRepository(db, historique, horloge: this.horloge);
    atelier = AtelierRepository(db, historique, flux, horloge: this.horloge);
    notifications = NotificationsRepository(db, historique, horloge: this.horloge);
  }

  final AppDatabase db;
  final Horloge horloge;
  late final HistoriqueRepository historique;
  late final FluxRepository flux;
  late final AtelierRepository atelier;
  late final NotificationsRepository notifications;

  /// Réconcilie ce que l'appareil vient d'envoyer. Renvoie les lignes (affectation,
  /// opération, pièce, pointage) dont la version du Serveur doit repartir à l'appareil.
  Future<Map<String, List<Map<String, Object?>>>> apresEnvoi({
    required Set<String> affectationIds,
    required Set<String> pieceIds,
    required Set<String> livraisonIds,
    required String appareilId,
  }) async {
    final pieces = {...pieceIds};
    for (final a in affectationIds) {
      final r = await db
          .customSelect(
            'SELECT op.piece_id AS p FROM affectation a JOIN operation op ON op.id = a.operation_id WHERE a.id = ?1',
            variables: [Variable.withString(a)],
          )
          .getSingleOrNull();
      if (r != null) pieces.add(r.read<String>('p'));
    }
    for (final a in affectationIds) {
      await db.transaction(() => _affectation(a, appareilId));
    }
    for (final p in pieces) {
      await db.transaction(() => _piece(p, appareilId));
    }
    for (final l in livraisonIds) {
      await db.transaction(() => _tropPercu(l, appareilId));
    }
    // La vérité du Serveur repart à l'appareil (il ne garde pas un état calculé seul).
    final retour = <String, List<Map<String, Object?>>>{};
    Future<void> ajouter(String table, String sql, List<String> ids) async {
      if (ids.isEmpty) return;
      final rows = await db
          .customSelect(
            'SELECT * FROM $table WHERE $sql IN (${List.filled(ids.length, '?').join(', ')})',
            variables: [for (final i in ids) Variable.withString(i)],
          )
          .get();
      if (rows.isNotEmpty) (retour[table] ??= []).addAll([for (final r in rows) Map<String, Object?>.from(r.data)]);
    }

    final ps = pieces.toList();
    await ajouter('piece', 'id', ps);
    await ajouter('operation', 'piece_id', ps);
    final affs = [
      for (final r
          in await db
              .customSelect(
                'SELECT a.id FROM affectation a JOIN operation op ON op.id = a.operation_id WHERE op.piece_id IN (${List.filled(ps.length, '?').join(', ')})',
                variables: [for (final p in ps) Variable.withString(p)],
              )
              .get())
        r.read<String>('id'),
    ];
    if (ps.isNotEmpty) await ajouter('affectation', 'id', affs);
    await ajouter('pointage', 'affectation_id', affectationIds.toList());
    return retour;
  }

  Acteur _acteur(String appareilId, [String? utilisateurId]) => Acteur(utilisateurId: utilisateurId, appareilId: appareilId);

  Future<List<Pointage>> _pointages(String affectationId, {bool supprimes = false}) =>
      (db.select(db.pointages)
            ..where((x) => x.affectationId.equals(affectationId) & (supprimes ? const Constant(true) : x.supprime.equals(false)))
            ..orderBy([(x) => OrderingTerm.asc(x.horodatage), (x) => OrderingTerm.asc(x.createdAt)]))
          .get();

  Future<void> _supprimerPointage(String id, {String? note}) => (db.update(db.pointages)..where((x) => x.id.equals(id))).write(
    PointagesCompanion(
      supprime: const Value(true),
      note: note == null ? const Value.absent() : Value(note),
      updatedAt: Value(horloge.maintenant()),
    ),
  );

  Future<void> conflit(String code, {String? pieceId, String? affectationId, String? arg, required String appareilId}) async {
    final texte = arg == null ? code : '$code:$arg';
    final deja =
        await (db.select(db.notificationsAtelier)
              ..where(
                (n) =>
                    n.type.equals(TypeNotification.conflitSynchro) &
                    n.texte.equals(texte) &
                    (affectationId == null ? const Constant(true) : n.affectationId.equals(affectationId)),
              )
              ..limit(1))
            .getSingleOrNull();
    if (deja != null) return;
    await notifications.envoyer(
      type: TypeNotification.conflitSynchro,
      pieceId: pieceId,
      affectationId: affectationId,
      texte: texte,
      acteur: _acteur(appareilId),
    );
  }

  /// Travail pointé (en partie) par le bureau : la suite des pointages doit rester possible
  /// (début → pause → reprise → fin). Une ligne du téléphone qui n'y entre pas (deuxième
  /// DÉBUT, PAUSE ou FIN après la FIN du bureau) est écartée : ni temps ni quantité comptés
  /// deux fois, et un travail terminé par le bureau ne se rouvre pas. Vrai si écarté.
  Future<bool> _prioriteBureau(String affectationId, String appareilId) async {
    final pts = await _pointages(affectationId);
    bool duPc(Pointage x) => x.source == PointageBureau.sourcePc;
    if (!pts.any(duPc)) return false;
    final aEcarter = <String>{};
    final finPc = pts.where((x) => x.type == 'fin' && duPc(x)).lastOrNull;
    // Poste hors ligne qui envoie sa FIN alors que le Serveur avait déjà celle du
    // téléphone (pièce peut-être déjà contrôlée) : la première arrivée reste.
    final dejaFinie = pts.any((x) => x.type == 'fin' && !duPc(x) && x.appareilOrigine != appareilId);
    if (finPc != null && finPc.appareilOrigine == appareilId && dejaFinie) {
      aEcarter.addAll([
        for (final x in pts)
          if (duPc(x) && x.appareilOrigine == appareilId) x.id,
      ]);
    } else if (finPc != null) {
      for (final x in pts) {
        if (duPc(x)) continue;
        if (x.type == 'fin' || x.horodatage.isAfter(finPc.horodatage)) aEcarter.add(x.id);
      }
    }
    Pointage? avant;
    var marche = false;
    for (final x in pts) {
      if (aEcarter.contains(x.id)) continue;
      final ouvre = x.type == 'debut' || x.type == 'reprise' || x.type == 'reglage';
      // RÉGLAGE puis DÉBUT : suite normale.
      final double = ouvre && marche && !(avant?.type == 'reglage' && x.type == 'debut');
      final pauseDePlus = x.type == 'pause' && !marche;
      if (double || pauseDePlus) {
        if (!duPc(x)) {
          aEcarter.add(x.id);
          continue;
        }
        if (avant != null && !duPc(avant)) aEcarter.add(avant.id);
      }
      avant = x;
      if (ouvre) marche = true;
      if (x.type == 'pause' || x.type == 'fin') marche = false;
    }
    for (final id in aEcarter) {
      await _supprimerPointage(id, note: 'doublon');
    }
    return aEcarter.isNotEmpty;
  }

  /// Une affectation : FIN en double, « FIN par erreur » trop tardive, travail sur une
  /// affectation retirée, puis statut déduit des pointages (le temps réel fait foi,
  /// pas l'heure de l'appareil).
  Future<void> _affectation(String id, String appareilId) async {
    final a = await (db.select(db.affectations)..where((x) => x.id.equals(id))).getSingleOrNull();
    if (a == null) return;
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    final p = await flux.piece(op.pieceId);

    // Le bureau a pointé à la place de l'ouvrier (téléphone éteint) puis le téléphone
    // revient avec ses propres pointages : ceux du bureau font foi.
    if (await _prioriteBureau(id, appareilId)) {
      await conflit(CodeConflit.finDoublon, pieceId: p.id, affectationId: id, appareilId: appareilId);
    }

    // B2 — deux FIN valides : on garde celle du téléphone (heure réelle), sinon la première.
    var pts = await _pointages(id);
    final fins = pts.where((x) => x.type == 'fin').toList();
    if (fins.length > 1) {
      final garde = fins.firstWhere((x) => x.source != 'fiche_suiveuse', orElse: () => fins.first);
      for (final f in fins.where((x) => x.id != garde.id)) {
        await _supprimerPointage(f.id, note: 'doublon');
      }
      if (garde.source != 'fiche_suiveuse') {
        for (final d in pts.where((x) => x.source == 'fiche_suiveuse' && x.type != 'fin')) {
          await _supprimerPointage(d.id, note: 'doublon');
        }
      }
      await conflit(CodeConflit.finDoublon, pieceId: p.id, affectationId: id, appareilId: appareilId);
      pts = await _pointages(id);
    }

    // B11 — « FIN par erreur » faite hors ligne alors que le contrôle a déjà jugé.
    // La reprise « fin_annulee » la plus récente, sans FIN valide après elle (une pause
    // « problème signalé » peut la suivre).
    final iReprise = pts.lastIndexWhere((x) => x.type == 'reprise' && x.note == 'fin_annulee');
    final dernier = iReprise < 0 || pts.skip(iReprise + 1).any((x) => x.type == 'fin') ? null : pts[iReprise];
    if (dernier != null) {
      final annulees = (await _pointages(id, supprimes: true)).where((x) => x.supprime && x.type == 'fin').toList();
      final f = annulees.isEmpty ? null : annulees.last;
      final ctl = f == null
          ? null
          : await db
                .customSelect(
                  'SELECT 1 FROM controle WHERE piece_id = ?1 AND supprime = 0 AND julianday(date) >= julianday(?2) LIMIT 1',
                  variables: [Variable.withString(p.id), Variable.withString(f.horodatage.toIso8601String())],
                )
                .getSingleOrNull();
      final etapeOk = p.etapeActuelle == EtapeCode.fabrication.name || p.etapeActuelle == EtapeCode.controle.name;
      if (f != null && (ctl != null || !etapeOk)) {
        await (db.update(
          db.pointages,
        )..where((x) => x.id.equals(f.id))).write(PointagesCompanion(supprime: const Value(false), updatedAt: Value(horloge.maintenant())));
        await _supprimerPointage(dernier.id, note: 'fin_annulee_refusee');
        for (final x in pts.skip(iReprise + 1)) {
          await _supprimerPointage(x.id, note: 'fin_annulee_refusee');
        }
        await conflit(CodeConflit.finAnnuleeRefusee, pieceId: p.id, affectationId: id, appareilId: appareilId);
        pts = await _pointages(id);
      } else if (f != null) {
        // Annulation valable : l'opération (et les suivantes) ne sont plus finies.
        await (db.update(db.operations)
              ..where((o) => o.pieceId.equals(p.id) & o.ordre.isBiggerOrEqualValue(op.ordre) & o.statut.equals('terminee')))
            .write(OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(horloge.maintenant())));
        if (p.etapeActuelle == EtapeCode.controle.name) {
          await flux.revenirEnFabrication(p.id, acteur: _acteur(appareilId, dernier.ouvrierId), motif: 'fin_annulee');
        }
      }
    }

    final derive = switch (pts.isEmpty ? null : pts.last.type) {
      null => 'en_file',
      'fin' => 'terminee',
      _ => 'en_cours',
    };
    if (a.statut == 'retiree' || a.supprime) {
      // B3 / B8 — le bureau avait retiré ce travail, l'ouvrier l'a fait quand même :
      // son temps est gardé, le bureau décide (retirer l'autre affectation, etc.).
      if (derive != 'en_file') {
        await conflit(CodeConflit.travailSurRetiree, pieceId: p.id, affectationId: id, appareilId: appareilId);
      }
      return;
    }
    if (a.statut != derive) {
      // B4 — un changement du bureau (rang…) avec une heure plus récente ne fait plus perdre DÉBUT / FIN.
      await (db.update(
        db.affectations,
      )..where((x) => x.id.equals(id))).write(AffectationsCompanion(statut: Value(derive), updatedAt: Value(horloge.maintenant())));
    }
    if (derive != 'en_file') {
      await (db.update(db.operations)..where((o) => o.id.equals(op.id) & o.statut.equals('a_faire'))).write(
        OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(horloge.maintenant())),
      );
    }
  }

  /// B1 — la pièce : le Serveur, qui voit TOUTES les machines, termine les opérations
  /// finies, met à jour la quantité faite et passe la pièce au Contrôle.
  Future<void> _piece(String pieceId, String appareilId) async {
    await _blAnnuleEntreTemps(pieceId, appareilId);
    final p = await flux.piece(pieceId);
    if (p.etapeActuelle != EtapeCode.fabrication.name) {
      // F2 — FIN corrigée hors ligne alors que le reste a été refait ailleurs : la pièce
      // est déjà plus loin ; le surplus est seulement signalé (rien n'est recompté).
      final ops = await flux.operations(pieceId);
      if (ops.isNotEmpty) await atelier.faitePieceBornee(pieceId, ops.last.id, _acteur(appareilId));
      return;
    }
    final dernierCtl = await db
        .customSelect(
          "SELECT resultat FROM controle WHERE piece_id = ?1 AND supprime = 0 AND type = 'final' ORDER BY date DESC LIMIT 1",
          variables: [Variable.withString(pieceId)],
        )
        .getSingleOrNull();
    final retouche = dernierCtl?.read<String>('resultat') == 'non_conforme';
    final dernierOuvrier = await db
        .customSelect(
          "SELECT pt.ouvrier_id AS o FROM pointage pt JOIN affectation a ON a.id = pt.affectation_id JOIN operation op ON op.id = a.operation_id "
          "WHERE op.piece_id = ?1 AND pt.supprime = 0 AND pt.type = 'fin' ORDER BY pt.horodatage DESC LIMIT 1",
          variables: [Variable.withString(pieceId)],
        )
        .getSingleOrNull();
    final acteur = _acteur(appareilId, dernierOuvrier?.read<String>('o'));
    if (!retouche) {
      // J6 — Op.N qui a déclaré plus que Op.N-1 n'a donné (téléphones hors ligne).
      await atelier.reconcilierFlux(pieceId, acteur: acteur);
      await atelier.recalculerFabrication(pieceId, acteur: acteur);
      return;
    }
    await atelier.reprendreFabrication(pieceId, acteur: acteur);
  }

  /// Un poste hors ligne a encaissé un BL que le Serveur avait annulé entre-temps : sa copie de
  /// la pièce (« livrée », Archive) écraserait l'annulation, et la pièce ne serait jamais
  /// relivrée. Les BL ne se font que sur le Serveur : la quantité livrée vient d'eux.
  Future<void> _blAnnuleEntreTemps(String pieceId, String appareilId) async {
    final r = await db
        .customSelect(
          "SELECT IFNULL(SUM(CASE WHEN b.statut = 'valide' THEN l.quantite END), 0) AS q, "
          "IFNULL(SUM(CASE WHEN b.statut = 'valide' AND l.prix_unitaire = 0 THEN l.quantite END), 0) AS gratuites, "
          "IFNULL(SUM(b.statut = 'annule'), 0) AS annules, "
          '(SELECT IFNULL(SUM(r.quantite), 0) FROM retour_client r JOIN livraison b3 ON b3.id = r.livraison_id '
          "WHERE r.piece_id = ?1 AND r.supprime = 0 AND b3.statut = 'valide' AND r.decision <> 'avoir') AS revenues, "
          "(SELECT b2.numero_bl FROM livraison_ligne l2 JOIN livraison b2 ON b2.id = l2.livraison_id WHERE l2.piece_id = ?1 AND b2.statut = 'annule' "
          'ORDER BY b2.updated_at DESC LIMIT 1) AS bl '
          'FROM livraison_ligne l JOIN livraison b ON b.id = l.livraison_id WHERE l.piece_id = ?1 AND l.supprime = 0 AND b.supprime = 0',
          variables: [Variable.withString(pieceId)],
        )
        .getSingle();
    if (r.read<int>('annules') == 0) return;
    final p = await flux.piece(pieceId);
    final revenues = r.read<int>('revenues');
    final livree = (r.read<int>('q') - revenues).clamp(0, p.quantite);
    if (p.quantiteLivree <= livree) return;
    await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
      PiecesCompanion(
        quantiteLivree: Value(livree),
        quantiteSansFacture: Value((revenues - r.read<int>('gratuites')).clamp(0, p.quantite)),
        updatedAt: Value(horloge.maintenant()),
      ),
    );
    if (const ['paiement', 'archive'].contains(p.etapeActuelle)) {
      await flux.revenirA(
        pieceId,
        EtapeCode.livraison.name,
        acteur: _acteur(appareilId),
        motif: 'erreur',
        details: {'bl_annule': r.readNullable<String>('bl')},
      );
    }
  }

  /// B5 — deux appareils hors ligne ont encaissé le même BL : ce qui dépasse devient du
  /// crédit client (rien n'est perdu ni compté deux fois) et le bureau est prévenu.
  Future<void> _tropPercu(String livraisonId, String appareilId) async {
    final l = await (db.select(db.livraisons)..where((x) => x.id.equals(livraisonId))).getSingleOrNull();
    if (l == null) return;
    final r = await db
        .customSelect(
          // BL annulé entre-temps : il ne doit plus rien, tout ce qui a été payé devient du crédit.
          "SELECT CAST(CASE WHEN (SELECT statut FROM livraison WHERE id = ?1) = 'annule' THEN 0 ELSE "
          'IFNULL((SELECT SUM(quantite * IFNULL(prix_unitaire, 0)) FROM livraison_ligne WHERE livraison_id = ?1 AND supprime = 0), 0) '
          '- IFNULL((SELECT remise FROM livraison WHERE id = ?1), 0) END AS REAL) AS m, '
          "CAST(IFNULL((SELECT SUM(montant) FROM paiement WHERE livraison_id = ?1 AND supprime = 0 AND statut = 'valide'), 0) AS REAL) AS paye",
          variables: [Variable.withString(livraisonId)],
        )
        .getSingle();
    var surplus = r.read<double>('paye') - r.read<double>('m');
    if (surplus < 0.5) return;
    final total = surplus;
    final now = horloge.maintenant();
    // Les paiements les plus récents (hors utilisation de crédit) passent en crédit client.
    final paiements =
        await (db.select(db.paiements)
              ..where(
                (x) =>
                    x.livraisonId.equals(livraisonId) &
                    x.supprime.equals(false) &
                    x.statut.equals('valide') &
                    x.mode.equals('credit').not(),
              )
              ..orderBy([(x) => OrderingTerm.desc(x.createdAt)]))
            .get();
    for (final pa in paiements) {
      if (surplus < 0.5) break;
      if (pa.montant <= surplus + 0.005) {
        await (db.update(db.paiements)..where((x) => x.id.equals(pa.id))).write(
          PaiementsCompanion(
            livraisonId: const Value(null),
            factureId: const Value(null),
            note: Value('Trop-perçu ${l.numeroBl}'),
            updatedAt: Value(now),
          ),
        );
        surplus -= pa.montant;
      } else {
        final reste = double.parse((pa.montant - surplus).toStringAsFixed(2));
        await (db.update(
          db.paiements,
        )..where((x) => x.id.equals(pa.id))).write(PaiementsCompanion(montant: Value(reste), updatedAt: Value(now)));
        await db
            .into(db.paiements)
            .insert(
              PaiementsCompanion.insert(
                clientId: pa.clientId,
                montant: double.parse(surplus.toStringAsFixed(2)),
                date: pa.date,
                mode: pa.mode,
                note: Value('Trop-perçu ${l.numeroBl}'),
                echeance: Value(pa.echeance),
                chequeStatut: Value(pa.chequeStatut),
                groupeId: Value(pa.groupeId ?? pa.id),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(pa.appareilOrigine),
              ),
            );
        if (pa.groupeId == null) {
          await (db.update(db.paiements)..where((x) => x.id.equals(pa.id))).write(PaiementsCompanion(groupeId: Value(pa.id)));
        }
        surplus = 0;
      }
    }
    await conflit(
      CodeConflit.tropPercu,
      arg: '${total.toStringAsFixed(2)}|${l.numeroBl}',
      pieceId: null,
      affectationId: null,
      appareilId: appareilId,
    );
  }
}
