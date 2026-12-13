import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import 'historique_repository.dart';

enum ErreurMatiere { nomVide, nomPris, prixInvalide }

class MatiereException implements Exception {
  const MatiereException(this.erreur);
  final ErreurMatiere erreur;
}

/// Matières (nuances) : nom, forme, dernier prix connu en DA par unité (kg ou m).
/// Aucun prix par défaut : l'atelier saisit les siens.
class MatieresRepository {
  MatieresRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  Stream<List<Matiere>> surveiller({bool inclureInactives = false}) => (db.select(db.matieres)
        ..where((m) => m.supprime.equals(false) & (inclureInactives ? const Constant(true) : m.actif.equals(true)))
        ..orderBy([(m) => OrderingTerm.desc(m.actif), (m) => OrderingTerm.asc(m.nom)]))
      .watch();

  Future<void> _verifier(String nom, double? prix, {String? sauf}) async {
    if (nom.trim().isEmpty) throw const MatiereException(ErreurMatiere.nomVide);
    if (prix != null && prix < 0) throw const MatiereException(ErreurMatiere.prixInvalide);
    final meme = await (db.select(db.matieres)
          ..where((m) => m.supprime.equals(false) & m.nom.lower().equals(nom.trim().toLowerCase())))
        .get();
    if (meme.any((m) => m.id != sauf)) throw const MatiereException(ErreurMatiere.nomPris);
  }

  Future<String> enregistrer({
    String? id,
    required String nom,
    String? forme,
    double? prixUnitaire,
    String unite = 'kg',
    required Acteur acteur,
  }) =>
      db.transaction(() async {
        await _verifier(nom, prixUnitaire, sauf: id);
        final now = horloge.maintenant();
        final f = forme == null || forme.trim().isEmpty ? null : forme.trim();
        if (id == null) {
          final r = await db.into(db.matieres).insertReturning(MatieresCompanion.insert(
                nom: nom.trim(),
                forme: Value(f),
                prixUnitaire: Value(prixUnitaire),
                unite: Value(unite),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ));
          await historique.journaliser(acteur: acteur, entite: 'matiere', entiteId: r.id, action: 'creation');
          return r.id;
        }
        await (db.update(db.matieres)..where((m) => m.id.equals(id))).write(MatieresCompanion(
          nom: Value(nom.trim()),
          forme: Value(f),
          prixUnitaire: Value(prixUnitaire),
          unite: Value(unite),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ));
        await historique.journaliser(acteur: acteur, entite: 'matiere', entiteId: id, action: 'modification');
        return id;
      });

  /// Désactiver = n'est plus proposée ; jamais effacée (achats et pièces y font référence).
  Future<void> definirActive(String id, bool actif, {required Acteur acteur}) async {
    await (db.update(db.matieres)..where((m) => m.id.equals(id))).write(
        MatieresCompanion(actif: Value(actif), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)));
    await historique.journaliser(acteur: acteur, entite: 'matiere', entiteId: id, action: actif ? 'reactivation' : 'desactivation');
  }
}
