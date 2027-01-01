import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../domain/etapes.dart';
import 'atelier_repository.dart';
import '../db/database.dart';
import 'historique_repository.dart';
import 'notifications_repository.dart';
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

  /// J6 — Op.N : plus de pièces que l'opération précédente n'en a données.
  depassePrecedente,

  /// J7 — reculer alors qu'une machine travaille encore sur la pièce.
  machineAuTravail,
  machineEnDouble,
  provenanceInvalide,
  stockInsuffisant,
  operationPrecedenteNonAffectee,
  // v9 — cas réels de l'atelier
  premiereNonValidee,
  premiereEnAttente,
  horodatageInvalide,
  dejaControlee,
  machineIdentique,
  accordObligatoire,

  /// Opération faite chez un sous-traitant : elle part par l'écran Sous-traitance.
  operationExterne,

  /// Sous-traitant obligatoire pour un envoi.
  fournisseurObligatoire,

  /// v13 — une machine travaille sur la pièce : terminer ou interrompre d'abord.
  travailEnCours,

  /// v13 — moins que ce qui est déjà fait ou en cours.
  sousLeDejaFait,

  /// v13 — la pièce est trop avancée pour ce changement (livrée, payée…).
  pieceTropAvancee,

  /// v14 — L1 : BL déjà (en partie) payé : annuler les paiements d'abord.
  blDejaPaye,

  /// v14 — R1 : BL déjà facturé : la remise ne peut plus changer.
  blDejaFacture,

  /// v14 — R1 : remise négative ou plus grande que le BL.
  remiseInvalide,

  /// v14 — BL annulé : plus d'action possible.
  blAnnule,

  /// v14 — L3 : pièce sans prix et pas le droit « Livrer sans prix ».
  livraisonSansPrix,

  /// Quelqu'un d'autre a déjà fait avancer (ou reculer) la pièce.
  dejaAvancee,

  /// La pièce ne quitte le Contrôle que contrôlée.
  controleNonTermine,

  /// La pièce ne passe au Paiement que livrée par un BL.
  livraisonNonTerminee,

  /// La pièce ne va à l'Archive que payée.
  paiementNonTermine,
}

/// Options d'une opération de la gamme.
class OptionsOperation {
  const OptionsOperation({
    this.controlePremiere = false,
    this.controleApres = false,
    this.nature = 'usinage',
    this.externe = false,
    this.fournisseur,
  });

  /// Nature de l'opération (usinage, traitement thermique…), voir NaturesOperation.
  final String nature;

  /// Faite chez un sous-traitant ([fournisseur] prévu).
  final bool externe;
  final String? fournisseur;

  /// Contrôle de la 1ère pièce avant la série.
  final bool controlePremiere;

  /// Contrôle après cette opération, avant la suivante.
  final bool controleApres;
}

