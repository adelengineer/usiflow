import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../core/util/periode.dart';
import '../../core/util/recherche_sql.dart';
import '../../domain/etapes.dart';
import '../db/database.dart';
import 'commandes_repository.dart';
import 'encaissements_repository.dart';
import 'flux_repository.dart';
import 'historique_repository.dart';

/// Pièce prête à livrer (acceptée au contrôle, pas encore toute livrée).
class PieceALivrer {
  const PieceALivrer({
    required this.piece,
    required this.clientId,
    required this.societe,
    required this.commandeNumero,
    required this.delai,
  });
  final Piece piece;
  final String clientId;
  final String societe;
  final String commandeNumero;
  final DateTime delai;

  int get disponible => piece.quantiteAcceptee - piece.quantiteLivree;
}

/// Où en est le paiement d'un BL. [sansObjet] : annulé, sans prix, ou rien à payer.
enum EtatPaiementBl { sansObjet, nonPaye, partiel, paye, perte }

class BonLivraison {
  const BonLivraison({
    required this.livraison,
    required this.societe,
    required this.lignes,
    this.derogations = const {},
    this.tracabilite = const {},
    this.bcClients = const [],
    this.paye = 0,
    this.aPayer,
    this.enPerte = false,
    this.chequeEnAttente = false,
  });
  final Livraison livraison;

  /// Déjà payé (DA) et total dû (TTC si une facture avec TVA existe).
  final double paye;
  final double? aPayer;

  /// Une partie a été passée en perte / un chèque reçu n'est pas encore encaissé.
  final bool enPerte, chequeEnAttente;

  double get reste {
    final r = (aPayer ?? montant) - paye;
    return r < 0.5 ? 0 : r;
  }

  EtatPaiementBl get etatPaiement {
    if (annule || (aPayer ?? montant) < 0.5) return EtatPaiementBl.sansObjet;
    if (reste == 0) return enPerte ? EtatPaiementBl.perte : EtatPaiementBl.paye;
    return paye >= 0.5 ? EtatPaiementBl.partiel : EtatPaiementBl.nonPaye;
  }

  final String societe;
  final List<({String pieceId, String numero, String designation, int quantite, double? prixUnitaire})> lignes;

  /// Pièces acceptées sous dérogation client (par numéro de pièce) : mention sur le BL.
  final Map<String, ({int n, String qui})> derogations;

  /// Traçabilité matière (A6) par numéro de pièce : N° de coulée et de certificat.
  final Map<String, ({String? coulees, String? certificats})> tracabilite;

  /// C3 — N° des bons de commande du client des lignes livrées.
  final List<String> bcClients;

  /// Montant du BL en DA (lignes avec prix seulement), remise (R1) déduite.
  double get montant => ((brut - (livraison.remise ?? 0)) * 100).roundToDouble() / 100;

  /// Σ lignes avant remise (DA).
  /// Arrondi au centime (R12) : évite 6 172 838,999999997 DA dans les comparaisons et les cumuls.
  double get brut => (lignes.fold<double>(0, (s, l) => s + (l.prixUnitaire ?? 0) * l.quantite) * 100).roundToDouble() / 100;

  /// L3 — au moins une ligne sans prix (prix fixé plus tard en Tarification).
  bool get sansPrix => lignes.any((l) => l.prixUnitaire == null);
  bool get annule => livraison.statut == 'annule';
}

/// Livraison : bons de livraison (partiels possibles), numérotés par le Serveur.
/// Décision sur des pièces renvoyées par le client (L2).
enum DecisionRetour { retouche, refabrication, avoir }

class LivraisonsRepository {
  LivraisonsRepository(this.db, this.historique, this.flux, {Horloge? horloge})
    : horloge = horloge ?? const HorlogeSysteme(),
      numerotation = NumerotationServeur(db, horloge: horloge),
      encaissements = EncaissementsRepository(db, historique, flux, horloge: horloge);

  final EncaissementsRepository encaissements;

  final AppDatabase db;
  final HistoriqueRepository historique;
  final FluxRepository flux;
  final Horloge horloge;
  final NumerotationServeur numerotation;

