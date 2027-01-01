import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../domain/dimension_matiere.dart';
import '../db/database.dart';
import 'historique_repository.dart';

enum ErreurStock { dimensionVide, doublon, quantiteInvalide, insuffisant, articleInactif }

class StockException implements Exception {
  const StockException(this.erreur);
  final ErreurStock erreur;
  @override
  String toString() => 'StockException(${erreur.name})';
}

/// Article du magasin avec sa quantité disponible (Σ mouvements) et sa matière.
class ArticleStockDetail {
  const ArticleStockDetail({required this.article, required this.disponible, this.matiereNom, this.dernierMouvement});
  final ArticleStock article;
  final double disponible;
  final String? matiereNom;
  final DateTime? dernierMouvement;

  /// Forme et cotes relues dans le texte de l'article.
  DimensionMatiere get dimension => DimensionMatiere.lire(article.dimension);

  /// « C45 · Ø50 » (ou la dimension seule si aucune matière).
  String get libelle => matiereNom == null ? article.dimension : '$matiereNom · ${article.dimension}';
}

/// Un mouvement avec l'auteur et la pièce concernée (historique d'un article).
class MouvementDetail {
  const MouvementDetail(this.mouvement, {this.auteur, this.pieceNumero});
  final MouvementStock mouvement;
  final String? auteur;
  final String? pieceNumero;
}

/// Magasin matière : articles (matière + dimension) et mouvements AJOUT seulement.
///
/// Disponible (unité de l'article) = Σ mouvement.quantite (entrées +, sorties −).
/// Tout ce qui entre : stock de départ, reste / chute d'une commande précédente,
/// achat pour le stock ; tout ce qui sort : matière d'une pièce (Achats → « Du stock »).
/// L'inventaire écrit l'écart (compté − disponible), jamais une écrasement.
class StockRepository {
  StockRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  static const origines = ['initial', 'reste', 'achat', 'piece', 'inventaire', 'annulation', 'manuel'];

  static const _select = '''
SELECT a.*, m.nom AS matiere_nom,
  (SELECT IFNULL(SUM(mv.quantite), 0) FROM mouvement_stock mv WHERE mv.article_id = a.id AND mv.supprime = 0) AS dispo,
  (SELECT MAX(mv.date) FROM mouvement_stock mv WHERE mv.article_id = a.id AND mv.supprime = 0) AS dernier
FROM article_stock a LEFT JOIN matiere m ON m.id = a.matiere_id
WHERE a.supprime = 0''';

  ArticleStockDetail _detail(QueryRow r) => ArticleStockDetail(
    article: db.articlesStock.map(r.data),
    // Arrondi au millième : 0,1 + 0,2 ne doit pas afficher 0,30000000000000004.
    disponible: (r.read<double>('dispo') * 1000).roundToDouble() / 1000,
    matiereNom: r.readNullable<String>('matiere_nom'),
    dernierMouvement: switch (r.readNullable<String>('dernier')) {
      null => null,
      final d => DateTime.parse(d),
    },
  );

  /// Articles actifs (ou tous), triés par matière puis dimension.
  Stream<List<ArticleStockDetail>> surveiller({bool inclureInactifs = false}) => db
      .customSelect(
        '$_select ${inclureInactifs ? '' : 'AND a.actif = 1'} ORDER BY a.actif DESC, IFNULL(m.nom, \'\'), a.dimension',
        readsFrom: {db.articlesStock, db.mouvementsStock, db.matieres},
      )
      .watch()
      .map((rows) {
        // Par matière, puis par forme et par taille croissante (Ø8, Ø20, Ø100).
        final liste = [for (final r in rows) _detail(r)];
        final cle = {for (final a in liste) a: a.dimension};
        liste.sort((a, b) {
          if (a.article.actif != b.article.actif) return a.article.actif ? -1 : 1;
          if ((a.matiereNom == null) != (b.matiereNom == null)) return a.matiereNom == null ? 1 : -1;
          final m = (a.matiereNom ?? '').toLowerCase().compareTo((b.matiereNom ?? '').toLowerCase());
          return m != 0 ? m : cle[a]!.compareTo(cle[b]!);
        });
        return liste;
      });

  Future<ArticleStockDetail> article(String id) async =>
      _detail(await db.customSelect('$_select AND a.id = ?1', variables: [Variable.withString(id)]).getSingle());

  Future<double> disponible(String articleId) async => (await article(articleId)).disponible;

