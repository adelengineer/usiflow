import 'package:drift/drift.dart';

import 'commun.dart';

/// Historique : chaque action (qui, quoi, quand, sur quoi, depuis quel appareil).
/// AJOUT seulement : rien n'est jamais effacé ni modifié (§ 7 Traçabilité).
@TableIndex(name: 'idx_historique_piece', columns: {#pieceId, #horodatage})
@TableIndex(name: 'idx_historique_entite', columns: {#entite, #entiteId})
@TableIndex(name: 'idx_historique_utilisateur', columns: {#utilisateurId})
@TableIndex(name: 'idx_historique_rev', columns: {#rev})
class Historiques extends Table with ColonnesSync {
  @override
  String get tableName => 'historique';

  TextColumn get pieceId => text().nullable()();

  /// Table concernée (`piece`, `utilisateur`, `role`, …) et id de la ligne.
  TextColumn get entite => text()();
  TextColumn get entiteId => text().nullable()();
  TextColumn get utilisateurId => text().nullable()();
  TextColumn get appareilId => text().nullable()();

  /// Action (code stable, traduit à l'affichage) : `creation`, `modification`, `archivage`…
  TextColumn get action => text()();

  /// `avance`, `retour`, `correction`, `creation`, `modification`, `systeme`.
  TextColumn get type => text()();
  TextColumn get etapeAvant => text().nullable()();
  TextColumn get etapeApres => text().nullable()();
  TextColumn get motif => text().nullable()();

  /// Détails libres (JSON).
  TextColumn get details => text().nullable()();
  DateTimeColumn get horodatage => dateTime()();
}

// ---- Tables LOCALES (jamais synchronisées) ----

/// File d'attente des écritures faites hors ligne, à envoyer au Serveur.
class SyncFileAttente extends Table {
  @override
  String get tableName => 'sync_file_attente';

  IntColumn get seq => integer().autoIncrement()();
  TextColumn get nomTable => text()();
  TextColumn get ligneId => text()();
  TextColumn get donnees => text()();
  DateTimeColumn get creeLe => dateTime()();
  IntColumn get tentatives => integer().withDefault(const Constant(0))();

  /// v15 — R7 : utilisateur connecté sur l'appareil quand la ligne a été écrite
  /// (`sync_etat.utilisateur_session`), pour que le Serveur vérifie SES droits.
  TextColumn get utilisateurId => text().nullable()();
}

/// État de synchronisation local (clé → valeur) :
/// `est_serveur`, `rev_courante` (Serveur), `derniere_rev_recue` (appareil)…
class SyncEtat extends Table {
  @override
  String get tableName => 'sync_etat';

  TextColumn get cle => text()();
  TextColumn get valeur => text()();

  @override
  Set<Column<Object>> get primaryKey => {cle};
}
