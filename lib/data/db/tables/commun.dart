import 'package:drift/drift.dart';

import '../../../core/util/ids.dart';

/// Colonnes présentes dans TOUTES les tables synchronisées.
///
/// * `id`         : UUID v7 créé sur l'appareil (hors ligne sans conflit).
/// * `created_at` / `updated_at` : dates UTC.
/// * `rev`        : révision attribuée par le Serveur à chaque écriture
///                  (compteur global). Les appareils demandent « tout ce qui
///                  a rev > ma dernière rev » : synchronisation incrémentale
///                  insensible aux écarts d'horloge des téléphones.
/// * `appareil_origine` : appareil qui a créé/modifié la ligne en dernier.
/// * `supprime`   : marque de suppression (tombstone) pour propager une
///                  suppression définitive aux appareils.
mixin ColonnesSync on Table {
  TextColumn get id => text().clientDefault(nouvelId)();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get updatedAt => dateTime().clientDefault(() => DateTime.now().toUtc())();
  IntColumn get rev => integer().withDefault(const Constant(0))();
  TextColumn get appareilOrigine => text().nullable()();
  BoolColumn get supprime => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
