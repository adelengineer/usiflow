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

  Future<int> prochain(String serie, {int? annee, int plancher = 0}) => db.transaction(() async {
        final a = annee ?? horloge.maintenant().year;
        final s = await (db.select(db.sequences)..where((x) => x.serie.equals(serie) & x.annee.equals(a))).getSingleOrNull();
        final now = horloge.maintenant();
        if (s == null) {
          final n = (plancher > 0 ? plancher : 0) + 1;
          await db.into(db.sequences).insert(SequencesCompanion.insert(
              serie: serie, annee: a, dernierNumero: Value(n), createdAt: Value(now), updatedAt: Value(now)));
          return n;
        }
        final n = (s.dernierNumero > plancher ? s.dernierNumero : plancher) + 1;
        await (db.update(db.sequences)..where((x) => x.id.equals(s.id)))
            .write(SequencesCompanion(dernierNumero: Value(n), updatedAt: Value(now)));
        return n;
      });
}
