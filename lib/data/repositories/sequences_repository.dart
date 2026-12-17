import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';

/// Séquences annuelles (CMD, BL, FAC). Émises par le Serveur uniquement.
///
/// [plancher] : dernier numéro connu HORS base (copie de protection, § 5
/// « حماية الترقيم بعد restauration ») ; après restauration d'une vieille
/// sauvegarde on repart du plus grand des deux, pour ne jamais réutiliser un numéro.
class SequencesRepository {
  SequencesRepository(this.db, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final Horloge horloge;

  /// Appelé (sans attendre) après chaque numéro émis : le Serveur y met à jour la copie
  /// de protection des séquences (voir `SauvegardeService`).
  static void Function()? apresEmission;

  Future<int> prochain(String serie, {int? annee, int plancher = 0}) async {
    final n = await _prochain(serie, annee: annee, plancher: plancher);
    // Hors de la transaction appelante (R13) : sinon la copie de protection est lue avec
    // une transaction déjà fermée et n'est jamais écrite. Drift attend la fin de la
    // transaction avant cette lecture : la copie voit le numéro validé.
    final rappel = apresEmission;
    if (rappel != null) Zone.root.run(rappel);
    return n;
  }

  Future<int> _prochain(String serie, {int? annee, int plancher = 0}) => db.transaction(() async {
    final a = annee ?? horloge.maintenant().toLocal().year;
    final s = await (db.select(db.sequences)..where((x) => x.serie.equals(serie) & x.annee.equals(a))).getSingleOrNull();
    final now = horloge.maintenant();
    if (s == null) {
      final n = (plancher > 0 ? plancher : 0) + 1;
      await db
          .into(db.sequences)
          .insert(SequencesCompanion.insert(serie: serie, annee: a, dernierNumero: Value(n), createdAt: Value(now), updatedAt: Value(now)));
      return n;
    }
    final n = (s.dernierNumero > plancher ? s.dernierNumero : plancher) + 1;
    await (db.update(
      db.sequences,
    )..where((x) => x.id.equals(s.id))).write(SequencesCompanion(dernierNumero: Value(n), updatedAt: Value(now)));
    return n;
  });

  /// Dernier numéro émis pour une série et une année (0 si aucun).
  Future<int> dernier(String serie, {required int annee}) async {
    final s = await (db.select(db.sequences)..where((x) => x.serie.equals(serie) & x.annee.equals(annee))).getSingleOrNull();
    return s?.dernierNumero ?? 0;
  }

  /// Reprise d'une numérotation existante (carnet papier, ancien logiciel) :
  /// on ne peut que MONTER, jamais redescendre (un numéro n'est jamais réutilisé).
  Future<bool> definirDernier(String serie, {required int annee, required int valeur}) => db.transaction(() async {
    final actuel = await dernier(serie, annee: annee);
    if (valeur <= actuel) return false;
    final now = horloge.maintenant();
    final n = await (db.update(db.sequences)..where((x) => x.serie.equals(serie) & x.annee.equals(annee))).write(
      SequencesCompanion(dernierNumero: Value(valeur), updatedAt: Value(now)),
    );
    if (n == 0) {
      await db
          .into(db.sequences)
          .insert(
            SequencesCompanion.insert(
              serie: serie,
              annee: annee,
              dernierNumero: Value(valeur),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }
    return true;
  });
}
