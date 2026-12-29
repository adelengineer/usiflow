part of '../atelier_repository.dart';

/// Pointages hors horaires à vérifier et fiches suiveuses papier imprimées.
extension VerificationFichesAtelier on AtelierRepository {
  // ------------------------------------------------ Pointages à vérifier (horaires)
  static const _sqlAVerifier = '''
SELECT pt.*, p.id AS piece_id, u.nom AS ouvrier_nom, IFNULL(p.numero, '—') AS numero, p.designation, o.description AS operation, m.nom AS machine_nom,
  (SELECT p2.horodatage FROM pointage p2 WHERE p2.affectation_id = pt.affectation_id AND p2.supprime = 0
     AND p2.horodatage < pt.horodatage ORDER BY p2.horodatage DESC LIMIT 1) AS precedent
FROM pointage pt
JOIN affectation a ON a.id = pt.affectation_id JOIN operation o ON o.id = a.operation_id JOIN piece p ON p.id = o.piece_id
JOIN machine m ON m.id = a.machine_id LEFT JOIN utilisateur u ON u.id = pt.ouvrier_id
WHERE pt.supprime = 0 AND pt.a_verifier = 1
ORDER BY pt.horodatage DESC LIMIT 300''';

  /// Pointages hors horaires (« à vérifier »).
  Stream<List<PointageAVerifier>> surveillerAVerifier() => db
      .customSelect(_sqlAVerifier, readsFrom: {db.pointages, db.affectations, db.operations, db.pieces, db.machines, db.utilisateurs})
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            PointageAVerifier(
              pointage: db.pointages.map(r.data),
              ouvrier: r.readNullable<String>('ouvrier_nom') ?? '—',
              pieceId: r.read<String>('piece_id'),
              numero: r.read<String>('numero'),
              designation: r.read<String>('designation'),
              operation: r.read<String>('operation'),
              machine: r.read<String>('machine_nom'),
              precedent: switch (r.readNullable<String>('precedent')) {
                null => null,
                final h => DateTime.parse(h),
              },
            ),
        ],
      );

  /// Le pointage est juste (heures supplémentaires réelles…) : plus « à vérifier ».
  Future<void> validerPointage(String pointageId, {required Acteur acteur}) async {
    await (db.update(db.pointages)..where((x) => x.id.equals(pointageId))).write(
      PointagesCompanion(aVerifier: const Value(false), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(acteur: acteur, entite: 'pointage', entiteId: pointageId, action: 'pointage_valide');
    // J6 — un excédent vérifié (« oui, les pièces sont bien passées ») ne bloque plus la pièce.
    final pt = await (db.select(db.pointages)..where((x) => x.id.equals(pointageId))).getSingle();
    if ((pt.ecartFlux ?? 0) > 0) await _apresVerification(await _affectation(pt.affectationId), acteur);
  }

  /// Corrige l'heure d'un pointage : une NOUVELLE ligne remplace l'ancienne (qui reste,
  /// marquée supprimée, avec le lien vers sa correction).
  Future<void> corrigerPointage(String pointageId, {required DateTime horodatage, required Acteur acteur}) => db.transaction(() async {
    final pt = await (db.select(db.pointages)..where((x) => x.id.equals(pointageId))).getSingle();
    final now = horloge.maintenant();
    if (horodatage.isAfter(now)) throw const FluxException(ErreurFlux.horodatageInvalide);
    // Pas avant le pointage précédent ni après le suivant (même affectation).
    final voisins =
        await (db.select(db.pointages)
              ..where((x) => x.affectationId.equals(pt.affectationId) & x.supprime.equals(false) & x.id.equals(pt.id).not())
              ..orderBy([(x) => OrderingTerm.asc(x.horodatage)]))
            .get();
    final avant = voisins.where((x) => x.horodatage.isBefore(pt.horodatage)).lastOrNull;
    final apres = voisins.where((x) => !x.horodatage.isBefore(pt.horodatage)).firstOrNull;
    if ((avant != null && !horodatage.isAfter(avant.horodatage)) || (apres != null && !horodatage.isBefore(apres.horodatage))) {
      throw const FluxException(ErreurFlux.horodatageInvalide);
    }
    await (db.update(db.pointages)..where((x) => x.id.equals(pt.id))).write(
      PointagesCompanion(
        supprime: const Value(true),
        aVerifier: const Value(false),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await db
        .into(db.pointages)
        .insert(
          PointagesCompanion.insert(
            affectationId: pt.affectationId,
            ouvrierId: pt.ouvrierId,
            type: pt.type,
            motifPauseId: Value(pt.motifPauseId),
            horodatage: horodatage,
            quantiteFaite: Value(pt.quantiteFaite),
            quantiteRebut: Value(pt.quantiteRebut),
            motifRebut: Value(pt.motifRebut),
            note: Value(pt.note),
            corrigeLigneId: Value(pt.id),
            corrigeParId: Value(acteur.utilisateurId),
            source: const Value('pc'),
            saisiParId: Value(acteur.utilisateurId),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    final a = await _affectation(pt.affectationId);
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    await historique.journaliser(
      acteur: acteur,
      entite: 'pointage',
      entiteId: pt.id,
      pieceId: op.pieceId,
      action: 'pointage_corrige',
      details: {'avant': pt.horodatage.toIso8601String(), 'apres': horodatage.toIso8601String()},
    );
  });

  /// Fermer un travail resté ouvert (FIN oubliée) à l'heure réelle, avec sa quantité.
  Future<void> fermerOublie(String affectationId, {required DateTime horodatage, required int quantite, required Acteur acteur}) async {
    final dernier = await db
        .customSelect(
          'SELECT MAX(horodatage) AS h FROM pointage WHERE affectation_id = ?1 AND supprime = 0',
          variables: [Variable.withString(affectationId)],
        )
        .getSingle();
    final h = dernier.readNullable<String>('h');
    if (horodatage.isAfter(horloge.maintenant()) || (h != null && !horodatage.isAfter(DateTime.parse(h)))) {
      throw const FluxException(ErreurFlux.horodatageInvalide);
    }
    await fin(affectationId, quantite: quantite, acteur: acteur, horodatage: horodatage, saisie: true, note: 'fin_oubliee', source: 'pc');
  }

  // ---------------------------------------------------------------- Fiches papier
  /// Note l'impression des fiches suiveuses (« fiches non rendues » tant qu'elles ne sont pas saisies).
  Future<void> enregistrerImpressions(List<TravailEnFile> travaux, {String format = 'A5', required Acteur acteur}) => db.transaction(
    () async {
      final now = horloge.maintenant();
      for (final t in travaux) {
        // Réimpression : l'ancienne fiche en attente est remplacée, pas comptée deux fois.
        await (db.update(db.fichesImprimees)..where((f) => f.affectationId.equals(t.affectation.id) & f.statut.equals('en_attente'))).write(
          FichesImprimeesCompanion(statut: const Value('ignoree'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
        await db
            .into(db.fichesImprimees)
            .insert(
              FichesImprimeesCompanion.insert(
                pieceId: t.pieceId,
                affectationId: Value(t.affectation.id),
                ouvrierId: Value(t.affectation.ouvrierId),
                dateImpression: now,
                format: Value(format),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ),
            );
      }
    },
  );

  Future<void> _solderFiches(String affectationId, String statut, Acteur acteur) =>
      (db.update(db.fichesImprimees)..where((f) => f.affectationId.equals(affectationId) & f.statut.equals('en_attente'))).write(
        FichesImprimeesCompanion(statut: Value(statut), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)),
      );

  /// Affectations dont une fiche papier imprimée attend d'être saisie.
  Stream<Set<String>> surveillerFichesEnAttente() =>
      (db.select(db.fichesImprimees)..where((f) => f.statut.equals('en_attente') & f.supprime.equals(false) & f.affectationId.isNotNull()))
          .watch()
          .map((l) => {for (final f in l) f.affectationId!});
}
