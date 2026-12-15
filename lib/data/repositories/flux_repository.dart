import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../domain/etapes.dart';
import '../db/database.dart';
import 'historique_repository.dart';
import 'stock_repository.dart';

enum ErreurFlux {
  etapeIntrouvable,
  dejaDerniere,
  dejaPremiere,
  motifObligatoire,
  quantiteInvalide,
  achatObligatoire,
  fabricationNonTerminee,
  prixObligatoire,
  machineEnPanne,
  ouvrierNonHabilite,
  affectationTerminee,
  pasEnCours,
  dejaEnCours,
  livraisonServeurSeul,
  rienALivrer,
  heuresInvalides,
  dejaAffectee,
  depasseReste,
  machineEnDouble,
  provenanceInvalide,
  stockInsuffisant,
  operationPrecedenteNonAffectee,
}

class FluxException implements Exception {
  const FluxException(this.erreur);
  final ErreurFlux erreur;
  @override
  String toString() => 'FluxException(${erreur.name})';
}

/// Déplacement d'une pièce dans le flux (§ 3) : étape suivante / retour arrière.
///
/// L'ordre et l'utilisation des étapes viennent de Paramètres → Étapes ; une
/// étape non utilisée est sautée, Achats est sauté si la matière est fournie
/// par le client. Chaque mouvement est écrit dans l'historique (rien n'est effacé).
class FluxRepository {
  FluxRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  /// Magasin : sorties de matière pour les pièces (Achats → « Du stock »).
  late final stock = StockRepository(db, historique, horloge: horloge);

  /// Codes des étapes UTILISÉES, dans l'ordre de l'atelier.
  Future<List<String>> etapesActives() async {
    final rows = await (db.select(db.etapes)
          ..where((e) => e.supprime.equals(false) & e.visible.equals(true))
          ..orderBy([(e) => OrderingTerm.asc(e.ordre)]))
        .get();
    return [for (final e in rows) e.code];
  }

  Future<Piece> piece(String id) => (db.select(db.pieces)..where((p) => p.id.equals(id))).getSingle();

  Future<bool> _matiereClient(Piece p) async =>
      (await (db.select(db.commandes)..where((c) => c.id.equals(p.commandeId))).getSingle()).matiereClient;

  /// Étape suivante de la pièce (null si elle est à la dernière).
  Future<String?> suivante(Piece p) async {
    final etapes = await etapesActives();
    final i = etapes.indexOf(p.etapeActuelle);
    if (i < 0) throw const FluxException(ErreurFlux.etapeIntrouvable);
    final mc = await _matiereClient(p);
    for (var j = i + 1; j < etapes.length; j++) {
      if (mc && etapes[j] == EtapeCode.achats.name) continue;
      return etapes[j];
    }
    return null;
  }

  Future<String?> precedente(Piece p) async {
    final etapes = await etapesActives();
    final i = etapes.indexOf(p.etapeActuelle);
    if (i < 0) throw const FluxException(ErreurFlux.etapeIntrouvable);
    final mc = await _matiereClient(p);
    for (var j = i - 1; j >= 0; j--) {
      if (mc && etapes[j] == EtapeCode.achats.name) continue;
      return etapes[j];
    }
    return null;
  }

  /// Vérifie qu'une pièce peut quitter son étape actuelle (conditions du § 3).
  Future<void> _verifierSortie(Piece p, {bool sansTemps = false}) async {
    switch (EtapeCode.depuisCode(p.etapeActuelle)) {
      case EtapeCode.achats:
        if (!await _matiereClient(p)) {
          final achat = await (db.select(db.achats)
                ..where((a) => a.pieceId.equals(p.id) & a.statut.equals('valide') & a.supprime.equals(false))
                ..limit(1))
              .getSingleOrNull();
          if (achat == null) throw const FluxException(ErreurFlux.achatObligatoire);
        }
      case EtapeCode.fabrication:
        if (!sansTemps) {
          final r = await db.customSelect(
            '''
SELECT COUNT(*) AS n FROM operation WHERE piece_id = ?1 AND supprime = 0 AND statut <> 'terminee' ''',
            variables: [Variable.withString(p.id)],
          ).getSingle();
          final ops = await db.customSelect('SELECT COUNT(*) AS n FROM operation WHERE piece_id = ?1 AND supprime = 0',
              variables: [Variable.withString(p.id)]).getSingle();
          if (ops.read<int>('n') == 0 || r.read<int>('n') > 0) throw const FluxException(ErreurFlux.fabricationNonTerminee);
        }
      case EtapeCode.tarification:
        if (p.prixFinal == null) throw const FluxException(ErreurFlux.prixObligatoire);
      default:
        break;
    }
  }

