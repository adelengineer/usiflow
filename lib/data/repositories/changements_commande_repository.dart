import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../core/util/numerotation.dart';
import '../../domain/etapes.dart';
import '../db/database.dart';
import 'achats_repository.dart';
import 'atelier_repository.dart';
import 'flux_repository.dart';
import 'historique_repository.dart';
import 'notifications_repository.dart';
import 'stock_repository.dart';

/// Que faire des pièces déjà faites d'une commande annulée (C2).
enum SortAnnulation {
  /// Le client prend ce qui est fini : la ligne continue avec cette quantité.
  livrer,

  /// Les pièces finies vont au magasin (article « pièce finie »).
  stock,

  /// Tout est perdu.
  rebut,
}

/// Ce qui est déjà engagé sur une pièce : le minimum d'une nouvelle quantité.
class EngagementPiece {
  const EngagementPiece({required this.finies, required this.minimum, required this.enCours});

  /// Pièces bonnes à la dernière opération.
  final int finies;

  /// Pièces faites ou en cours sur une machine (l'opération la plus avancée).
  final int minimum;

  /// Une machine travaille dessus en ce moment.
  final bool enCours;
}

/// Commandes qui changent après le lancement (cas réels C1, C2, C3, C4, C8) :
/// quantité ou délai modifiés, annulation, N° de BC client, tranches d'une commande ouverte.
class ChangementsCommandeRepository {
  ChangementsCommandeRepository(this.db, this.historique, this.flux, this.atelier, {Horloge? horloge})
    : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final HistoriqueRepository historique;
  final FluxRepository flux;
  final AtelierRepository atelier;
  final Horloge horloge;

  late final _achats = AchatsRepository(db, historique, flux, horloge: horloge);
  late final _stock = StockRepository(db, historique, horloge: horloge);
  NotificationsRepository get _notifications => atelier.notifications;

  static const _avantFabrication = {'commande', 'ingenieur', 'achats'};
  static const _jusquaTarification = {'commande', 'ingenieur', 'achats', 'fabrication', 'controle', 'tarification'};

  /// Par opération : engagé (machines + fait + sous-traitance), fait, en cours.
  Future<List<({String op, int engage, int fait, int enCours})>> _parOperation(String pieceId) async {
    final rows = await db
        .customSelect(
          '''
SELECT o.id AS op,
  (SELECT IFNULL(SUM(a.quantite), 0) FROM affectation a
     WHERE a.operation_id = o.id AND a.supprime = 0 AND a.retouche = 0 AND a.statut IN ('en_file','en_cours'))
  + (SELECT IFNULL(SUM(pt.quantite_faite), 0) FROM pointage pt JOIN affectation a ON a.id = pt.affectation_id
     WHERE a.operation_id = o.id AND a.supprime = 0 AND a.retouche = 0 AND a.statut = 'terminee' AND pt.type = 'fin' AND pt.supprime = 0)
  + (SELECT IFNULL(SUM(st.quantite - st.quantite_rejetee), 0) FROM sous_traitance st
     WHERE st.operation_id = o.id AND st.supprime = 0 AND st.statut <> 'annule') AS engage,
  ${AtelierRepository.sqlFaitOperation('o.id')} AS fait,
  (SELECT IFNULL(SUM(a.quantite), 0) FROM affectation a
     WHERE a.operation_id = o.id AND a.supprime = 0 AND a.retouche = 0 AND a.statut = 'en_cours') AS en_cours
FROM operation o WHERE o.piece_id = ?1 AND o.supprime = 0 ORDER BY o.ordre''',
          variables: [Variable.withString(pieceId)],
        )
        .get();
    return [
      for (final r in rows)
        (op: r.read<String>('op'), engage: r.read<int>('engage'), fait: r.read<int>('fait'), enCours: r.read<int>('en_cours')),
    ];
  }

