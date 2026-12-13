import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../domain/etapes.dart';
import '../db/database.dart';
import 'historique_repository.dart';

enum ErreurListe { libelleVide, etapeVerrouillee, ordreInterdit, doublon }

class ListeException implements Exception {
  const ListeException(this.erreur);
  final ErreurListe erreur;
  @override
  String toString() => 'ListeException(${erreur.name})';
}

/// Types de motifs modifiables dans Paramètres → Motifs.
enum TypeMotif {
  pause,
  rejet,
  retour,
  annulation;

  static TypeMotif? depuisCode(String c) {
    for (final t in values) {
      if (t.name == c) return t;
    }
    return null;
  }
}

/// Listes que l'atelier adapte sans programmation : étapes du flux et motifs.
class ListesRepository {
  ListesRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  // ---------------------------------------------------------------- étapes
  Stream<List<Etape>> surveillerEtapes() => (db.select(db.etapes)
        ..where((e) => e.supprime.equals(false))
        ..orderBy([(e) => OrderingTerm.asc(e.ordre)]))
      .watch();

  Future<List<Etape>> etapes() => surveillerEtapes().first;

  /// Nom personnalisé ; vide = nom traduit par défaut.
  Future<void> renommerEtape(String id, String? nom, {required Acteur acteur}) async {
    final n = (nom == null || nom.trim().isEmpty) ? null : nom.trim();
    await _ecrireEtape(id, EtapesCompanion(nom: Value(n)), acteur, 'renommage', {'nom': n});
  }

  /// Une étape verrouillée (Commande, Fabrication, Contrôle) reste obligatoire et visible.
  Future<void> definirObligatoire(String id, bool obligatoire, {required Acteur acteur}) async {
    final e = await _etape(id);
    if (!obligatoire && (EtapeCode.depuisCode(e.code)?.verrouillee ?? false)) {
      throw const ListeException(ErreurListe.etapeVerrouillee);
    }
    await _ecrireEtape(id, EtapesCompanion(obligatoire: Value(obligatoire)), acteur, 'obligatoire', {'valeur': obligatoire});
  }

  /// Masquer une étape = l'atelier ne l'utilise pas (ex. pas de Tarification séparée).
  Future<void> definirVisible(String id, bool visible, {required Acteur acteur}) async {
    final e = await _etape(id);
    if (!visible && (EtapeCode.depuisCode(e.code)?.verrouillee ?? false)) {
      throw const ListeException(ErreurListe.etapeVerrouillee);
    }
    await _ecrireEtape(
      id,
      EtapesCompanion(visible: Value(visible), obligatoire: visible ? const Value.absent() : const Value(false)),
      acteur,
      'visibilite',
      {'valeur': visible},
    );
  }

  /// Échange l'étape avec sa voisine ([sens] = -1 vers le haut, +1 vers le bas).
  /// Règles : Commande reste la première, Archive la dernière, Fabrication avant Contrôle.
  Future<void> deplacerEtape(String id, int sens, {required Acteur acteur}) => db.transaction(() async {
        final liste = await etapes();
        final i = liste.indexWhere((e) => e.id == id);
        final j = i + sens;
        if (i < 0 || j < 0 || j >= liste.length) throw const ListeException(ErreurListe.ordreInterdit);
        final nouvel = [...liste];
        nouvel[i] = liste[j];
        nouvel[j] = liste[i];
        final codes = [for (final e in nouvel) e.code];
        final ok = codes.first == EtapeCode.commande.name &&
            codes.last == EtapeCode.archive.name &&
            codes.indexOf(EtapeCode.fabrication.name) < codes.indexOf(EtapeCode.controle.name);
        if (!ok) throw const ListeException(ErreurListe.ordreInterdit);
        final now = horloge.maintenant();
        for (var k = 0; k < nouvel.length; k++) {
          if (nouvel[k].ordre != k + 1) {
            await (db.update(db.etapes)..where((e) => e.id.equals(nouvel[k].id))).write(EtapesCompanion(
              ordre: Value(k + 1),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ));
          }
        }
        await historique.journaliser(acteur: acteur, entite: 'etape', entiteId: id, action: 'deplacement', details: {'ordre': codes});
      });

  Future<Etape> _etape(String id) => (db.select(db.etapes)..where((e) => e.id.equals(id))).getSingle();