/// Opération terminée qui attend son contrôle intermédiaire.
class ControleIntermediaireAFaire {
  const ControleIntermediaireAFaire({
    required this.operation,
    required this.numero,
    required this.designation,
    required this.quantite,
    required this.rang,
  });
  final Operation operation;
  final String numero;
  final String designation;
  final int quantite;
  final int rang;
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
    final rows =
        await (db.select(db.etapes)
              ..where((e) => e.supprime.equals(false) & e.visible.equals(true))
              ..orderBy([(e) => OrderingTerm.asc(e.ordre)]))
            .get();
    return [for (final e in rows) e.code];
  }

  Future<Piece> piece(String id) => (db.select(db.pieces)..where((p) => p.id.equals(id))).getSingle();

  /// Pas d'achat de matière : matière fournie par le client, ou réparation d'une pièce du client.
  Future<bool> _matiereClient(Piece p) async =>
      p.reparation || (await (db.select(db.commandes)..where((c) => c.id.equals(p.commandeId))).getSingle()).matiereClient;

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
  Future<void> _verifierSortie(Piece p, {bool sansTemps = false, bool solde = false}) async {
    switch (EtapeCode.depuisCode(p.etapeActuelle)) {
      case EtapeCode.achats:
        // Lancée avec une partie de la matière reçue (A3) : la limite suffit.
        if (!await _matiereClient(p) && p.quantiteLancee == null) {
          final achat =
              await (db.select(db.achats)
                    ..where(
                      (a) =>
                          a.pieceId.equals(p.id) &
                          a.statut.equals('valide') &
                          a.supprime.equals(false) &
                          a.nature.equals('outillage').not(),
                    )
                    ..limit(1))
                  .getSingleOrNull();
          if (achat == null) throw const FluxException(ErreurFlux.achatObligatoire);
        }
      case EtapeCode.fabrication:
        if (!sansTemps) {
          final r = await db
              .customSelect(
                '''
SELECT COUNT(*) AS n FROM operation WHERE piece_id = ?1 AND supprime = 0 AND statut <> 'terminee' ''',
                variables: [Variable.withString(p.id)],
              )
              .getSingle();
          final ops = await db
              .customSelect(
                'SELECT COUNT(*) AS n FROM operation WHERE piece_id = ?1 AND supprime = 0',
                variables: [Variable.withString(p.id)],
              )
              .getSingle();
          if (ops.read<int>('n') == 0 || r.read<int>('n') > 0) throw const FluxException(ErreurFlux.fabricationNonTerminee);
        }
      case EtapeCode.tarification:
        if (p.prixFinal == null) throw const FluxException(ErreurFlux.prixObligatoire);
      // Glisser la carte dans le Kanban (ou arriver après un collègue) ne remplace ni le
      // contrôle, ni le BL, ni l'encaissement : sans BL, la pièce ne serait jamais facturée.
      case EtapeCode.controle:
        if (p.quantiteAcceptee + await quantiteRebut(p.id) < p.quantite) throw const FluxException(ErreurFlux.controleNonTermine);
      case EtapeCode.livraison:
        if (p.quantiteLivree < p.quantiteAcceptee || p.quantiteLivree < p.quantite - await quantiteRebut(p.id)) throw const FluxException(ErreurFlux.livraisonNonTerminee);
      case EtapeCode.paiement:
        if (!solde) throw const FluxException(ErreurFlux.paiementNonTermine);
      default:
        break;
    }
  }

  /// Passe la pièce à l'étape suivante. [sansTemps] : « Passer sans temps » (PC seulement),
  /// la pièce est marquée « temps non saisi ». [depuis] : étape que la personne avait à
  /// l'écran ; si un collègue l'a déjà fait avancer, on ne l'avance pas une deuxième fois.
  Future<String?> avancer(
    String pieceId, {
    required Acteur acteur,
    String? depuis,
    bool sansTemps = false,
    Map<String, Object?>? details,
  }) =>
      db.transaction(() async {
        final p = await piece(pieceId);
        if (depuis != null && p.etapeActuelle != depuis) throw const FluxException(ErreurFlux.dejaAvancee);
        await _verifierSortie(p, sansTemps: sansTemps, solde: details?['solde'] == true);
        final s = await suivante(p);
        if (s == null) throw const FluxException(ErreurFlux.dejaDerniere);
        if (sansTemps) {
          // « Passer quand même » : les fiches papier non saisies de la pièce sont ignorées (journalisé ci-dessous).
          await (db.update(db.fichesImprimees)..where((f) => f.pieceId.equals(p.id) & f.statut.equals('en_attente'))).write(
            FichesImprimeesCompanion(
              statut: const Value('ignoree'),
              updatedAt: Value(horloge.maintenant()),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
        }
        await _deplacer(
          p,
          s,
          acteur: acteur,
          type: 'avance',
          details: {...?details, if (sansTemps) 'sans_temps': true},
          tempsNonSaisi: sansTemps ? true : null,
        );
        if (p.etapeActuelle == EtapeCode.fabrication.name) {
          // F3 — la pièce quitte la Fabrication : ce qui attendait encore dans la file
          // d'une machine (reste réaffecté, retouche en trop) en sort ; sinon l'ouvrier
          // le voit toujours sur son téléphone et risque de faire des pièces en trop.
          final now = horloge.maintenant();
          // Une machine encore « en cours » (le bureau a fait passer la pièce) : l'ouvrier
          // est prévenu et son travail sort de la file aussi.
          if (await machinesAuTravail(p.id) > 0) {
            await NotificationsRepository(db, historique, horloge: horloge).envoyerAuxOuvriersDeLaPiece(p.id, TypeNotification.retrait, acteur: acteur);
          }
          await db.customUpdate(
            "UPDATE affectation SET statut = 'retiree', updated_at = ?1, appareil_origine = ?2 "
            "WHERE statut IN ('en_file', 'en_cours') AND supprime = 0 AND operation_id IN (SELECT id FROM operation WHERE piece_id = ?3)",
            variables: [Variable.withString(now.toIso8601String()), Variable<String>(acteur.appareilId), Variable.withString(p.id)],
            updates: {db.affectations},
          );
        }
        // Retour en Fabrication d'une pièce reculée alors que le travail était déjà fait (ou fini
        // entre-temps sur un téléphone) : rien à affecter, elle continue au Contrôle.
        if (s == EtapeCode.fabrication.name) {
          await AtelierRepository(db, historique, this, horloge: horloge).reprendreFabrication(pieceId, acteur: acteur);
          return (await piece(pieceId)).etapeActuelle;
        }
        // Tout est au rebut, rien à refaire ni jamais livré : ni prix, ni BL, ni paiement.
        if (s == EtapeCode.tarification.name) {
          final p2 = await piece(pieceId);
          if (p2.quantiteAcceptee == 0 && await quantiteRebut(pieceId) >= p2.quantite) {
            if (!await _aUnBl(pieceId)) {
              await _deplacer(p2, EtapeCode.archive.name, acteur: acteur, type: 'avance', details: {'tout_rebut': true});
              return EtapeCode.archive.name;
            }
            // Livrée, revenue du client puis mise au rebut : le prix est connu, le BL reste à solder.
            if (p2.prixFinal != null) return avancer(pieceId, acteur: acteur, details: {'tout_rebut': true});
          }
        }
        // Arrivée en Livraison alors que tout ce qui reste a déjà été livré en avance
        // (le reste au rebut) : rien à livrer, la pièce passe directement au Paiement.
        if (s == EtapeCode.livraison.name) {
          final p2 = await piece(pieceId);
          // (Rebut puis retour client refait : le rebut d'avant est remplacé, ces pièces restent à livrer.)
          if (p2.quantiteLivree >= p2.quantiteAcceptee &&
              p2.quantiteLivree >= p2.quantite - await quantiteRebut(pieceId)) {
            await avancer(pieceId, acteur: acteur, details: {'deja_livree': true});
            return EtapeCode.paiement.name;
          }
        }
        return s;
      });

  Future<bool> _aUnBl(String pieceId) async =>
      (await db
              .customSelect(
                "SELECT 1 FROM livraison_ligne l JOIN livraison b ON b.id = l.livraison_id "
                "WHERE l.piece_id = ?1 AND l.supprime = 0 AND b.supprime = 0 AND b.statut = 'valide' LIMIT 1",
                variables: [Variable.withString(pieceId)],
              )
              .getSingleOrNull()) !=
      null;

  /// J7 — affectations en cours (une machine travaille) sur la pièce.
  Future<int> machinesAuTravail(String pieceId) async => (await db
          .customSelect(
            "SELECT COUNT(*) AS n FROM affectation a JOIN operation o ON o.id = a.operation_id "
            "WHERE o.piece_id = ?1 AND a.supprime = 0 AND a.statut = 'en_cours'",
            variables: [Variable.withString(pieceId)],
          )
          .getSingle())
      .read<int>('n');

  /// J7 — matière sortie du magasin pour cette pièce (achats valides « du stock »).
  Future<bool> matiereDuStock(String pieceId) async =>
      (await db
          .customSelect(
            "SELECT 1 FROM mouvement_stock m JOIN achat a ON a.id = m.achat_id WHERE a.piece_id = ?1 AND a.statut = 'valide' "
            "AND m.supprime = 0 AND m.origine = 'piece' LIMIT 1",
            variables: [Variable.withString(pieceId)],
          )
          .getSingleOrNull()) !=
      null;

  /// Retour arrière (§ 3, toutes les étapes) : motif obligatoire, rien n'est effacé.
  Future<String> reculer(
    String pieceId, {
    required Acteur acteur,
    String? motifId,
    String? motifTexte,

    /// J7 — une machine travaille encore sur la pièce : reculer quand même (son travail
    /// est retiré ; une FIN qui arrive ensuite est signalée au bureau, pas perdue).
    bool forcer = false,

    /// J7 — retour à Achats : la matière prise du magasin y retourne-t-elle vraiment ?
    /// (false = elle est déjà coupée / usinée : le stock ne bouge pas).
    bool matiereRendue = true,
  }) => db.transaction(() async {
    if (motifId == null && (motifTexte == null || motifTexte.trim().isEmpty)) {
      throw const FluxException(ErreurFlux.motifObligatoire);
    }
    final p = await piece(pieceId);
    final prec = await precedente(p);
    if (prec == null) throw const FluxException(ErreurFlux.dejaPremiere);
    final now = horloge.maintenant();
    // Défaire proprement ce que l'étape quittée avait validé.
    if (p.etapeActuelle == EtapeCode.fabrication.name) {
      if (!forcer && await machinesAuTravail(p.id) > 0) throw const FluxException(ErreurFlux.machineAuTravail);
      // Les ouvriers qui avaient la pièce dans leur file sont prévenus : elle n'y est plus.
      await NotificationsRepository(db, historique, horloge: horloge).envoyerAuxOuvriersDeLaPiece(p.id, TypeNotification.retrait, acteur: acteur);
      await db.customUpdate(
        "UPDATE affectation SET statut = 'retiree', updated_at = ?1, appareil_origine = ?2 "
        "WHERE statut IN ('en_file', 'en_cours') AND operation_id IN (SELECT id FROM operation WHERE piece_id = ?3)",
        variables: [Variable.withString(now.toIso8601String()), Variable<String>(acteur.appareilId), Variable.withString(p.id)],
        updates: {db.affectations},
      );
    }
    if (p.etapeActuelle == EtapeCode.controle.name && prec == EtapeCode.fabrication.name) {
      // F1 — Contrôle → Fabrication : les pièces pas encore acceptées repartent en
      // retouche (comme un rejet au contrôle), sinon la pièce resterait en Fabrication
      // avec ses opérations « terminées » : impossible à réaffecter.
      final aReprendre = (p.quantiteFaite - p.quantiteAcceptee).clamp(1, p.quantite + p.quantiteARefaire);
      await db
          .into(db.controles)
          .insert(
            ControlesCompanion.insert(
              pieceId: p.id,
              controleurId: acteur.utilisateurId ?? '',
              resultat: 'non_conforme',
              motifId: Value(motifId),
              motifTexte: Value(motifTexte?.trim().isEmpty ?? true ? null : motifTexte!.trim()),
              quantiteControlee: aReprendre,
              quantiteRejetee: Value(aReprendre),
              mode: p.modeControle,
              date: now,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
      final ops = await operations(p.id);
      if (ops.isNotEmpty) {
        await (db.update(db.operations)..where((o) => o.id.equals(ops.last.id))).write(
          OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
    }
    if (prec == EtapeCode.controle.name) {
      // Tout est déjà chez le client : plus rien à contrôler ici (« Retour client », ou annuler le BL).
      if (p.quantiteLivree >= p.quantite) throw const FluxException(ErreurFlux.pieceTropAvancee);
      // On revient au Contrôle : il est à refaire (sauf ce qui est déjà chez le client). Sinon
      // des pièces rejetées cette fois-ci resteraient « acceptées », donc livrables.
      await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(PiecesCompanion(quantiteAcceptee: Value(p.quantiteLivree)));
    }
    if (prec == EtapeCode.achats.name) {
      // On revient à Achats : l'achat confirmé par erreur est annulé (jamais supprimé),
      // et la matière prise du magasin y retourne.
      final valides = await (db.select(db.achats)..where((a) => a.pieceId.equals(p.id) & a.statut.equals('valide'))).get();
      if (matiereRendue) await stock.annulerSortiesAchats([for (final a in valides) a.id], acteur: acteur);
      await (db.update(db.achats)..where((a) => a.pieceId.equals(p.id) & a.statut.equals('valide'))).write(
        AchatsCompanion(statut: const Value('annule'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
    }
    await _deplacer(
      p,
      prec,
      acteur: acteur,
      type: 'retour',
      motif: motifId ?? motifTexte?.trim(),
      details: {if (motifTexte != null && motifTexte.trim().isNotEmpty) 'texte': motifTexte.trim()},
    );
    return prec;
  });

  Future<void> _deplacer(
    Piece p,
    String vers, {
    required Acteur acteur,
    required String type,
    String? motif,
    Map<String, Object?>? details,
    bool? tempsNonSaisi,
  }) async {
    final now = horloge.maintenant();
    await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
      PiecesCompanion(
        etapeActuelle: Value(vers),
        tempsNonSaisi: tempsNonSaisi == null ? const Value.absent() : Value(tempsNonSaisi),
        statut: vers == EtapeCode.archive.name ? const Value('archivee') : const Value('active'),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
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

    /// Options de chaque opération (même ordre) : 1ère pièce, contrôle après…
    List<OptionsOperation>? options,
    String? brut,
    String? matiereId,
    required Acteur acteur,
  }) => db.transaction(() async {
    final now = horloge.maintenant();
    final existantes =
        await (db.select(db.operations)
              ..where((o) => o.pieceId.equals(pieceId) & o.supprime.equals(false))
              ..orderBy([(o) => OrderingTerm.asc(o.ordre)]))
            .get();
    final gardees = existantes.where((o) => o.statut != 'a_faire').toList();
    for (final o in existantes.where((o) => o.statut == 'a_faire')) {
      await (db.update(db.operations)..where((x) => x.id.equals(o.id))).write(
        OperationsCompanion(supprime: const Value(true), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
    }
    var ordre = gardees.isEmpty ? 0 : gardees.last.ordre;
    for (var i = 0; i < operations.length; i++) {
      final op = operations[i];
      if (op.description.trim().isEmpty) continue;
      final estime = minutesEstimees != null && i < minutesEstimees.length ? minutesEstimees[i] : null;
      final opt = options != null && i < options.length ? options[i] : const OptionsOperation();
      ordre += 10;
      await db
          .into(db.operations)
          .insert(
            OperationsCompanion.insert(
              pieceId: pieceId,
              ordre: ordre,
              description: op.description.trim(),
              typeMachine: Value(op.typeMachine == null || op.typeMachine!.trim().isEmpty ? null : op.typeMachine!.trim()),
              minutesEstimees: Value(estime != null && estime > 0 ? estime : null),
              controlePremiere: Value(opt.controlePremiere),
              controleApres: Value(opt.controleApres),
              nature: Value(opt.nature),
              externe: Value(opt.externe),
              fournisseur: Value(opt.externe && (opt.fournisseur?.trim().isNotEmpty ?? false) ? opt.fournisseur!.trim() : null),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
    }
    await (db.update(db.pieces)..where((p) => p.id.equals(pieceId))).write(
      PiecesCompanion(
        brut: Value(brut == null || brut.trim().isEmpty ? null : brut.trim()),
        matiereId: Value(matiereId),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'piece',
      entiteId: pieceId,
      pieceId: pieceId,
      action: 'preparation',
      details: {'operations': operations.length},
    );
  });

  Future<List<Operation>> operations(String pieceId) =>
      (db.select(db.operations)
            ..where((o) => o.pieceId.equals(pieceId) & o.supprime.equals(false))
            ..orderBy([(o) => OrderingTerm.asc(o.ordre)]))
          .get();

  // ------------------------------------------------------------ Achats
  /// Fournisseurs déjà saisis aux Achats, du plus récent au plus ancien (auto-complétion).
  Future<List<String>> fournisseursConnus() async {
    final r = await db
        .customSelect(
          "SELECT fournisseur, MAX(updated_at) AS d FROM achat WHERE fournisseur IS NOT NULL AND TRIM(fournisseur) <> '' "
          "AND supprime = 0 GROUP BY fournisseur ORDER BY d DESC LIMIT 200",
          readsFrom: {db.achats},
        )
        .get();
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
  }) => db.transaction(() async {
    if (quantite < 0 || quantiteStock < 0 || (prix ?? 0) < 0 || (prixStock ?? 0) < 0) {
      throw const FluxException(ErreurFlux.quantiteInvalide);
    }
    if (quantite == 0 && quantiteStock == 0) throw const FluxException(ErreurFlux.provenanceInvalide);
    final now = horloge.maintenant();
    final p = await piece(pieceId);
    if (p.etapeActuelle != EtapeCode.achats.name) throw const FluxException(ErreurFlux.dejaAvancee);
    // Article du magasin : la ligne prend son unité, et la quantité sort du stock.
    final article = articleStockId == null || quantiteStock == 0 ? null : await stock.article(articleStockId);
    Future<String> ligne(String origine, double q, double? valeur, String? f, String u) async =>
        (await db
                .into(db.achats)
                .insertReturning(
                  AchatsCompanion.insert(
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
                  ),
                ))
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
    await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
      PiecesCompanion(matiereDisponible: const Value(true), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await avancer(
      pieceId,
      acteur: acteur,
      details: {if (quantite > 0) 'achat_qte': quantite, if (quantiteStock > 0) 'stock_qte': quantiteStock, 'unite': unite},
    );
  });

  // ------------------------------------------------------------ Contrôle
  /// Pièces mises au rebut au contrôle et PAS refaites (on livre moins).
  Future<int> quantiteRebut(String pieceId) async =>
      (await db
              .customSelect(
                "SELECT IFNULL(SUM(quantite_rejetee), 0) AS n FROM controle WHERE piece_id = ?1 AND supprime = 0 AND resultat = 'rebut' AND refaire = 0",
                variables: [Variable.withString(pieceId)],
              )
              .getSingle())
          .read<int>('n');

  /// Retour à une étape donnée (BL annulé → Livraison, chèque rejeté → Paiement…).
  /// Une pièce archivée redevient active.
  Future<void> revenirA(String pieceId, String etape, {required Acteur acteur, String? motif, Map<String, Object?>? details}) async {
    final p = await piece(pieceId);
    if (p.etapeActuelle == etape && p.statut == 'active') return;
    await _deplacer(p, etape, acteur: acteur, type: 'retour', motif: motif, details: details);
  }

  /// Retour en Fabrication (FIN annulée, pièces à refaire, retour client…).
  Future<void> revenirEnFabrication(String pieceId, {required Acteur acteur, String? motif, Map<String, Object?>? details}) async {
    final p = await piece(pieceId);
    if (p.etapeActuelle == EtapeCode.fabrication.name) return;
    await _deplacer(p, EtapeCode.fabrication.name, acteur: acteur, type: 'retour', motif: motif, details: details);
  }

  /// [n] pièces à refaire en plus (rebut au contrôle, retour client) : la fabrication
  /// vise quantité + à refaire ; toutes les opérations sont rouvertes pour elles.
  Future<void> ajouterARefaire(String pieceId, int n, {required Acteur acteur, String? motif}) async {
    if (n <= 0) return;
    final now = horloge.maintenant();
    final p = await piece(pieceId);
    await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
      PiecesCompanion(quantiteARefaire: Value(p.quantiteARefaire + n), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await (db.update(db.operations)..where((o) => o.pieceId.equals(pieceId) & o.statut.equals('terminee') & o.supprime.equals(false)))
        .write(OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
    await revenirEnFabrication(pieceId, acteur: acteur, motif: motif, details: {'a_refaire': n});
    // Plus de pièces déclarées que commandées : celles en trop remplacent le rebut.
    if ((await piece(pieceId)).etapeActuelle == EtapeCode.fabrication.name) {
      await AtelierRepository(db, historique, this, horloge: horloge).reprendreFabrication(pieceId, acteur: acteur);
    }
  }

  /// Contrôle (final) d'une quantité. Les rejetées sont, au choix :
  /// - à RETOUCHER (retour en Fabrication, réaffectation par le répartiteur) ;
  /// - au REBUT : perdues ([refaire] = false : on livre moins ; true : refaites, la
  ///   fabrication repart pour elles depuis la 1ère opération) ;
  /// - acceptées sous DÉROGATION ([derogationAccord] = qui l'a accepté chez le client) :
  ///   comptées comme acceptées, mentionnées sur le BL.
  /// Tout accepté → étape suivante.
  Future<void> enregistrerControle(
    String pieceId, {
    required int quantiteControlee,
    int quantiteRejetee = 0,
    String? motifId,
    String? motifTexte,
    String mode = '100',
    bool rebut = false,
    bool refaire = false,
    String? derogationAccord,
    String? photoDefaut,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (quantiteControlee <= 0 || quantiteRejetee < 0 || quantiteRejetee > quantiteControlee) {
      throw const FluxException(ErreurFlux.quantiteInvalide);
    }
    if (quantiteRejetee > 0 && motifId == null && (motifTexte == null || motifTexte.trim().isEmpty)) {
      throw const FluxException(ErreurFlux.motifObligatoire);
    }
    final derogation = derogationAccord != null;
    if (derogation && derogationAccord.trim().isEmpty) throw const FluxException(ErreurFlux.accordObligatoire);
    final now = horloge.maintenant();
    final p = await piece(pieceId);
    if (p.etapeActuelle != EtapeCode.controle.name) throw const FluxException(ErreurFlux.dejaAvancee);
    // Jamais plus que ce qui reste à accepter (500 contrôlées sur 82 : faute de frappe).
    final restant = p.quantite - p.quantiteAcceptee;
    if (quantiteControlee > (restant > 0 ? restant : p.quantite)) throw const FluxException(ErreurFlux.quantiteInvalide);
    final acceptees = quantiteControlee - quantiteRejetee;
    Future<void> ligne(String resultat, int controlee, int rejetee) => db
        .into(db.controles)
        .insert(
          ControlesCompanion.insert(
            pieceId: pieceId,
            controleurId: acteur.utilisateurId ?? '',
            resultat: resultat,
            photoDefaut: Value(photoDefaut),
            motifId: Value(rejetee > 0 ? motifId : null),
            motifTexte: Value(rejetee == 0 || (motifTexte?.trim().isEmpty ?? true) ? null : motifTexte!.trim()),
            quantiteControlee: controlee,
            quantiteRejetee: Value(rejetee),
            mode: mode,
            date: now,
            refaire: Value(rebut && refaire),
            derogationAccord: Value(resultat == 'derogation' ? derogationAccord!.trim() : null),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    if (derogation && quantiteRejetee > 0) {
      // Deux lignes : les conformes, puis celles acceptées sous dérogation.
      if (acceptees > 0) await ligne('conforme', acceptees, 0);
      await ligne('derogation', quantiteRejetee, quantiteRejetee);
    } else {
      // Rejetées : « non_conforme » = à retoucher, « rebut » = perdues.
      await ligne(quantiteRejetee == 0 ? 'conforme' : (rebut ? 'rebut' : 'non_conforme'), quantiteControlee, quantiteRejetee);
    }
    final totalAccepte = (p.quantiteAcceptee + acceptees + (derogation ? quantiteRejetee : 0)).clamp(0, p.quantite);
    await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
      PiecesCompanion(
        quantiteAcceptee: Value(totalAccepte),
        // Mode d'un échantillon qui a trouvé un défaut : le reste passe au 100 % (voir passerEn100).
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'piece',
      entiteId: pieceId,
      pieceId: pieceId,
      action: quantiteRejetee == 0
          ? 'controle_conforme'
          : derogation
          ? 'controle_derogation'
          : (rebut ? 'controle_rebut' : 'controle_rejet'),
      motif: quantiteRejetee > 0 ? (motifId ?? motifTexte) : null,
      details: {
        'controlee': quantiteControlee,
        'rejetee': quantiteRejetee,
        if (rebut) 'rebut': true,
        if (rebut && refaire) 'refaire': true,
        if (derogation) 'derogation': derogationAccord.trim(),
      },
    );
    if (quantiteRejetee > 0 && derogation) {
      if (totalAccepte + await quantiteRebut(pieceId) >= p.quantite) await avancer(pieceId, acteur: acteur);
    } else if (quantiteRejetee > 0 && rebut && refaire) {
      // Rebut à refaire : la fabrication repart pour ces pièces.
      await ajouterARefaire(pieceId, quantiteRejetee, acteur: acteur, motif: motifId ?? motifTexte);
    } else if (quantiteRejetee > 0 && rebut) {
      // Rebut : les bonnes continuent ; la pièce avance quand acceptées + rebut = quantité.
      if (totalAccepte + await quantiteRebut(pieceId) >= p.quantite) await avancer(pieceId, acteur: acteur);
    } else if (quantiteRejetee > 0) {
      // Retour en Fabrication pour retouche : la dernière opération est rouverte.
      final ops = await operations(pieceId);
      if (ops.isNotEmpty) {
        await (db.update(db.operations)..where((o) => o.id.equals(ops.last.id))).write(
          OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
      final p2 = await piece(pieceId);
      await _deplacer(
        p2,
        EtapeCode.fabrication.name,
        acteur: acteur,
        type: 'retour',
        motif: motifId ?? motifTexte,
        details: {'rejet': quantiteRejetee},
      );
    } else if (totalAccepte >= p.quantite) {
      await avancer(pieceId, acteur: acteur);
    }
  });

  /// Le contrôle par échantillon a trouvé un défaut : le reste de la pièce est
  /// contrôlé à 100 %.
  Future<void> passerEn100(String pieceId, {required Acteur acteur}) async {
    await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
      PiecesCompanion(modeControle: const Value('100'), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(acteur: acteur, entite: 'piece', entiteId: pieceId, pieceId: pieceId, action: 'controle_passe_100');
  }

  // ------------------------------------------------------------ Contrôle intermédiaire
  /// Contrôle APRÈS une opération (« contrôle après » coché dans la gamme), avant la
  /// suivante. Rejetées : RETOUCHE (même machine, même ouvrier, en tête de sa file)
  /// ou REBUT À REFAIRE (la fabrication repart pour elles). Tant que ce contrôle n'est
  /// pas conforme, l'opération suivante attend.
  Future<void> enregistrerControleIntermediaire(
    String operationId, {
    required int quantiteControlee,
    int quantiteRejetee = 0,
    String? motifId,
    String? motifTexte,
    bool rebut = false,
    String? derogationAccord,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (quantiteControlee <= 0 || quantiteRejetee < 0 || quantiteRejetee > quantiteControlee) {
      throw const FluxException(ErreurFlux.quantiteInvalide);
    }
    if (quantiteRejetee > 0 && motifId == null && (motifTexte == null || motifTexte.trim().isEmpty)) {
      throw const FluxException(ErreurFlux.motifObligatoire);
    }
    final derogation = derogationAccord != null;
    if (derogation && derogationAccord.trim().isEmpty) throw const FluxException(ErreurFlux.accordObligatoire);
    final op = await (db.select(db.operations)..where((o) => o.id.equals(operationId))).getSingle();
    final now = horloge.maintenant();
    // Jamais daté avant la dernière FIN contrôlée (heure du PC reculée entre-temps) :
    // l'opération suivante ne s'ouvrirait plus.
    final r = await db
        .customSelect(
          'SELECT pt.horodatage FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id '
          'WHERE af.operation_id = ?1 AND pt.supprime = 0 ORDER BY julianday(pt.horodatage) DESC LIMIT 1',
          variables: [Variable.withString(op.id)],
        )
        .getSingleOrNull();
    final dernierPointage = r == null ? null : DateTime.parse(r.read<String>('horodatage'));
    final date = dernierPointage != null && dernierPointage.isAfter(now) ? dernierPointage : now;
    final resultat = quantiteRejetee == 0 ? 'conforme' : (derogation ? 'derogation' : (rebut ? 'rebut' : 'non_conforme'));
    await db
        .into(db.controles)
        .insert(
          ControlesCompanion.insert(
            pieceId: op.pieceId,
            controleurId: acteur.utilisateurId ?? '',
            resultat: resultat,
            motifId: Value(quantiteRejetee > 0 ? motifId : null),
            motifTexte: Value(quantiteRejetee == 0 || (motifTexte?.trim().isEmpty ?? true) ? null : motifTexte!.trim()),
            quantiteControlee: quantiteControlee,
            quantiteRejetee: Value(quantiteRejetee),
            mode: '100',
            date: date,
            type: const Value('intermediaire'),
            operationId: Value(op.id),
            refaire: Value(rebut),
            derogationAccord: Value(derogation ? derogationAccord.trim() : null),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await historique.journaliser(
      acteur: acteur,
      entite: 'operation',
      entiteId: op.id,
      pieceId: op.pieceId,
      action: 'controle_intermediaire_$resultat',
      motif: quantiteRejetee > 0 ? (motifId ?? motifTexte) : null,
      details: {'operation': op.description, 'controlee': quantiteControlee, 'rejetee': quantiteRejetee},
    );
    if (quantiteRejetee == 0 || derogation) return;
    if (rebut) {
      await ajouterARefaire(op.pieceId, quantiteRejetee, acteur: acteur, motif: motifId ?? motifTexte);
      return;
    }
    // Retouche : sur la machine (et chez l'ouvrier) de la dernière affectation de l'opération.
    final derniere =
        await (db.select(db.affectations)
              ..where((a) => a.operationId.equals(op.id) & a.supprime.equals(false) & a.statut.equals('terminee'))
              ..orderBy([(a) => OrderingTerm.desc(a.updatedAt)])
              ..limit(1))
            .getSingleOrNull();
    await (db.update(db.operations)..where((o) => o.id.equals(op.id))).write(
      OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    if (derniere != null) {
      final rang = await db
          .customSelect(
            "SELECT IFNULL(MIN(rang_file), 1) AS r FROM affectation WHERE machine_id = ?1 AND supprime = 0 AND statut = 'en_file'",
            variables: [Variable.withString(derniere.machineId)],
          )
          .getSingle();
      await db
          .into(db.affectations)
          .insert(
            AffectationsCompanion.insert(
              operationId: op.id,
              machineId: derniere.machineId,
              ouvrierId: Value(derniere.ouvrierId),
              quantite: quantiteRejetee,
              rangFile: rang.read<int>('r') - 1,
              retouche: const Value(true),
              premiereStatut: const Value('validee'),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
    }
  });

  /// Opérations terminées qui attendent leur contrôle intermédiaire.
  /// FROM … WHERE des opérations terminées qui attendent leur contrôle intermédiaire.
  static const sqlFromControlesIntermediaires = '''
FROM operation o JOIN piece p ON p.id = o.piece_id
WHERE o.supprime = 0 AND o.controle_apres = 1 AND o.statut = 'terminee' AND p.supprime = 0 AND p.statut = 'active'
  AND p.etape_actuelle = 'fabrication'
  AND EXISTS (SELECT 1 FROM operation o3 WHERE o3.piece_id = o.piece_id AND o3.supprime = 0 AND o3.ordre > o.ordre)
  AND NOT EXISTS (SELECT 1 FROM controle c WHERE c.operation_id = o.id AND c.type = 'intermediaire' AND c.supprime = 0
      AND c.resultat IN ('conforme','derogation')
      AND julianday(c.date) >= IFNULL((SELECT MAX(julianday(pt.horodatage)) FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id
          WHERE af.operation_id = o.id AND pt.type = 'fin' AND pt.supprime = 0), 0))
  AND NOT EXISTS (SELECT 1 FROM affectation a WHERE a.operation_id = o.id AND a.supprime = 0 AND a.statut IN ('en_file','en_cours'))
''';

  Stream<List<ControleIntermediaireAFaire>> surveillerControlesIntermediaires() => db
      .customSelect(
        '''
SELECT o.*, IFNULL(p.numero, '—') AS numero, p.designation, p.quantite + p.quantite_a_refaire AS qte,
  (SELECT COUNT(*) FROM operation o2 WHERE o2.piece_id = o.piece_id AND o2.supprime = 0 AND o2.ordre <= o.ordre) AS rang
${sqlFromControlesIntermediaires}ORDER BY o.updated_at''',
        readsFrom: {db.operations, db.pieces, db.controles, db.affectations, db.pointages},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            ControleIntermediaireAFaire(
              operation: db.operations.map(r.data),
              numero: r.read<String>('numero'),
              designation: r.read<String>('designation'),
              quantite: r.read<int>('qte'),
              rang: r.read<int>('rang'),
            ),
        ],
      );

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
  }) => db.transaction(() async {
    if (prixUnitaire < 0) throw const FluxException(ErreurFlux.quantiteInvalide);
    if ((await piece(pieceId)).etapeActuelle != EtapeCode.tarification.name) throw const FluxException(ErreurFlux.dejaAvancee);
    final now = horloge.maintenant();
    await db
        .into(db.tarifications)
        .insert(
          TarificationsCompanion.insert(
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
          ),
        );
    await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
      PiecesCompanion(prixFinal: Value(prixUnitaire), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    // L3 — BL déjà livrés sans prix (non facturés) : le prix est reporté sur leurs lignes.
    await db.customUpdate(
      '''
UPDATE livraison_ligne SET prix_unitaire = ?1, updated_at = ?2, appareil_origine = ?3
WHERE piece_id = ?4 AND supprime = 0 AND prix_unitaire IS NULL
  AND livraison_id IN (SELECT l.id FROM livraison l WHERE l.statut = 'valide' AND l.supprime = 0
    AND NOT EXISTS (SELECT 1 FROM facture f WHERE f.livraison_id = l.id AND f.supprime = 0 AND f.statut = 'valide'))''',
      variables: [
        Variable.withReal(prixUnitaire),
        Variable.withString(now.toIso8601String()),
        Variable<String>(acteur.appareilId),
        Variable.withString(pieceId),
      ],
      updates: {db.livraisonLignes},
    );
    await avancer(pieceId, acteur: acteur, details: {'prix': prixUnitaire});
  });

  /// Temps réel pointé (minutes) : somme des intervalles Début/Reprise → Pause/Fin.
  Future<double> tempsReelMinutes(String pieceId) async {
    final rows = await db
        .customSelect(
          '''
SELECT pt.affectation_id AS a, pt.type AS t, pt.horodatage AS h FROM pointage pt
JOIN affectation af ON af.id = pt.affectation_id JOIN operation o ON o.id = af.operation_id
WHERE o.piece_id = ?1 AND pt.supprime = 0 ORDER BY pt.affectation_id, pt.horodatage''',
          variables: [Variable.withString(pieceId)],
        )
        .get();
    return calculerMinutes([for (final r in rows) (r.read<String>('a'), r.read<String>('t'), DateTime.parse(r.read<String>('h')))]);
  }

  /// Calcul pur (testé) : chaque affectation est une suite debut/pause/reprise/fin.
  static double calculerMinutes(List<(String, String, DateTime)> pointages) {
    var total = Duration.zero;
    final ouverts = <String, DateTime>{};
    for (final (aff, type, h) in pointages) {
      if (type == 'debut' || type == 'reprise' || type == 'reglage') {
        // Réglage → DÉBUT (ou FIN annulée → reprise) : le temps continue sans trou.
        final d = ouverts[aff];
        if (d != null && h.isAfter(d)) total += h.difference(d);
        ouverts[aff] = h;
      } else if (type == 'pause' || type == 'fin') {
        final d = ouverts.remove(aff);
        if (d != null && h.isAfter(d)) total += h.difference(d);
      }
    }
    return total.inSeconds / 60;
  }
}