  /// Ce qui est déjà fait / en cours (pour proposer et vérifier une nouvelle quantité).
  Future<EngagementPiece> engagement(String pieceId) async {
    final ops = await _parOperation(pieceId);
    var minimum = 0;
    var enCours = false;
    for (final o in ops) {
      final m = o.fait + o.enCours;
      if (m > minimum) minimum = m;
      if (o.enCours > 0) enCours = true;
    }
    return EngagementPiece(finies: ops.isEmpty ? 0 : ops.last.fait, minimum: minimum, enCours: enCours);
  }

  /// C1 / C4 / R3 — Modifier une ligne : quantité, délai, prix convenu (motif obligatoire).
  /// Plus de pièces : elles arrivent dans « À affecter » (les opérations finies sont
  /// rouvertes) et un besoin de matière est noté aux Achats. Moins : la file des machines
  /// est réduite (jamais sous ce qui est fait ou en cours). Les ouvriers concernés sont prévenus.
  Future<void> modifierPiece(
    String pieceId, {
    int? quantite,
    DateTime? delai,
    bool changerDelai = false,
    double? prixConvenu,
    bool changerPrix = false,
    required String motif,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (motif.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
    final p = await flux.piece(pieceId);
    if (p.statut != 'active') throw const FluxException(ErreurFlux.pieceTropAvancee);
    final now = horloge.maintenant();
    final details = <String, Object?>{};
    if (quantite != null && quantite != p.quantite) {
      if (quantite <= 0) throw const FluxException(ErreurFlux.quantiteInvalide);
      if (!_jusquaTarification.contains(p.etapeActuelle)) throw const FluxException(ErreurFlux.pieceTropAvancee);
      final e = await engagement(pieceId);
      if (quantite < e.minimum) throw const FluxException(ErreurFlux.sousLeDejaFait);
      if (quantite < p.quantite && !_avantFabrication.contains(p.etapeActuelle) && p.etapeActuelle != EtapeCode.fabrication.name) {
        // Contrôle déjà commencé sur l'ancienne quantité : on ne réduit plus ici.
        throw const FluxException(ErreurFlux.pieceTropAvancee);
      }
      await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
        PiecesCompanion(
          quantite: Value(quantite),
          quantiteLancee: Value(p.quantiteLancee != null && p.quantiteLancee! < quantite ? p.quantiteLancee : null),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      details['quantite'] = {'avant': p.quantite, 'apres': quantite};
      if (quantite > p.quantite) {
        // Opérations finies rouvertes pour les pièces en plus.
        await (db.update(db.operations)..where((o) => o.pieceId.equals(pieceId) & o.statut.equals('terminee') & o.supprime.equals(false)))
            .write(OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
        if (!_avantFabrication.contains(p.etapeActuelle) && p.etapeActuelle != EtapeCode.fabrication.name) {
          await flux.revenirEnFabrication(
            pieceId,
            acteur: acteur,
            motif: motif.trim(),
            details: {'quantite_en_plus': quantite - p.quantite},
          );
        }
        // Matière déjà achetée pour l'ancienne quantité : besoin du complément.
        final sansAchat =
            p.reparation || (await (db.select(db.commandes)..where((c) => c.id.equals(p.commandeId))).getSingle()).matiereClient;
        if (!sansAchat && !_avantFabrication.contains(p.etapeActuelle)) {
          await _achats.creerBesoin(
            pieceId: pieceId,
            designation: '${p.designation} : +${quantite - p.quantite}',
            quantite: (quantite - p.quantite).toDouble(),
            unite: 'piece',
            acteur: acteur,
          );
        }
      } else {
        await _reduireFiles(pieceId, quantite + p.quantiteARefaire, now, acteur);
        if (p.etapeActuelle == EtapeCode.fabrication.name) await atelier.recalculerFabrication(pieceId, acteur: acteur);
      }
    }
    if (changerDelai) {
      await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
        PiecesCompanion(delai: Value(delai), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
      details['delai'] = {'avant': p.delai?.toIso8601String(), 'apres': delai?.toIso8601String()};
    }
    if (changerPrix) {
      if ((prixConvenu ?? 0) < 0) throw const FluxException(ErreurFlux.quantiteInvalide);
      await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
        PiecesCompanion(prixConvenu: Value(prixConvenu), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
      details['prix_convenu'] = {'avant': p.prixConvenu, 'apres': prixConvenu};
    }
    if (details.isEmpty) return;
    await historique.journaliser(
      acteur: acteur,
      entite: 'piece',
      entiteId: pieceId,
      pieceId: pieceId,
      action: 'commande_modifiee',
      motif: motif.trim(),
      details: details,
    );
    // Le téléphone de l'ouvrier reçoit la nouvelle quantité et la nouvelle date, pas seulement le motif.
    final commande = await (db.select(db.commandes)..where((c) => c.id.equals(p.commandeId))).getSingle();
    final texte = [
      if (details['quantite'] case {'avant': final a, 'apres': final b}) '$a → $b',
      if (changerDelai) _dates(p.delai ?? commande.delai, delai ?? commande.delai),
      motif.trim(),
    ].join(' · ');
    await _notifications.envoyerAuxOuvriersDeLaPiece(pieceId, TypeNotification.commandeModifiee, texte: texte, acteur: acteur);
  });

  /// Retire des machines ce qui dépasse [cible] (dernières mises en file d'abord).
  Future<void> _reduireFiles(String pieceId, int cible, DateTime now, Acteur acteur) async {
    for (final o in await _parOperation(pieceId)) {
      var exces = o.engage - cible;
      if (exces <= 0) continue;
      final file =
          await (db.select(db.affectations)
                ..where(
                  (a) => a.operationId.equals(o.op) & a.supprime.equals(false) & a.retouche.equals(false) & a.statut.equals('en_file'),
                )
                ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
              .get();
      for (final a in file) {
        if (exces <= 0) break;
        final r = exces < a.quantite ? exces : a.quantite;
        await (db.update(db.affectations)..where((x) => x.id.equals(a.id))).write(
          AffectationsCompanion(
            quantite: Value(a.quantite - r),
            statut: Value(r == a.quantite ? 'retiree' : 'en_file'),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
        exces -= r;
      }
      if (exces > 0) throw const FluxException(ErreurFlux.travailEnCours);
    }
  }

  /// C2 — Annuler une commande (motif obligatoire). Pièces pas commencées : annulées,
  /// leur matière prise au magasin y revient, leurs achats en attente sont annulés.
  /// Pièces déjà faites : [sorts] par pièce (livrer ce qui est fini, au magasin, au rebut).
  /// Une machine qui travaille encore sur la commande bloque l'annulation.
  Future<void> annulerCommande(
    String commandeId, {
    required String motif,
    Map<String, SortAnnulation> sorts = const {},
    required Acteur acteur,
  }) => db.transaction(() async {
    if (motif.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
    final now = horloge.maintenant();
    final pieces = await (db.select(
      db.pieces,
    )..where((p) => p.commandeId.equals(commandeId) & p.statut.equals('active') & p.supprime.equals(false))).get();
    for (final p in pieces) {
      if (!_jusquaTarification.contains(p.etapeActuelle)) continue; // déjà en Livraison : le BL suit son cours
      final e = await engagement(p.id);
      if (e.enCours) throw const FluxException(ErreurFlux.travailEnCours);
      final sort = e.finies > 0 || !_avantFabrication.contains(p.etapeActuelle)
          ? (sorts[p.id] ?? SortAnnulation.rebut)
          : SortAnnulation.rebut;
      // Plus rien ne part sur les machines.
      await db.customUpdate(
        "UPDATE affectation SET statut = 'retiree', updated_at = ?1, appareil_origine = ?2 "
        "WHERE statut = 'en_file' AND supprime = 0 AND operation_id IN (SELECT id FROM operation WHERE piece_id = ?3)",
        variables: [Variable.withString(now.toIso8601String()), Variable<String>(acteur.appareilId), Variable.withString(p.id)],
        updates: {db.affectations},
      );
      // Achats en attente : annulés (rien n'est effacé).
      for (final a in await (db.select(
        db.achats,
      )..where((a) => a.pieceId.equals(p.id) & a.supprime.equals(false) & a.statut.isIn(['besoin', 'commande']))).get()) {
        await _achats.annuler(a.id, motif: motif, acteur: acteur);
      }
      if (sort == SortAnnulation.livrer && e.finies > 0) {
        await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
          PiecesCompanion(
            quantite: Value(e.finies),
            quantiteARefaire: const Value(0),
            quantiteLancee: const Value(null),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
        if (p.etapeActuelle == EtapeCode.fabrication.name) await atelier.recalculerFabrication(p.id, acteur: acteur);
      } else {
        if (e.finies == 0 && e.minimum == 0) {
          // Rien n'a été usiné : la matière prise au magasin y retourne.
          final lignes = await (db.select(
            db.achats,
          )..where((a) => a.pieceId.equals(p.id) & a.supprime.equals(false) & a.statut.equals('valide'))).get();
          await _stock.annulerSortiesAchats([for (final a in lignes) a.id], acteur: acteur);
        }
        if (sort == SortAnnulation.stock && e.finies > 0) await _versMagasin(p, e.finies, acteur);
        await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
          PiecesCompanion(statut: const Value('annulee'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
      await historique.journaliser(
        acteur: acteur,
        entite: 'piece',
        entiteId: p.id,
        pieceId: p.id,
        action: 'piece_annulee',
        motif: motif.trim(),
        details: {'sort': sort.name, 'finies': e.finies},
      );
      await _notifications.envoyerAuxOuvriersDeLaPiece(p.id, TypeNotification.commandeModifiee, texte: motif.trim(), acteur: acteur);
    }
    await (db.update(db.commandes)..where((c) => c.id.equals(commandeId))).write(
      CommandesCompanion(
        statut: const Value('annulee'),
        motifAnnulation: Value(motif.trim()),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'commande', entiteId: commandeId, action: 'commande_annulee', motif: motif.trim());
  });

  /// Pièces finies d'une commande annulée → magasin (article « désignation (réf.) », en pièces).
  Future<void> _versMagasin(Piece p, int n, Acteur acteur) async {
    final dimension = [p.designation, if (p.reference != null) p.reference!].join(' · ');
    final existant =
        await (db.select(db.articlesStock)
              ..where((a) => a.supprime.equals(false) & a.unite.equals('piece') & a.matiereId.isNull())
              ..limit(500))
            .get();
    final article = existant.where((a) => a.dimension.toLowerCase() == dimension.toLowerCase()).firstOrNull;
    final id = article?.id ?? await _stock.enregistrer(dimension: dimension, unite: 'piece', note: p.numero, acteur: acteur);
    if (article != null && !article.actif) await _stock.definirActif(id, true, acteur: acteur);
    await _stock.entree(id, quantite: n.toDouble(), origine: 'annulation', pieceId: p.id, acteur: acteur);
  }

  /// C3 — N° du BC client (et son fichier), donné à la création ou plus tard.
  Future<void> definirBcClient(String commandeId, {String? numero, String? fichier, required Acteur acteur}) async {
    String? vide(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
    final c = await (db.select(db.commandes)..where((x) => x.id.equals(commandeId))).getSingle();
    await (db.update(db.commandes)..where((x) => x.id.equals(commandeId))).write(
      CommandesCompanion(
        bcClient: Value(vide(numero)),
        bcClientFichier: Value(vide(fichier) ?? c.bcClientFichier),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'commande',
      entiteId: commandeId,
      action: 'bc_client',
      details: {'numero': vide(numero)},
    );
  }

  /// « 12/01/2027 → 20/01/2027 » (chiffres : lisible dans toutes les langues).
  static String _dates(DateTime avant, DateTime apres) {
    String d(DateTime x) {
      final l = x.toLocal();
      return '${l.day.toString().padLeft(2, '0')}/${l.month.toString().padLeft(2, '0')}/${l.year}';
    }

    return '\u2066${d(avant)} → ${d(apres)}\u2069';
  }

  /// Délai de toute la commande. Les lignes qui ont leur propre délai (tranches) le gardent,
  /// sauf [aussi] (identifiants) qui reprennent celui de la commande. Chaque pièce concernée
  /// garde la trace dans sa fiche et ses ouvriers sont prévenus.
  Future<void> modifierDelaiCommande(
    String commandeId,
    DateTime delai, {
    required String motif,
    Set<String> aussi = const {},
    required Acteur acteur,
  }) => db.transaction(() async {
    if (motif.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
    final now = horloge.maintenant();
    final c = await (db.select(db.commandes)..where((x) => x.id.equals(commandeId))).getSingle();
    await (db.update(db.commandes)..where((x) => x.id.equals(commandeId))).write(
      CommandesCompanion(delai: Value(delai), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'commande',
      entiteId: commandeId,
      action: 'commande_modifiee',
      motif: motif.trim(),
      details: {
        'delai': {'avant': c.delai.toIso8601String(), 'apres': delai.toIso8601String()},
      },
    );
    final pieces = await (db.select(
      db.pieces,
    )..where((p) => p.commandeId.equals(commandeId) & p.statut.equals('active') & p.supprime.equals(false))).get();
    for (final p in pieces) {
      if (p.delai != null && !aussi.contains(p.id)) continue;
      final avant = p.delai ?? c.delai;
      if (p.delai != null) {
        await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
          PiecesCompanion(delai: const Value(null), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
      if (avant == delai) continue;
      await historique.journaliser(
        acteur: acteur,
        entite: 'piece',
        entiteId: p.id,
        pieceId: p.id,
        action: 'commande_modifiee',
        motif: motif.trim(),
        details: {
          'delai': {'avant': avant.toIso8601String(), 'apres': delai.toIso8601String()},
        },
      );
      await _notifications.envoyerAuxOuvriersDeLaPiece(
        p.id,
        TypeNotification.commandeModifiee,
        texte: '${_dates(avant, delai)} · ${motif.trim()}',
        acteur: acteur,
      );
    }
  });

  /// C8 — Nouvelle tranche d'une commande (ouverte ou non) : une ligne de plus, avec son délai.
  /// Elle reprend l'article, le brut et le plan de [modelePieceId] si donné.
  Future<String> ajouterLigne(
    String commandeId, {
    required String designation,
    required int quantite,
    DateTime? delai,
    String? modelePieceId,
    double? prixConvenu,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (designation.trim().isEmpty || quantite <= 0) throw const FluxException(ErreurFlux.quantiteInvalide);
    final c = await (db.select(db.commandes)..where((x) => x.id.equals(commandeId))).getSingle();
    if (c.statut == 'annulee') throw const FluxException(ErreurFlux.pieceTropAvancee);
    final modele = modelePieceId == null ? null : await flux.piece(modelePieceId);
    final max = await db
        .customSelect('SELECT IFNULL(MAX(ligne), 0) AS n FROM piece WHERE commande_id = ?1', variables: [Variable.withString(commandeId)])
        .getSingle();
    final ligne = max.read<int>('n') + 1;
    final now = horloge.maintenant();
    final p = await db
        .into(db.pieces)
        .insertReturning(
          PiecesCompanion.insert(
            commandeId: commandeId,
            ligne: ligne,
            numero: Value(c.numero == null ? null : Numerotation.piece(c.numero!, ligne)),
            designation: designation.trim(),
            reference: Value(modele?.reference),
            quantite: quantite,
            articleClientId: Value(modele?.articleClientId),
            planId: Value(modele?.planId),
            brut: Value(modele?.brut),
            matiereId: Value(modele?.matiereId),
            modeControle: Value(modele?.modeControle ?? '100'),
            priorite: Value(modele?.priorite ?? 'normale'),
            delai: Value(delai),
            prixConvenu: Value(prixConvenu ?? modele?.prixConvenu),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await historique.journaliser(
      acteur: acteur,
      entite: 'piece',
      entiteId: p.id,
      pieceId: p.id,
      action: 'ligne_ajoutee',
      type: 'creation',
      details: {'quantite': quantite, if (delai != null) 'delai': delai.toIso8601String()},
    );
    return p.id;
  });
}