  Stream<List<PieceALivrer>> surveillerALivrer() => db
      .customSelect(
        '''
SELECT p.*, c.client_id AS client_id, cl.societe AS societe, IFNULL(c.numero, c.numero_provisoire) AS cmd,
  IFNULL(p.delai, c.delai) AS delai_eff
FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
WHERE p.supprime = 0 AND p.statut = 'active' AND p.quantite_acceptee > p.quantite_livree
  -- Livraison partielle des pièces déjà acceptées, même si le reste est en retouche.
  AND p.etape_actuelle IN ('livraison', 'fabrication', 'controle', 'tarification')
ORDER BY cl.societe, p.numero''',
        readsFrom: {db.pieces, db.commandes, db.clients},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            PieceALivrer(
              piece: db.pieces.map(r.data),
              clientId: r.read<String>('client_id'),
              societe: r.read<String>('societe'),
              commandeNumero: r.readNullable<String>('cmd') ?? '—',
              delai: DateTime.parse(r.read<String>('delai_eff')),
            ),
        ],
      );

  /// Derniers BL ; [livraisonId] : ce seul BL (facture d'un BL ancien sans tout charger).
  /// [filtre] : cherche dans TOUS les BL (n°, client, réceptionnaire, pièces livrées), pas
  /// seulement dans les [limite] derniers.
  Stream<List<BonLivraison>> surveillerBons({
    int limite = 100,
    String? livraisonId,
    String filtre = '',
    String? clientId,
    Periode? periode,
    bool parClient = true,
  }) {
    final f = conditionRecherche(filtre, [
      'l.numero_bl',
      if (parClient) 'cl.societe',
      'l.recu_par',
      "(SELECT group_concat(IFNULL(p.numero, '') || ' ' || p.designation || ' ' || IFNULL(p.reference, ''), ' ') FROM livraison_ligne ll "
          'JOIN piece p ON p.id = ll.piece_id WHERE ll.livraison_id = l.id AND ll.supprime = 0)',
      "(SELECT group_concat(f.numero, ' ') FROM facture f WHERE f.livraison_id = l.id AND f.supprime = 0)",
    ], premiere: 6);
    return db
        .customSelect(
          '''
SELECT l.*, cl.societe AS societe FROM livraison l JOIN client cl ON cl.id = l.client_id
WHERE l.supprime = 0 AND (?2 IS NULL OR l.id = ?2) AND (?3 IS NULL OR l.client_id = ?3)
  AND (?4 IS NULL OR l.date >= ?4) AND (?5 IS NULL OR l.date < ?5) AND (${f.sql})
ORDER BY l.date DESC, l.numero_bl DESC LIMIT ?1''',
          variables: [
            Variable.withInt(limite),
            Variable<String>(livraisonId),
            Variable<String>(clientId),
            Variable<String>(periode?.sqlDebut),
            Variable<String>(periode?.sqlFin),
            ...f.variables,
          ],
          readsFrom: {db.livraisons, db.clients, db.livraisonLignes, db.achats, db.commandes, db.paiements, db.factures},
        )
        .watch()
        .asyncMap((rows) async {
          final bons = <BonLivraison>[];
          for (final r in rows) {
            final l = db.livraisons.map(r.data);
            final lignes = await db
                .customSelect(
                  '''
SELECT ll.piece_id AS pid, IFNULL(p.numero, '—') AS numero, p.designation, ll.quantite, ll.prix_unitaire,
  (SELECT SUM(c.quantite_rejetee) FROM controle c WHERE c.piece_id = p.id AND c.supprime = 0 AND c.resultat = 'derogation') AS derog,
  (SELECT group_concat(DISTINCT c.derogation_accord) FROM controle c WHERE c.piece_id = p.id AND c.supprime = 0 AND c.resultat = 'derogation') AS derog_qui,
  (SELECT group_concat(DISTINCT a.numero_coulee) FROM achat a WHERE a.piece_id = p.id AND a.supprime = 0 AND a.statut <> 'annule' AND a.numero_coulee IS NOT NULL) AS coulees,
  (SELECT group_concat(DISTINCT a.numero_certificat) FROM achat a WHERE a.piece_id = p.id AND a.supprime = 0 AND a.statut <> 'annule' AND a.numero_certificat IS NOT NULL) AS certificats
FROM livraison_ligne ll JOIN piece p ON p.id = ll.piece_id WHERE ll.livraison_id = ?1 AND ll.supprime = 0''',
                  variables: [Variable.withString(l.id)],
                )
                .get();
            final bc = await db
                .customSelect(
                  'SELECT DISTINCT c.bc_client AS bc FROM livraison_ligne ll JOIN piece p ON p.id = ll.piece_id JOIN commande c ON c.id = p.commande_id '
                  'WHERE ll.livraison_id = ?1 AND ll.supprime = 0 AND c.bc_client IS NOT NULL ORDER BY c.bc_client',
                  variables: [Variable.withString(l.id)],
                )
                .get();
            final paiement = await encaissements.detail(l.id);
            bons.add(
              BonLivraison(
                livraison: l,
                paye: paiement.paye,
                aPayer: paiement.aPayer,
                enPerte: paiement.paiements.any((x) => x.mode == 'perte'),
                chequeEnAttente: paiement.paiements.any((x) => x.mode == 'cheque' && x.chequeStatut == 'recu'),
                societe: r.read<String>('societe'),
                bcClients: [for (final x in bc) x.read<String>('bc')],
                derogations: {
                  for (final x in lignes)
                    if ((x.readNullable<int>('derog') ?? 0) > 0)
                      x.read<String>('numero'): (n: x.read<int>('derog'), qui: x.readNullable<String>('derog_qui') ?? ''),
                },
                tracabilite: {
                  for (final x in lignes)
                    if (x.readNullable<String>('coulees') != null || x.readNullable<String>('certificats') != null)
                      x.read<String>('numero'): (
                        coulees: x.readNullable<String>('coulees')?.replaceAll(',', ', '),
                        certificats: x.readNullable<String>('certificats')?.replaceAll(',', ', '),
                      ),
                },
                lignes: [
                  for (final x in lignes)
                    (
                      pieceId: x.read<String>('pid'),
                      numero: x.read<String>('numero'),
                      designation: x.read<String>('designation'),
                      quantite: x.read<int>('quantite'),
                      prixUnitaire: x.readNullable<double>('prix_unitaire'),
                    ),
                ],
              ),
            );
          }
          return bons;
        });
  }

  /// Clients ayant au moins un BL (filtre « Client »).
  Stream<Map<String, String>> surveillerClientsBons() => db
      .customSelect(
        'SELECT cl.id AS id, cl.societe AS societe FROM client cl WHERE cl.id IN (SELECT l.client_id FROM livraison l WHERE l.supprime = 0) ORDER BY cl.societe',
        readsFrom: {db.livraisons, db.clients},
      )
      .watch()
      .map((rows) => {for (final r in rows) r.read<String>('id'): r.read<String>('societe')});

  /// Dernier BL valide d'une pièce (« Aller à la pièce » à l'étape Paiement).
  Future<String?> dernierBonDeLaPiece(String pieceId) async =>
      (await db
              .customSelect(
                "SELECT l.id AS id FROM livraison_ligne ll JOIN livraison l ON l.id = ll.livraison_id "
                "WHERE ll.piece_id = ?1 AND ll.supprime = 0 AND l.supprime = 0 AND l.statut = 'valide' ORDER BY l.date DESC LIMIT 1",
                variables: [Variable.withString(pieceId)],
              )
              .getSingleOrNull())
          ?.read<String>('id');

  /// Crée un BL pour un client. Seul le Serveur numérote (pas de BL provisoire, § 7).
  Future<String> creerBl({
    required String clientId,
    required Map<String, int> quantites,
    String? recuPar,
    required bool surServeur,

    /// L3 — droit « Livrer sans prix » : pièces pas encore tarifées acceptées.
    bool sansPrixAutorise = true,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (!surServeur) throw const FluxException(ErreurFlux.livraisonServeurSeul);
    final lignes = {
      for (final e in quantites.entries)
        if (e.value > 0) e.key: e.value,
    };
    if (lignes.isEmpty) throw const FluxException(ErreurFlux.rienALivrer);
    final now = horloge.maintenant();
    final pieces = <Piece>[];
    for (final e in lignes.entries) {
      final p = await flux.piece(e.key);
      if (e.value > p.quantiteAcceptee - p.quantiteLivree) throw const FluxException(ErreurFlux.quantiteInvalide);
      // Les pièces relivrées après un retour client (sans facture) n'ont pas besoin de prix.
      if (p.prixFinal == null && e.value > p.quantiteSansFacture && !sansPrixAutorise) {
        throw const FluxException(ErreurFlux.livraisonSansPrix);
      }
      pieces.add(p);
    }
    final numero = await numerotation.prochainBl(demo: await numerotation.toutDemo(lignes.keys));
    final id =
        (await db
                .into(db.livraisons)
                .insertReturning(
                  LivraisonsCompanion.insert(
                    numeroBl: numero,
                    clientId: clientId,
                    date: now,
                    recuPar: Value(recuPar?.trim().isEmpty ?? true ? null : recuPar!.trim()),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    for (final p in pieces) {
      final q = lignes[p.id]!;
      // L2 — pièces revenues du client et refaites : relivrées à 0 DA (déjà facturées une fois).
      final gratuites = q < p.quantiteSansFacture ? q : p.quantiteSansFacture;
      Future<void> ligne(int n, double? prix) => db
          .into(db.livraisonLignes)
          .insert(
            LivraisonLignesCompanion.insert(
              livraisonId: id,
              pieceId: p.id,
              quantite: n,
              prixUnitaire: Value(prix),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
      if (q - gratuites > 0) await ligne(q - gratuites, p.prixFinal);
      if (gratuites > 0) await ligne(gratuites, 0);
      final livree = p.quantiteLivree + q;
      await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
        PiecesCompanion(
          quantiteLivree: Value(livree),
          quantiteSansFacture: Value(p.quantiteSansFacture - gratuites),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      await historique.journaliser(
        acteur: acteur,
        entite: 'piece',
        entiteId: p.id,
        pieceId: p.id,
        action: 'livraison',
        details: {'bl': numero, 'quantite': q},
      );
      if (livree >= p.quantiteAcceptee &&
          livree >= p.quantite - await flux.quantiteRebut(p.id) &&
          p.etapeActuelle == EtapeCode.livraison.name) {
        await flux.avancer(p.id, acteur: acteur, details: {'bl': numero});
      }
    }
    // Y2 — acompte / avoir du client utilisé tout de suite ; BL déjà soldé → Archive.
    await encaissements.imputerCredit(id, acteur: acteur);
    await encaissements.archiverSiSolde(id, acteur: acteur);
    return numero;
  });

  Future<Livraison> _bl(String id) => (db.select(db.livraisons)..where((x) => x.id.equals(id))).getSingle();

  // ------------------------------------------------------------ R1 remise
  /// Remise sur le BL, en DA ([montant]) ou en % du total des lignes ([pct]), avec sa raison.
  /// 0 = plus de remise. Impossible une fois le BL facturé.
  Future<void> appliquerRemise(String livraisonId, {double? montant, double? pct, required String motif, required Acteur acteur}) =>
      db.transaction(() async {
        final l = await _bl(livraisonId);
        if (l.statut != 'valide') throw const FluxException(ErreurFlux.blAnnule);
        if (await encaissements.factureDuBl(livraisonId) != null) throw const FluxException(ErreurFlux.blDejaFacture);
        final brut = await encaissements.montantBl(livraisonId) + (l.remise ?? 0);
        final r = pct != null ? brut * pct / 100 : (montant ?? 0);
        if (r < 0 || r.isNaN || r > brut + 0.005) throw const FluxException(ErreurFlux.remiseInvalide);
        if (r > 0 && motif.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
        final remise = double.parse(r.toStringAsFixed(2));
        // Pas moins que ce qui est déjà payé.
        if (brut - remise < await encaissements.payeBl(livraisonId) - 0.5) throw const FluxException(ErreurFlux.remiseInvalide);
        final now = horloge.maintenant();
        await (db.update(db.livraisons)..where((x) => x.id.equals(livraisonId))).write(
          LivraisonsCompanion(
            remise: Value(remise == 0 ? null : remise),
            remiseMotif: Value(remise == 0 ? null : motif.trim()),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
        await historique.journaliser(
          acteur: acteur,
          entite: 'livraison',
          entiteId: livraisonId,
          action: 'remise',
          motif: motif.trim().isEmpty ? null : motif.trim(),
          details: {'bl': l.numeroBl, 'remise': remise, 'pct': ?pct},
        );
        await encaissements.archiverSiSolde(livraisonId, acteur: acteur);
      });

  // ------------------------------------------------------------ L1 annuler le BL
  /// BL fait par erreur : annulé avec motif (le numéro reste, marqué annulé) ; les pièces
  /// redeviennent « à livrer ». Impossible s'il y a des paiements : les annuler d'abord.
  /// Sa facture éventuelle est annulée aussi (son numéro reste).
  Future<void> annulerBl(String livraisonId, {required String motif, required Acteur acteur}) => db.transaction(() async {
    if (motif.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
    final l = await _bl(livraisonId);
    if (l.statut != 'valide') throw const FluxException(ErreurFlux.blAnnule);
    final paye = await db
        .customSelect(
          "SELECT 1 FROM paiement WHERE livraison_id = ?1 AND supprime = 0 AND statut = 'valide' LIMIT 1",
          variables: [Variable.withString(livraisonId)],
        )
        .getSingleOrNull();
    if (paye != null) throw const FluxException(ErreurFlux.blDejaPaye);
    final now = horloge.maintenant();
    await (db.update(db.livraisons)..where((x) => x.id.equals(livraisonId))).write(
      LivraisonsCompanion(
        statut: const Value('annule'),
        motifAnnulation: Value(motif.trim()),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await (db.update(db.factures)..where((f) => f.livraisonId.equals(livraisonId) & f.statut.equals('valide'))).write(
      FacturesCompanion(statut: const Value('annule'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    final lignes = await (db.select(db.livraisonLignes)..where((x) => x.livraisonId.equals(livraisonId) & x.supprime.equals(false))).get();
    final parPiece = <String, ({int q, int gratuites})>{};
    for (final x in lignes) {
      final e = parPiece[x.pieceId] ?? (q: 0, gratuites: 0);
      parPiece[x.pieceId] = (q: e.q + x.quantite, gratuites: e.gratuites + (x.prixUnitaire == 0 ? x.quantite : 0));
    }
    for (final e in parPiece.entries) {
      final p = await flux.piece(e.key);
      await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
        PiecesCompanion(
          quantiteLivree: Value((p.quantiteLivree - e.value.q).clamp(0, p.quantiteLivree)),
          quantiteSansFacture: Value(p.quantiteSansFacture + e.value.gratuites),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      // Déjà partie au Paiement ou à l'Archive : retour en Livraison.
      if (const ['paiement', 'archive'].contains(p.etapeActuelle)) {
        await flux.revenirA(p.id, EtapeCode.livraison.name, acteur: acteur, motif: motif.trim(), details: {'bl_annule': l.numeroBl});
      }
    }
    await historique.journaliser(
      acteur: acteur,
      entite: 'livraison',
      entiteId: livraisonId,
      action: 'bl_annule',
      motif: motif.trim(),
      details: {'bl': l.numeroBl},
    );
  });

  // ------------------------------------------------------------ L2 / Z1 retour client
  /// Pièces renvoyées par le client (lié au BL d'origine), avec motif et décision :
  /// - [DecisionRetour.retouche] : retour en Fabrication pour retouche, puis contrôle et
  ///   relivraison SANS nouvelle facture ;
  /// - [DecisionRetour.refabrication] : refaites depuis la 1ère opération, relivrées sans facture ;
  /// - [DecisionRetour.avoir] : rien n'est refait ; [montantAvoir] DA déduits de ce que le
  ///   client doit (le surplus devient du crédit client).
  /// Une pièce archivée est rouverte (Z1).
  Future<String> enregistrerRetour({
    required String livraisonId,
    required String pieceId,
    required int quantite,
    required String motif,
    required DecisionRetour decision,
    double? montantAvoir,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (motif.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
    final l = await _bl(livraisonId);
    if (l.statut != 'valide') throw const FluxException(ErreurFlux.blAnnule);
    final livre =
        (await db
                .customSelect(
                  'SELECT IFNULL(SUM(quantite), 0) AS q FROM livraison_ligne WHERE livraison_id = ?1 AND piece_id = ?2 AND supprime = 0',
                  variables: [Variable.withString(livraisonId), Variable.withString(pieceId)],
                )
                .getSingle())
            .read<int>('q');
    final dejaRevenu =
        (await db
                .customSelect(
                  'SELECT IFNULL(SUM(quantite), 0) AS q FROM retour_client WHERE livraison_id = ?1 AND piece_id = ?2 AND supprime = 0',
                  variables: [Variable.withString(livraisonId), Variable.withString(pieceId)],
                )
                .getSingle())
            .read<int>('q');
    if (quantite <= 0 || quantite > livre - dejaRevenu) throw const FluxException(ErreurFlux.quantiteInvalide);
    if (decision == DecisionRetour.avoir && (montantAvoir == null || montantAvoir <= 0)) {
      throw const FluxException(ErreurFlux.quantiteInvalide);
    }
    final now = horloge.maintenant();
    final m = motif.trim();
    final id =
        (await db
                .into(db.retoursClient)
                .insertReturning(
                  RetoursClientCompanion.insert(
                    livraisonId: livraisonId,
                    pieceId: pieceId,
                    quantite: quantite,
                    motif: m,
                    decision: Value(decision.name),
                    date: Value(now),
                    montantAvoir: Value(decision == DecisionRetour.avoir ? montantAvoir : null),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    await historique.journaliser(
      acteur: acteur,
      entite: 'piece',
      entiteId: pieceId,
      pieceId: pieceId,
      action: 'retour_client',
      motif: m,
      details: {'bl': l.numeroBl, 'quantite': quantite, 'decision': decision.name, 'avoir': ?montantAvoir},
    );
    if (decision == DecisionRetour.avoir) {
      await encaissements.donnerAvoir(livraisonId, montant: montantAvoir!, motif: m, acteur: acteur);
      return id;
    }
    // Les pièces reviennent : plus acceptées ni livrées ; relivrées sans facture.
    final p = await flux.piece(pieceId);
    await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
      PiecesCompanion(
        quantiteAcceptee: Value((p.quantiteAcceptee - quantite).clamp(0, p.quantite)),
        quantiteLivree: Value((p.quantiteLivree - quantite).clamp(0, p.quantite)),
        quantiteSansFacture: Value(p.quantiteSansFacture + quantite),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    if (decision == DecisionRetour.refabrication) {
      await flux.ajouterARefaire(pieceId, quantite, acteur: acteur, motif: 'retour_client');
    } else {
      // Retouche : comme un rejet au contrôle final (la dernière opération est rouverte).
      await db
          .into(db.controles)
          .insert(
            ControlesCompanion.insert(
              pieceId: pieceId,
              controleurId: acteur.utilisateurId ?? '',
              resultat: 'non_conforme',
              motifTexte: Value('Retour client ${l.numeroBl} : $m'),
              quantiteControlee: quantite,
              quantiteRejetee: Value(quantite),
              mode: '100',
              date: now,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
      final ops = await flux.operations(pieceId);
      if (ops.isNotEmpty) {
        await (db.update(db.operations)..where((o) => o.id.equals(ops.last.id))).write(
          OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
      await flux.revenirEnFabrication(
        pieceId,
        acteur: acteur,
        motif: 'retour_client',
        details: {'retour_client': quantite, 'bl': l.numeroBl},
      );
    }
    return id;
  });

  /// Retours enregistrés sur un BL.
  Future<List<RetoursClientData>> retours(String livraisonId) =>
      (db.select(db.retoursClient)..where((r) => r.livraisonId.equals(livraisonId) & r.supprime.equals(false))).get();
}