  /// Passe la pièce à l'étape suivante. [sansTemps] : « Passer sans temps » (PC seulement),
  /// la pièce est marquée « temps non saisi ».
  Future<String?> avancer(String pieceId, {required Acteur acteur, bool sansTemps = false, Map<String, Object?>? details}) =>
      db.transaction(() async {
        final p = await piece(pieceId);
        await _verifierSortie(p, sansTemps: sansTemps);
        final s = await suivante(p);
        if (s == null) throw const FluxException(ErreurFlux.dejaDerniere);
        if (sansTemps) {
          // « Passer quand même » : les fiches papier non saisies de la pièce sont ignorées (journalisé ci-dessous).
          await (db.update(db.fichesImprimees)..where((f) => f.pieceId.equals(p.id) & f.statut.equals('en_attente'))).write(
              FichesImprimeesCompanion(statut: const Value('ignoree'), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)));
        }
        await _deplacer(p, s, acteur: acteur, type: 'avance', details: {
          ...?details,
          if (sansTemps) 'sans_temps': true,
        }, tempsNonSaisi: sansTemps ? true : null);
        // Arrivée en Livraison alors que tout ce qui reste a déjà été livré en avance
        // (le reste au rebut) : rien à livrer, la pièce passe directement au Paiement.
        if (s == EtapeCode.livraison.name) {
          final p2 = await piece(pieceId);
          if (p2.quantiteLivree > 0 && p2.quantiteLivree >= p2.quantite - await quantiteRebut(pieceId)) {
            await avancer(pieceId, acteur: acteur, details: {'deja_livree': true});
            return EtapeCode.paiement.name;
          }
        }
        return s;
      });

  /// Retour arrière (§ 3, toutes les étapes) : motif obligatoire, rien n'est effacé.
  Future<String> reculer(String pieceId, {required Acteur acteur, String? motifId, String? motifTexte}) =>
      db.transaction(() async {
        if (motifId == null && (motifTexte == null || motifTexte.trim().isEmpty)) {
          throw const FluxException(ErreurFlux.motifObligatoire);
        }
        final p = await piece(pieceId);
        final prec = await precedente(p);
        if (prec == null) throw const FluxException(ErreurFlux.dejaPremiere);
        final now = horloge.maintenant();
        // Défaire proprement ce que l'étape quittée avait validé.
        if (p.etapeActuelle == EtapeCode.fabrication.name) {
          await db.customUpdate(
            "UPDATE affectation SET statut = 'retiree', updated_at = ?1, appareil_origine = ?2 "
            "WHERE statut = 'en_file' AND operation_id IN (SELECT id FROM operation WHERE piece_id = ?3)",
            variables: [Variable.withString(now.toIso8601String()), Variable<String>(acteur.appareilId), Variable.withString(p.id)],
            updates: {db.affectations},
          );
        }
        if (prec == EtapeCode.achats.name) {
          // On revient à Achats : l'achat confirmé par erreur est annulé (jamais supprimé),
          // et la matière prise du magasin y retourne.
          final valides = await (db.select(db.achats)..where((a) => a.pieceId.equals(p.id) & a.statut.equals('valide'))).get();
          await stock.annulerSortiesAchats([for (final a in valides) a.id], acteur: acteur);
          await (db.update(db.achats)..where((a) => a.pieceId.equals(p.id) & a.statut.equals('valide'))).write(AchatsCompanion(
            statut: const Value('annule'),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ));
        }
        await _deplacer(p, prec, acteur: acteur, type: 'retour', motif: motifId ?? motifTexte?.trim(), details: {
          if (motifTexte != null && motifTexte.trim().isNotEmpty) 'texte': motifTexte.trim(),
        });
        return prec;
      });

  Future<void> _deplacer(Piece p, String vers,
      {required Acteur acteur, required String type, String? motif, Map<String, Object?>? details, bool? tempsNonSaisi}) async {
    final now = horloge.maintenant();
    await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(PiecesCompanion(
      etapeActuelle: Value(vers),
      tempsNonSaisi: tempsNonSaisi == null ? const Value.absent() : Value(tempsNonSaisi),
      statut: vers == EtapeCode.archive.name ? const Value('archivee') : const Value('active'),
      updatedAt: Value(now),
      appareilOrigine: Value(acteur.appareilId),
    ));
    await historique.journaliser(
      acteur: acteur,
      entite: 'piece',
      entiteId: p.id,
      pieceId: p.id,
      action: type == 'avance' ? 'etape_suivante' : 'retour_arriere',
      type: type,
      etapeAvant: p.etapeActuelle,
      etapeApres: vers,
      motif: motif,
      details: details == null || details.isEmpty ? null : details,
    );
  }

  // ------------------------------------------------------------ Préparation
  /// Gamme : liste d'opérations (description + type de machine). Les opérations
  /// déjà commencées sont gardées ; les autres sont remplacées.
  Future<void> definirPreparation(
    String pieceId, {
    required List<({String description, String? typeMachine})> operations,
    /// Minutes estimées PAR PIÈCE, même ordre que [operations] (null = pas d'estimation).
    List<double?>? minutesEstimees,
    String? brut,
    String? matiereId,
    required Acteur acteur,
  }) =>
      db.transaction(() async {
        final now = horloge.maintenant();
        final existantes = await (db.select(db.operations)
              ..where((o) => o.pieceId.equals(pieceId) & o.supprime.equals(false))
              ..orderBy([(o) => OrderingTerm.asc(o.ordre)]))
            .get();
        final gardees = existantes.where((o) => o.statut != 'a_faire').toList();
        for (final o in existantes.where((o) => o.statut == 'a_faire')) {
          await (db.update(db.operations)..where((x) => x.id.equals(o.id)))
              .write(OperationsCompanion(supprime: const Value(true), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
        }
        var ordre = gardees.isEmpty ? 0 : gardees.last.ordre;
        for (var i = 0; i < operations.length; i++) {
          final op = operations[i];
          if (op.description.trim().isEmpty) continue;
          final estime = minutesEstimees != null && i < minutesEstimees.length ? minutesEstimees[i] : null;
          ordre += 10;
          await db.into(db.operations).insert(OperationsCompanion.insert(
                pieceId: pieceId,
                ordre: ordre,
                description: op.description.trim(),
                typeMachine: Value(op.typeMachine == null || op.typeMachine!.trim().isEmpty ? null : op.typeMachine!.trim()),
                minutesEstimees: Value(estime != null && estime > 0 ? estime : null),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ));
        }
        await (db.update(db.pieces)..where((p) => p.id.equals(pieceId))).write(PiecesCompanion(
          brut: Value(brut == null || brut.trim().isEmpty ? null : brut.trim()),
          matiereId: Value(matiereId),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ));
        await historique.journaliser(
            acteur: acteur, entite: 'piece', entiteId: pieceId, pieceId: pieceId, action: 'preparation', details: {'operations': operations.length});
      });

  Future<List<Operation>> operations(String pieceId) => (db.select(db.operations)
        ..where((o) => o.pieceId.equals(pieceId) & o.supprime.equals(false))
        ..orderBy([(o) => OrderingTerm.asc(o.ordre)]))
      .get();

  // ------------------------------------------------------------ Achats
  /// Fournisseurs déjà saisis aux Achats, du plus récent au plus ancien (auto-complétion).
  Future<List<String>> fournisseursConnus() async {
    final r = await db.customSelect(
      "SELECT fournisseur, MAX(updated_at) AS d FROM achat WHERE fournisseur IS NOT NULL AND TRIM(fournisseur) <> '' "
      "AND supprime = 0 GROUP BY fournisseur ORDER BY d DESC LIMIT 200",
      readsFrom: {db.achats},
    ).get();
    return [for (final x in r) x.read<String>('fournisseur')];
  }

  /// Matière prête pour la pièce : achetée, prise du stock de l'atelier, ou les deux
  /// (ex. 2 m du stock + 1 m acheté). Au moins une quantité > 0 est obligatoire (§ 3) ;
  /// chaque provenance est une ligne `achat` (origine `achat` / `stock`), puis étape suivante.
  /// [prix] = prix payé de l'achat (DA) ; [prixStock] = valeur du stock utilisé (DA,
  /// optionnelle). Les deux comptent dans le coût matière de la pièce.
  Future<void> confirmerAchat(
    String pieceId, {
    double quantite = 0,
    double quantiteStock = 0,
    String unite = 'kg',
    String? fournisseur,
    double? prix,
    double? prixStock,
    String? articleStockId,
    required Acteur acteur,
  }) =>
      db.transaction(() async {
        if (quantite < 0 || quantiteStock < 0 || (prix ?? 0) < 0 || (prixStock ?? 0) < 0) {
          throw const FluxException(ErreurFlux.quantiteInvalide);
        }
        if (quantite == 0 && quantiteStock == 0) throw const FluxException(ErreurFlux.provenanceInvalide);
        final now = horloge.maintenant();
        final p = await piece(pieceId);
        // Article du magasin : la ligne prend son unité, et la quantité sort du stock.
        final article = articleStockId == null || quantiteStock == 0 ? null : await stock.article(articleStockId);
        Future<String> ligne(String origine, double q, double? valeur, String? f, String u) async =>
            (await db.into(db.achats).insertReturning(AchatsCompanion.insert(
              pieceId: Value(pieceId),
              matiereId: Value(p.matiereId),
              fournisseur: Value(f == null || f.trim().isEmpty ? null : f.trim()),
              quantite: q,
              unite: Value(u),
              prix: Value(valeur),
              dateReception: Value(now),
              origine: Value(origine),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            )))
                .id;
        if (quantiteStock > 0) {
          final id = await ligne('stock', quantiteStock, prixStock, null, article?.article.unite ?? unite);
          if (article != null) {
            try {
              await stock.sortie(article.article.id, quantite: quantiteStock, origine: 'piece', pieceId: pieceId, achatId: id, acteur: acteur);
            } on StockException catch (e) {
              throw FluxException(e.erreur == ErreurStock.insuffisant ? ErreurFlux.stockInsuffisant : ErreurFlux.quantiteInvalide);
            }
          }
        }
        if (quantite > 0) await ligne('achat', quantite, prix, fournisseur, unite);
        await (db.update(db.pieces)..where((x) => x.id.equals(pieceId)))
            .write(PiecesCompanion(matiereDisponible: const Value(true), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
        await avancer(pieceId, acteur: acteur, details: {
          if (quantite > 0) 'achat_qte': quantite,
          if (quantiteStock > 0) 'stock_qte': quantiteStock,
          'unite': unite,
        });
      });

  // ------------------------------------------------------------ Contrôle
  /// Contrôle d'une quantité. Rejet → motif obligatoire, la pièce retourne en
  /// Fabrication (réaffectation par le répartiteur). Tout accepté → étape suivante.
  /// Pièces mises au rebut au contrôle (perdues, pas refaites).
  Future<int> quantiteRebut(String pieceId) async => (await db
          .customSelect(
            "SELECT IFNULL(SUM(quantite_rejetee), 0) AS n FROM controle WHERE piece_id = ?1 AND supprime = 0 AND resultat = 'rebut'",
            variables: [Variable.withString(pieceId)],
          )
          .getSingle())
      .read<int>('n');

  Future<void> enregistrerControle(
    String pieceId, {
    required int quantiteControlee,
    int quantiteRejetee = 0,
    String? motifId,
    String? motifTexte,
    String mode = '100',
    bool rebut = false,
    String? photoDefaut,
    required Acteur acteur,
  }) =>
      db.transaction(() async {
        if (quantiteControlee <= 0 || quantiteRejetee < 0 || quantiteRejetee > quantiteControlee) {
          throw const FluxException(ErreurFlux.quantiteInvalide);
        }
        if (quantiteRejetee > 0 && motifId == null && (motifTexte == null || motifTexte.trim().isEmpty)) {
          throw const FluxException(ErreurFlux.motifObligatoire);
        }
        final now = horloge.maintenant();
        final p = await piece(pieceId);
        final acceptees = quantiteControlee - quantiteRejetee;
        await db.into(db.controles).insert(ControlesCompanion.insert(
              pieceId: pieceId,
              controleurId: acteur.utilisateurId ?? '',
              // Rejetées : « non_conforme » = à retoucher, « rebut » = perdues (pas refaites).
              resultat: quantiteRejetee == 0 ? 'conforme' : (rebut ? 'rebut' : 'non_conforme'),
              photoDefaut: Value(photoDefaut),
              motifId: Value(motifId),
              motifTexte: Value(motifTexte?.trim().isEmpty ?? true ? null : motifTexte!.trim()),
              quantiteControlee: quantiteControlee,
              quantiteRejetee: Value(quantiteRejetee),
              mode: mode,
              date: now,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ));
        final totalAccepte = (p.quantiteAcceptee + acceptees).clamp(0, p.quantite);
        await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(PiecesCompanion(
          quantiteAcceptee: Value(totalAccepte),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ));
        await historique.journaliser(
          acteur: acteur,
          entite: 'piece',
          entiteId: pieceId,
          pieceId: pieceId,
          action: quantiteRejetee == 0 ? 'controle_conforme' : (rebut ? 'controle_rebut' : 'controle_rejet'),
          motif: motifId ?? motifTexte,
          details: {'controlee': quantiteControlee, 'rejetee': quantiteRejetee, if (rebut) 'rebut': true},
        );
        if (quantiteRejetee > 0 && rebut) {
          // Rebut : les bonnes continuent ; la pièce avance quand acceptées + rebut = quantité.
          if (totalAccepte + await quantiteRebut(pieceId) >= p.quantite) await avancer(pieceId, acteur: acteur);
        } else if (quantiteRejetee > 0) {
          // Retour en Fabrication pour retouche : la dernière opération est rouverte.
          final ops = await operations(pieceId);
          if (ops.isNotEmpty) {
            await (db.update(db.operations)..where((o) => o.id.equals(ops.last.id)))
                .write(OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
          }
          final p2 = await piece(pieceId);
          await _deplacer(p2, EtapeCode.fabrication.name, acteur: acteur, type: 'retour', motif: motifId ?? motifTexte, details: {'rejet': quantiteRejetee});
        } else if (totalAccepte >= p.quantite) {
          await avancer(pieceId, acteur: acteur);
        }
      });

  // ------------------------------------------------------------ Tarification
  /// Prix unitaire décidé par une personne (DA / pièce). La méthode de calcul
  /// configurable ne fait que proposer (module Tarification).
  Future<void> fixerPrix(
    String pieceId, {
    required double prixUnitaire,
    double? prixPropose,
    String? methodeId,
    int? methodeVersion,
    Map<String, Object?>? detail,
    required Acteur acteur,
  }) =>
      db.transaction(() async {
        if (prixUnitaire < 0) throw const FluxException(ErreurFlux.quantiteInvalide);
        final now = horloge.maintenant();
        await db.into(db.tarifications).insert(TarificationsCompanion.insert(
              pieceId: pieceId,
              detail: jsonEncode({'mode': methodeId == null ? 'manuel' : 'methode', 'unite_prix': 'DA/piece', ...?detail}),
              methodeId: Value(methodeId),
              methodeVersion: Value(methodeVersion),
              prixPropose: Value(prixPropose),
              prixFinal: prixUnitaire,
              parId: acteur.utilisateurId ?? '',
              date: now,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ));
        await (db.update(db.pieces)..where((x) => x.id.equals(pieceId)))
            .write(PiecesCompanion(prixFinal: Value(prixUnitaire), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
        await avancer(pieceId, acteur: acteur, details: {'prix': prixUnitaire});
      });

  /// Temps réel pointé (minutes) : somme des intervalles Début/Reprise → Pause/Fin.
  Future<double> tempsReelMinutes(String pieceId) async {
    final rows = await db.customSelect(
      '''
SELECT pt.affectation_id AS a, pt.type AS t, pt.horodatage AS h FROM pointage pt
JOIN affectation af ON af.id = pt.affectation_id JOIN operation o ON o.id = af.operation_id
WHERE o.piece_id = ?1 AND pt.supprime = 0 ORDER BY pt.affectation_id, pt.horodatage''',
      variables: [Variable.withString(pieceId)],
    ).get();
    return calculerMinutes([for (final r in rows) (r.read<String>('a'), r.read<String>('t'), DateTime.parse(r.read<String>('h')))]);
  }

  /// Calcul pur (testé) : chaque affectation est une suite debut/pause/reprise/fin.
  static double calculerMinutes(List<(String, String, DateTime)> pointages) {
    var total = Duration.zero;
    final ouverts = <String, DateTime>{};
    for (final (aff, type, h) in pointages) {
      if (type == 'debut' || type == 'reprise') {
        ouverts[aff] = h;
      } else if (type == 'pause' || type == 'fin') {
        final d = ouverts.remove(aff);
        if (d != null && h.isAfter(d)) total += h.difference(d);
      }
    }
    return total.inSeconds / 60;
  }
}
