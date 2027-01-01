part of '../atelier_repository.dart';

/// Opérations faites hors atelier : envoi par lots, retour partiel, annulation.
extension SousTraitanceAtelier on AtelierRepository {
  // ---------------------------------------------------------------- Sous-traitance
  /// Opérations sous-traitées prêtes à partir (pièces envoyables > 0).
  Stream<List<PieceAAffecter>> surveillerAEnvoyer() => db
      .customSelect(AtelierRepository._sqlAAffecter(''), readsFrom: _tablesAAffecter)
      .watch()
      .map((rows) => AtelierRepository.aEnvoyer([for (final r in rows) _pieceAAffecter(r)]));

  /// Lots chez les sous-traitants (pas encore reçus), le retour prévu le plus proche d'abord.
  Stream<List<EnvoiSousTraitance>> surveillerEnvois() => db
      .customSelect(
        """
SELECT st.*, IFNULL(p.numero, '—') AS numero, p.designation, o.description AS op, IFNULL(o.nature, 'usinage') AS nature,
  cl.id AS client_id, cl.societe AS societe, IFNULL(p.delai, c.delai) AS delai_eff
FROM sous_traitance st
JOIN piece p ON p.id = st.piece_id JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
LEFT JOIN operation o ON o.id = st.operation_id
WHERE st.supprime = 0 AND st.statut = 'envoye'
ORDER BY CASE WHEN st.retour_prevu IS NULL THEN 1 ELSE 0 END, st.retour_prevu, st.date_sortie""",
        readsFrom: {db.sousTraitances, db.pieces, db.commandes, db.clients, db.operations},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            EnvoiSousTraitance(
              envoi: db.sousTraitances.map(r.data),
              numero: r.read<String>('numero'),
              designation: r.read<String>('designation'),
              operation: r.readNullable<String>('op') ?? '',
              nature: r.read<String>('nature'),
              clientId: r.read<String>('client_id'),
              societe: r.read<String>('societe'),
              delai: DateTime.parse(r.read<String>('delai_eff')),
            ),
        ],
      );

  /// Sous-traitants déjà utilisés (pour l'autocomplétion), du plus fréquent au moins fréquent.
  Future<List<String>> sousTraitantsConnus() async => [
    for (final r
        in await db
            .customSelect(
              'SELECT fournisseur AS f FROM ('
              'SELECT fournisseur FROM sous_traitance WHERE supprime = 0 '
              'UNION ALL SELECT fournisseur FROM operation WHERE supprime = 0 AND fournisseur IS NOT NULL) '
              "WHERE TRIM(fournisseur) <> '' GROUP BY LOWER(TRIM(fournisseur)) ORDER BY COUNT(*) DESC LIMIT 50",
            )
            .get())
      r.read<String>('f').trim(),
  ];

  /// Chez qui le dernier lot de cette opération est parti.
  Future<String?> dernierSousTraitant(String operationId) async =>
      (await (db.select(db.sousTraitances)
                ..where((s) => s.operationId.equals(operationId) & s.supprime.equals(false) & s.statut.equals('annule').not())
                ..orderBy([(s) => OrderingTerm.desc(s.dateSortie)])
                ..limit(1))
              .getSingleOrNull())
          ?.fournisseur;

  /// Envoie [quantite] pièces de l'opération [operationId] chez [fournisseur].
  Future<String> envoyerSousTraitance({
    required String pieceId,
    required String operationId,
    required String fournisseur,
    required int quantite,
    DateTime? retourPrevu,
    String? numeroBon,
    double? cout,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (fournisseur.trim().isEmpty) throw const FluxException(ErreurFlux.fournisseurObligatoire);
    final rows = await db
        .customSelect(
          AtelierRepository._sqlAAffecter('AND p.id = ?1'),
          variables: [Variable.withString(pieceId)],
          readsFrom: _tablesAAffecter,
        )
        .get();
    final ligne = AtelierRepository.aEnvoyer([for (final r in rows) _pieceAAffecter(r)])
        .where((x) => x.operationId == operationId)
        .firstOrNull;
    if (ligne == null) throw const FluxException(ErreurFlux.operationPrecedenteNonAffectee);
    if (quantite <= 0 || quantite > ligne.envoyables) throw const FluxException(ErreurFlux.depasseReste);
    final now = horloge.maintenant();
    final op = await (db.select(db.operations)..where((o) => o.id.equals(operationId))).getSingle();
    final id = await db
        .into(db.sousTraitances)
        .insertReturning(
          SousTraitancesCompanion.insert(
            pieceId: pieceId,
            operationId: Value(operationId),
            fournisseur: fournisseur.trim(),
            objet: Value(op.description),
            quantite: Value(quantite),
            dateSortie: now,
            retourPrevu: Value(retourPrevu),
            numeroBon: Value(numeroBon == null || numeroBon.trim().isEmpty ? null : numeroBon.trim()),
            cout: Value(cout),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    if (op.statut == 'a_faire') {
      await (db.update(db.operations)..where((o) => o.id.equals(op.id))).write(
        OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
    }
    await historique.journaliser(
      acteur: acteur,
      entite: 'sous_traitance',
      entiteId: id.id,
      pieceId: pieceId,
      action: 'sous_traitance_envoi',
      details: {'fournisseur': fournisseur.trim(), 'quantite': quantite, 'operation': op.description},
    );
    return id.id;
  });

  /// Réception d'un lot : [bonnes] reviennent conformes, [refusees] (défaut du
  /// sous-traitant) sont à renvoyer. Le reste encore chez lui reste « envoyé ».
  Future<void> recevoirSousTraitance(
    String envoiId, {
    required int bonnes,
    int refusees = 0,
    String? motifRefus,
    double? cout,
    DateTime? date,
    required Acteur acteur,
  }) => db.transaction(() async {
    final e = await (db.select(db.sousTraitances)..where((x) => x.id.equals(envoiId))).getSingle();
    if (e.statut != 'envoye') throw const FluxException(ErreurFlux.affectationTerminee);
    if (bonnes < 0 || refusees < 0 || bonnes + refusees == 0 || bonnes + refusees > e.quantite) {
      throw const FluxException(ErreurFlux.quantiteInvalide);
    }
    if (refusees > 0 && (motifRefus == null || motifRefus.trim().isEmpty)) throw const FluxException(ErreurFlux.motifObligatoire);
    final now = horloge.maintenant();
    final reste = e.quantite - bonnes - refusees;
    await (db.update(db.sousTraitances)..where((x) => x.id.equals(e.id))).write(
      SousTraitancesCompanion(
        statut: const Value('recu'),
        quantite: Value(bonnes + refusees),
        quantiteRecue: Value(bonnes),
        quantiteRejetee: Value(refusees),
        motifRejet: Value(refusees > 0 ? motifRefus!.trim() : null),
        cout: Value(cout ?? e.cout),
        dateRetour: Value(date ?? now),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    if (reste > 0) {
      // Retour partiel : le reste est toujours chez le sous-traitant.
      await db
          .into(db.sousTraitances)
          .insert(
            SousTraitancesCompanion.insert(
              pieceId: e.pieceId,
              operationId: Value(e.operationId),
              fournisseur: e.fournisseur,
              objet: Value(e.objet),
              quantite: Value(reste),
              dateSortie: e.dateSortie,
              retourPrevu: Value(e.retourPrevu),
              numeroBon: Value(e.numeroBon),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
    }
    await historique.journaliser(
      acteur: acteur,
      entite: 'sous_traitance',
      entiteId: e.id,
      pieceId: e.pieceId,
      action: 'sous_traitance_reception',
      motif: refusees > 0 ? motifRefus!.trim() : null,
      details: {'bonnes': bonnes, if (refusees > 0) 'refusees': refusees, if (reste > 0) 'reste_chez_fournisseur': reste},
    );
    await _apresSousTraitance(e.pieceId, e.operationId, acteur);
  });

  /// Annule un envoi (saisi par erreur, ou pièces revenues sans traitement).
  Future<void> annulerEnvoi(String envoiId, {required String motif, required Acteur acteur}) => db.transaction(() async {
    if (motif.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
    final e = await (db.select(db.sousTraitances)..where((x) => x.id.equals(envoiId))).getSingle();
    if (e.statut != 'envoye') throw const FluxException(ErreurFlux.affectationTerminee);
    final now = horloge.maintenant();
    await (db.update(db.sousTraitances)..where((x) => x.id.equals(e.id))).write(
      SousTraitancesCompanion(statut: const Value('annule'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'sous_traitance',
      entiteId: e.id,
      pieceId: e.pieceId,
      action: 'sous_traitance_annulee',
      motif: motif.trim(),
    );
  });

  /// Après un changement de quantité (commande modifiée, annulée) : opérations finies,
  /// quantité faite, passage au Contrôle si tout est fait.
  Future<void> recalculerFabrication(String pieceId, {required Acteur acteur}) async {
    final ops = await flux.operations(pieceId);
    await _apresSousTraitance(pieceId, ops.isEmpty ? null : ops.last.id, acteur);
  }

  /// La pièce (re)vient en Fabrication : si tout y est déjà fait, elle passe au Contrôle au
  /// lieu d'attendre sans que personne ne puisse l'affecter.
  Future<void> reprendreFabrication(String pieceId, {required Acteur acteur}) async {
    final ops = await flux.operations(pieceId);
    if (ops.isEmpty || !ops.any((o) => o.statut != 'a_faire')) return; // première fois
    final ctl = await db
        .customSelect(
          "SELECT resultat FROM controle WHERE piece_id = ?1 AND supprime = 0 AND type = 'final' ORDER BY date DESC LIMIT 1",
          variables: [Variable.withString(pieceId)],
        )
        .getSingleOrNull();
    if (ctl?.read<String>('resultat') == 'non_conforme') {
      // Retouche : finie seulement si l'opération rouverte l'est.
      await _terminerOperationsFinies(await flux.piece(pieceId), acteur);
      if ((await flux.operations(pieceId)).every((o) => o.statut == 'terminee')) await flux.avancer(pieceId, acteur: acteur);
      return;
    }
    await reconcilierFlux(pieceId, acteur: acteur);
    await recalculerFabrication(pieceId, acteur: acteur);
  }

  /// Après une réception : opérations finies, quantité faite, passage au Contrôle.
  Future<void> _apresSousTraitance(String pieceId, String? operationId, Acteur acteur) async {
    final p = await flux.piece(pieceId);
    await _terminerOperationsFinies(p, acteur);
    final ops = await flux.operations(pieceId);
    if (operationId != null && ops.isNotEmpty && ops.last.id == operationId) {
      await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
        PiecesCompanion(
          quantiteFaite: Value(await faitePieceBornee(pieceId, operationId, acteur)),
          updatedAt: Value(horloge.maintenant()),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
    }
    if (ops.every((o) => o.statut == 'terminee') && p.etapeActuelle == EtapeCode.fabrication.name) {
      await flux.avancer(pieceId, acteur: acteur);
    }
  }
}