  /// Historique d'un article, le plus récent d'abord.
  Stream<List<MouvementDetail>> surveillerMouvements(String articleId) => db
      .customSelect(
        '''
SELECT mv.*, u.nom AS auteur, p.numero AS piece_numero FROM mouvement_stock mv
LEFT JOIN utilisateur u ON u.id = mv.utilisateur_id LEFT JOIN piece p ON p.id = mv.piece_id
WHERE mv.article_id = ?1 AND mv.supprime = 0 ORDER BY mv.date DESC, mv.created_at DESC''',
        variables: [Variable.withString(articleId)],
        readsFrom: {db.mouvementsStock, db.utilisateurs, db.pieces},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            MouvementDetail(
              db.mouvementsStock.map(r.data),
              auteur: r.readNullable<String>('auteur'),
              pieceNumero: r.readNullable<String>('piece_numero'),
            ),
        ],
      );

  // ------------------------------------------------------------ Articles
  /// Crée ou modifie un article. Même matière + même dimension + même unité = doublon
  /// (casse et espaces ignorés) : on ajoute au stock existant au lieu d'en créer un second.
  Future<String> enregistrer({
    String? id,
    String? matiereId,
    required String dimension,
    String unite = 'm',
    String? emplacement,
    String? note,
    required Acteur acteur,
  }) => db.transaction(() async {
    final dim = dimension.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (dim.isEmpty) throw const StockException(ErreurStock.dimensionVide);
    final existants =
        await (db.select(db.articlesStock)..where(
              (a) =>
                  a.supprime.equals(false) &
                  a.unite.equals(unite) &
                  (matiereId == null ? a.matiereId.isNull() : a.matiereId.equals(matiereId)),
            ))
            .get();
    // Comparaison en Dart : « Rond 50 », « ø50 » et « Ø50 » sont le même article.
    if (existants.any((a) => a.id != id && DimensionMatiere.lire(a.dimension) == DimensionMatiere.lire(dim))) {
      throw const StockException(ErreurStock.doublon);
    }
    final now = horloge.maintenant();
    String? vide(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
    if (id == null) {
      final r = await db
          .into(db.articlesStock)
          .insertReturning(
            ArticlesStockCompanion.insert(
              matiereId: Value(matiereId),
              dimension: dim,
              unite: Value(unite),
              emplacement: Value(vide(emplacement)),
              note: Value(vide(note)),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
      await historique.journaliser(
        acteur: acteur,
        entite: 'article_stock',
        entiteId: r.id,
        action: 'creation',
        details: {'dimension': dim},
      );
      return r.id;
    }
    await (db.update(db.articlesStock)..where((a) => a.id.equals(id))).write(
      ArticlesStockCompanion(
        matiereId: Value(matiereId),
        dimension: Value(dim),
        unite: Value(unite),
        emplacement: Value(vide(emplacement)),
        note: Value(vide(note)),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'article_stock', entiteId: id, action: 'modification');
    return id;
  });

  /// Désactiver = n'est plus proposé aux Achats ; jamais effacé (les mouvements y font référence).
  Future<void> definirActif(String id, bool actif, {required Acteur acteur}) async {
    await (db.update(db.articlesStock)..where((a) => a.id.equals(id))).write(
      ArticlesStockCompanion(actif: Value(actif), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(acteur: acteur, entite: 'article_stock', entiteId: id, action: actif ? 'reactivation' : 'desactivation');
  }

  // ------------------------------------------------------------ Mouvements
  Future<String> _mouvement(
    String articleId,
    double quantite,
    String origine, {
    String? pieceId,
    String? achatId,
    String? note,
    required Acteur acteur,
  }) async {
    final now = horloge.maintenant();
    final r = await db
        .into(db.mouvementsStock)
        .insertReturning(
          MouvementsStockCompanion.insert(
            articleId: articleId,
            quantite: quantite,
            origine: origine,
            pieceId: Value(pieceId),
            achatId: Value(achatId),
            note: Value(note == null || note.trim().isEmpty ? null : note.trim()),
            date: now,
            utilisateurId: Value(acteur.utilisateurId),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await historique.journaliser(
      acteur: acteur,
      entite: 'mouvement_stock',
      entiteId: r.id,
      pieceId: pieceId,
      action: quantite >= 0 ? 'stock_entree' : 'stock_sortie',
      details: {'article': articleId, 'quantite': quantite, 'origine': origine},
    );
    return r.id;
  }

  /// Entrée : stock de départ, reste / chute d'une commande ([pieceId] = la pièce d'où il vient),
  /// achat pour le stock…
  Future<String> entree(
    String articleId, {
    required double quantite,
    String origine = 'manuel',
    String? pieceId,
    String? note,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (!(quantite > 0) || quantite.isInfinite) throw const StockException(ErreurStock.quantiteInvalide);
    final a = await article(articleId);
    if (!a.article.actif) throw const StockException(ErreurStock.articleInactif);
    return _mouvement(articleId, quantite, origine, pieceId: pieceId, note: note, acteur: acteur);
  });

  /// Sortie : jamais plus que le disponible (le stock ne descend pas sous zéro).
  Future<String> sortie(
    String articleId, {
    required double quantite,
    String origine = 'manuel',
    String? pieceId,
    String? achatId,
    String? note,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (!(quantite > 0) || quantite.isInfinite) throw const StockException(ErreurStock.quantiteInvalide);
    final dispo = await disponible(articleId);
    if (quantite > dispo + 1e-9) throw const StockException(ErreurStock.insuffisant);
    return _mouvement(articleId, -quantite, origine, pieceId: pieceId, achatId: achatId, note: note, acteur: acteur);
  });

  /// Inventaire : la quantité comptée devient le disponible ; l'écart est écrit
  /// (origine `inventaire`). Rien n'est écrit si l'écart est nul.
  Future<double> inventaire(String articleId, {required double quantiteComptee, String? note, required Acteur acteur}) =>
      db.transaction(() async {
        if (quantiteComptee < 0 || quantiteComptee.isNaN || quantiteComptee.isInfinite) {
          throw const StockException(ErreurStock.quantiteInvalide);
        }
        final ecart = ((quantiteComptee - await disponible(articleId)) * 1000).roundToDouble() / 1000;
        if (ecart != 0) await _mouvement(articleId, ecart, 'inventaire', note: note, acteur: acteur);
        return ecart;
      });

  /// Retour arrière des Achats : chaque sortie liée à ces lignes d'achat revient au stock.
  Future<void> annulerSortiesAchats(List<String> achatIds, {required Acteur acteur}) async {
    if (achatIds.isEmpty) return;
    final sorties = await (db.select(
      db.mouvementsStock,
    )..where((m) => m.achatId.isIn(achatIds) & m.supprime.equals(false) & m.origine.equals('piece'))).get();
    for (final s in sorties) {
      await _mouvement(s.articleId, -s.quantite, 'annulation', pieceId: s.pieceId, achatId: s.achatId, acteur: acteur);
    }
  }
}