  Future<void> _ecrireEtape(String id, EtapesCompanion c, Acteur acteur, String action, Map<String, Object?> details) =>
      db.transaction(() async {
        await (db.update(db.etapes)..where((e) => e.id.equals(id)))
            .write(c.copyWith(updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)));
        await historique.journaliser(acteur: acteur, entite: 'etape', entiteId: id, action: action, details: details);
      });

  // ---------------------------------------------------------------- motifs
  Stream<List<Motif>> surveillerMotifs(TypeMotif type, {bool inclureInactifs = true}) => (db.select(db.motifs)
        ..where((m) => m.type.equals(type.name) & m.supprime.equals(false) & (inclureInactifs ? const Constant(true) : m.actif.equals(true)))
        ..orderBy([(m) => OrderingTerm.asc(m.ordre), (m) => OrderingTerm.asc(m.createdAt)]))
      .watch();

  Future<List<Motif>> motifs(TypeMotif type, {bool inclureInactifs = true}) =>
      surveillerMotifs(type, inclureInactifs: inclureInactifs).first;

  Future<void> _sansDoublon(TypeMotif type, String libelle, {String? sauf}) async {
    final r = await db.customSelect(
      "SELECT 1 FROM motif WHERE supprime = 0 AND type = ?1 AND lower(trim(IFNULL(libelle, ''))) = lower(trim(?2)) AND id <> ?3 LIMIT 1",
      variables: [Variable.withString(type.name), Variable.withString(libelle), Variable.withString(sauf ?? '')],
    ).getSingleOrNull();
    if (r != null) throw const ListeException(ErreurListe.doublon);
  }

  Future<String> ajouterMotif(TypeMotif type, String libelle, {required Acteur acteur}) => db.transaction(() async {
        if (libelle.trim().isEmpty) throw const ListeException(ErreurListe.libelleVide);
        await _sansDoublon(type, libelle);
        final dernier = await db.customSelect(
          'SELECT IFNULL(MAX(ordre), -1) AS o FROM motif WHERE type = ?1 AND supprime = 0',
          variables: [Variable.withString(type.name)],
        ).getSingle();
        final now = horloge.maintenant();
        final id = (await db.into(db.motifs).insertReturning(MotifsCompanion.insert(
          type: type.name,
          libelle: Value(libelle.trim()),
          ordre: Value(dernier.read<int>('o') + 1),
          createdAt: Value(now),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        )))
            .id;
        await historique.journaliser(acteur: acteur, entite: 'motif', entiteId: id, action: 'creation', type: 'creation', details: {'type': type.name, 'libelle': libelle.trim()});
        return id;
      });

  /// Libellé vide sur un motif d'origine = revenir au libellé traduit.
  Future<void> renommerMotif(String id, String? libelle, {required Acteur acteur}) => db.transaction(() async {
        final m = await (db.select(db.motifs)..where((x) => x.id.equals(id))).getSingle();
        final l = (libelle == null || libelle.trim().isEmpty) ? null : libelle.trim();
        if (l == null && m.code == null) throw const ListeException(ErreurListe.libelleVide);
        if (l != null) await _sansDoublon(TypeMotif.depuisCode(m.type)!, l, sauf: id);
        await (db.update(db.motifs)..where((x) => x.id.equals(id))).write(MotifsCompanion(
          libelle: Value(l),
          updatedAt: Value(horloge.maintenant()),
          appareilOrigine: Value(acteur.appareilId),
        ));
        await historique.journaliser(acteur: acteur, entite: 'motif', entiteId: id, action: 'renommage', details: {'libelle': l});
      });

  /// Un motif désactivé n'est plus proposé mais reste lisible dans l'historique.
  Future<void> definirMotifActif(String id, bool actif, {required Acteur acteur}) => db.transaction(() async {
        await (db.update(db.motifs)..where((x) => x.id.equals(id))).write(MotifsCompanion(
          actif: Value(actif),
          updatedAt: Value(horloge.maintenant()),
          appareilOrigine: Value(acteur.appareilId),
        ));
        await historique.journaliser(acteur: acteur, entite: 'motif', entiteId: id, action: actif ? 'reactivation' : 'desactivation');
      });

  Future<void> deplacerMotif(String id, int sens, {required Acteur acteur}) => db.transaction(() async {
        final m = await (db.select(db.motifs)..where((x) => x.id.equals(id))).getSingle();
        final liste = await motifs(TypeMotif.depuisCode(m.type)!);
        final i = liste.indexWhere((x) => x.id == id);
        final j = i + sens;
        if (j < 0 || j >= liste.length) throw const ListeException(ErreurListe.ordreInterdit);
        final nouvel = [...liste];
        nouvel[i] = liste[j];
        nouvel[j] = liste[i];
        final now = horloge.maintenant();
        for (var k = 0; k < nouvel.length; k++) {
          if (nouvel[k].ordre != k) {
            await (db.update(db.motifs)..where((x) => x.id.equals(nouvel[k].id))).write(MotifsCompanion(
              ordre: Value(k),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ));
          }
        }
      });
}
