import 'dart:convert';
import 'dart:math' show min;

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../core/util/periode.dart';
import '../../core/util/ids.dart';
import '../../core/util/recherche_sql.dart';
import '../../domain/etapes.dart';
import '../db/database.dart';
import 'commandes_repository.dart';
import 'flux_repository.dart';
import 'historique_repository.dart';

/// Modes d'encaissement proposés (code enregistré → libellé traduit à l'écran).
const modesPaiement = ['especes', 'ccp', 'cheque', 'virement', 'baridimob'];

/// v14 — modes internes (pas d'argent reçu ce jour-là) : exclus des totaux encaissés.
/// - `credit` : avoir / acompte du client utilisé sur un BL (l'argent a été compté à sa réception) ;
/// - `avoir`  : avoir donné au client (retour client) ;
/// - `perte`  : créance irrécouvrable passée en perte.
const modesInternes = ['credit', 'avoir', 'perte'];

enum ErreurEncaissement {
  montantInvalide,
  depasseReste,
  blAnnule,
  factureServeurSeul,
  blSansPrix,
  prixManquant,
  pasUnCheque,
  motifObligatoire,
  rienARegler,
}

/// Ligne du relevé de compte d'un client (Y6). Débit = ce qu'il doit (BL / facture),
/// crédit = ce qu'il a payé (paiements, acomptes, avoirs). Montants en DA.
class LigneReleve {
  const LigneReleve({required this.date, required this.libelle, required this.reference, this.debit = 0, this.credit = 0});
  final DateTime date;
  final String libelle;
  final String reference;
  final double debit;
  final double credit;
}

class ReleveClient {
  const ReleveClient({required this.societe, required this.du, required this.au, required this.soldeInitial, required this.lignes});
  final String societe;
  final DateTime du;
  final DateTime au;
  final double soldeInitial;
  final List<LigneReleve> lignes;
  double get solde => lignes.fold(soldeInitial, (s, l) => s + l.debit - l.credit);
}

/// Client qui doit de l'argent (Y6 « Clients à relancer ») : reste dû par ancienneté
/// des BL (jours depuis la date du BL) : 0–30, 31–60, 61–90, plus de 90.
class ClientARelancer {
  const ClientARelancer({
    required this.clientId,
    required this.societe,
    required this.tranches,
    required this.plusAncien,
    required this.nbBl,
  });
  final String clientId;
  final String societe;
  final List<double> tranches;
  final DateTime plusAncien;
  final int nbBl;
  double get total => tranches.fold(0, (a, b) => a + b);
}

/// Chèque reçu pas encore encaissé (Y4).
/// Un chèque d'un encaissement global (Y3) est réparti sur plusieurs paiements : ils sont
/// regroupés ici et encaissés / rejetés ensemble.
class ChequeEnAttente {
  ChequeEnAttente({required this.paiement, required this.societe, this.numeroBl, double? montant}) : montant = montant ?? paiement.montant;
  final Paiement paiement;
  final String societe;
  final String? numeroBl;
  final double montant;
}

class EncaissementException implements Exception {
  const EncaissementException(this.erreur);
  final ErreurEncaissement erreur;
  @override
  String toString() => 'EncaissementException($erreur)';
}

/// BL avec ce qui est déjà encaissé (montants en DA).
class BlAEncaisser {
  const BlAEncaisser({
    required this.livraison,
    required this.societe,
    required this.montant,
    required this.paye,
    required this.paiements,
    this.facture,
  });
  final Livraison livraison;
  final String societe;
  final double montant;
  final double paye;
  final List<Paiement> paiements;
  final Facture? facture;

  /// Ce que le client doit encore (TTC si une facture avec TVA existe).
  double get aPayer => facture?.montantTtc ?? montant;
  double get reste => (aPayer - paye) < 0.5 ? 0 : aPayer - paye;
  bool get solde => reste == 0;
}

/// Encaissements (montant, mode, date, note ; plusieurs paiements par BL) et factures.
///
/// Règles :
/// - un paiement ne peut pas dépasser le reste du BL (tolérance 0,50 DA d'arrondi) ;
/// - BL soldé → chaque pièce de ce BL à l'étape Paiement, dont TOUS les BL sont soldés,
///   passe à l'Archive (historique gardé) ;
/// - facture : une par BL, numérotée par le Serveur (FAC-AAAA-NNNNN), TVA = paramètre
///   `facture_tva_pct` (vide = sans TVA) ; TTC = HT × (1 + TVA/100), arrondi au centime.
class EncaissementsRepository {
  EncaissementsRepository(this.db, this.historique, this.flux, {Horloge? horloge})
    : horloge = horloge ?? const HorlogeSysteme(),
      numerotation = NumerotationServeur(db, horloge: horloge);

  final AppDatabase db;
  final HistoriqueRepository historique;
  final FluxRepository flux;
  final Horloge horloge;
  final NumerotationServeur numerotation;

  static const cleTva = 'facture_tva_pct';
  static const cleMentions = 'facture_mentions';

  /// Montant HT du BL (DA) = Σ lignes − remise (R1).
  Future<double> montantBl(String livraisonId) async =>
      (await db
              .customSelect(
                'SELECT ROUND(CAST(IFNULL((SELECT SUM(quantite * IFNULL(prix_unitaire, 0)) FROM livraison_ligne WHERE livraison_id = ?1 AND supprime = 0), 0) '
                '- IFNULL((SELECT remise FROM livraison WHERE id = ?1), 0) AS REAL), 2) AS m',
                variables: [Variable.withString(livraisonId)],
              )
              .getSingle())
          .read<double>('m');

  /// Expression SQL du montant HT d'un BL `l` (lignes − remise).
  static const sqlMontant =
      'ROUND((SELECT IFNULL(SUM(ll.quantite * IFNULL(ll.prix_unitaire, 0)), 0) FROM livraison_ligne ll WHERE ll.livraison_id = l.id AND ll.supprime = 0) - IFNULL(l.remise, 0), 2)';

  Future<double> payeBl(String livraisonId) async =>
      (await db
              .customSelect(
                "SELECT CAST(IFNULL(SUM(montant), 0) AS REAL) AS m FROM paiement WHERE livraison_id = ?1 AND supprime = 0 AND statut = 'valide'",
                variables: [Variable.withString(livraisonId)],
              )
              .getSingle())
          .read<double>('m');

  Future<Facture?> factureDuBl(String livraisonId) =>
      (db.select(db.factures)
            ..where((f) => f.livraisonId.equals(livraisonId) & f.supprime.equals(false) & f.statut.equals('valide'))
            ..limit(1))
          .getSingleOrNull();

  Future<BlAEncaisser> detail(String livraisonId) async {
    final l = await (db.select(db.livraisons)..where((x) => x.id.equals(livraisonId))).getSingle();
    final c = await (db.select(db.clients)..where((x) => x.id.equals(l.clientId))).getSingle();
    return BlAEncaisser(
      livraison: l,
      societe: c.societe,
      montant: await montantBl(livraisonId),
      paye: await payeBl(livraisonId),
      paiements:
          await (db.select(db.paiements)
                ..where((p) => p.livraisonId.equals(livraisonId) & p.supprime.equals(false) & p.statut.equals('valide'))
                ..orderBy([(p) => OrderingTerm.asc(p.date)]))
              .get(),
      facture: await factureDuBl(livraisonId),
    );
  }

  Selectable<QueryRow> _requeteAEncaisser(int limite, String? clientId, [String filtre = '', Periode? periode]) {
    final f = conditionRecherche(filtre, const [
      'l.numero_bl',
      '(SELECT cl.societe FROM client cl WHERE cl.id = l.client_id)',
      "(SELECT group_concat(IFNULL(p.numero, '') || ' ' || p.designation, ' ') FROM livraison_ligne ll "
          'JOIN piece p ON p.id = ll.piece_id WHERE ll.livraison_id = l.id AND ll.supprime = 0)',
      "(SELECT group_concat(f.numero, ' ') FROM facture f WHERE f.livraison_id = l.id AND f.supprime = 0)",
    ], premiere: 5);
    return db.customSelect(
      '''
SELECT l.id FROM livraison l
WHERE l.supprime = 0 AND l.statut = 'valide' AND (?2 IS NULL OR l.client_id = ?2)
  AND (?3 IS NULL OR l.date >= ?3) AND (?4 IS NULL OR l.date < ?4) AND (${f.sql})
  AND IFNULL((SELECT f.montant_ttc FROM facture f WHERE f.livraison_id = l.id AND f.supprime = 0 AND f.statut = 'valide' LIMIT 1), $sqlMontant)
    - (SELECT IFNULL(SUM(pa.montant), 0) FROM paiement pa WHERE pa.livraison_id = l.id AND pa.supprime = 0 AND pa.statut = 'valide') >= 0.5
ORDER BY l.date, l.numero_bl LIMIT ?1''',
      variables: [
        Variable.withInt(limite),
        Variable<String>(clientId),
        Variable<String>(periode?.sqlDebut),
        Variable<String>(periode?.sqlFin),
        ...f.variables,
      ],
      readsFrom: {db.livraisons, db.livraisonLignes, db.paiements, db.factures, db.clients},
    );
  }

  /// BL valides pas encore soldés (les plus anciens d'abord). [clientId] : un seul client.
  /// [filtre] : n° de BL ou de facture, client, pièces livrées.
  Stream<List<BlAEncaisser>> surveillerAEncaisser({int limite = 300, String? clientId, String filtre = '', Periode? periode}) =>
      _requeteAEncaisser(
        limite,
        clientId,
        filtre,
        periode,
      ).watch().asyncMap((rows) async => [for (final r in rows) await detail(r.read<String>('id'))]);

  Future<List<BlAEncaisser>> aEncaisser({int limite = 100000, String? clientId}) async => [
    for (final r in await _requeteAEncaisser(limite, clientId).get()) await detail(r.read<String>('id')),
  ];

  /// Pièces à l'étape Paiement dont tous les BL sont déjà soldés (données d'avant cette version) :
  /// elles peuvent être archivées directement.
  Future<List<String>> piecesSoldeesEnAttente() async {
    final rows = await db.customSelect("SELECT id FROM piece WHERE supprime = 0 AND etape_actuelle = 'paiement'").get();
    final res = <String>[];
    for (final r in rows) {
      if (await _toutPaye(r.read<String>('id'))) res.add(r.read<String>('id'));
    }
    return res;
  }

  Future<bool> _toutPaye(String pieceId) async {
    final bls = await db
        .customSelect(
          "SELECT DISTINCT l.id FROM livraison_ligne ll JOIN livraison l ON l.id = ll.livraison_id "
          "WHERE ll.piece_id = ?1 AND ll.supprime = 0 AND l.supprime = 0 AND l.statut = 'valide'",
          variables: [Variable.withString(pieceId)],
        )
        .get();
    if (bls.isEmpty) return false;
    for (final b in bls) {
      if (!(await detail(b.read<String>('id'))).solde) return false;
    }
    return true;
  }

  /// Enregistre un paiement (DA) sur un BL ; archive les pièces soldées.
  Future<String> enregistrer({
    required String livraisonId,
    required double montant,
    required String mode,
    DateTime? date,
    String? note,
    DateTime? echeance,
    String? groupeId,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (montant <= 0 || montant.isNaN) throw const EncaissementException(ErreurEncaissement.montantInvalide);
    final d = await detail(livraisonId);
    if (d.livraison.statut != 'valide') throw const EncaissementException(ErreurEncaissement.blAnnule);
    if (montant > d.reste + 0.5) throw const EncaissementException(ErreurEncaissement.depasseReste);
    final now = horloge.maintenant();
    final id =
        (await db
                .into(db.paiements)
                .insertReturning(
                  PaiementsCompanion.insert(
                    clientId: d.livraison.clientId,
                    livraisonId: Value(livraisonId),
                    factureId: Value(d.facture?.id),
                    montant: double.parse(montant.toStringAsFixed(2)),
                    date: date ?? now,
                    mode: mode,
                    note: Value(note == null || note.trim().isEmpty ? null : note.trim()),
                    echeance: Value(mode == 'cheque' ? echeance : null),
                    chequeStatut: Value(mode == 'cheque' ? 'recu' : null),
                    groupeId: Value(groupeId),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    await historique.journaliser(
      acteur: acteur,
      entite: 'livraison',
      entiteId: livraisonId,
      action: mode == 'perte' ? 'creance_perte' : (mode == 'credit' ? 'credit_impute' : 'paiement'),
      details: {'montant': montant, 'mode': mode, 'bl': d.livraison.numeroBl},
    );
    if (d.reste - montant < 0.5) await _archiverSoldees(livraisonId, acteur);
    return id;
  });

  /// Paiement saisi par erreur : annulé (jamais supprimé), avec motif.
  Future<void> annuler(String paiementId, {required String motif, required Acteur acteur}) => db.transaction(() async {
    final p = await (db.select(db.paiements)..where((x) => x.id.equals(paiementId))).getSingle();
    final now = horloge.maintenant();
    await (db.update(db.paiements)..where((x) => x.id.equals(paiementId))).write(
      PaiementsCompanion(
        statut: const Value('annule'),
        note: Value([if (p.note != null) p.note!, 'Annulé : $motif'].join(' — ')),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'livraison',
      entiteId: p.livraisonId,
      action: 'paiement_annule',
      motif: motif,
      details: {'montant': p.montant},
    );
    if (p.livraisonId != null) await _rouvrir(p.livraisonId!, acteur: acteur, motif: motif);
    await _corrigerCredit(p.clientId, acteur: acteur);
  });

  /// Pièces d'un BL déjà archivées (BL soldé) : elles reviennent au Paiement.
  Future<void> _rouvrir(String livraisonId, {required Acteur acteur, String? motif}) async {
    final rows = await db
        .customSelect(
          "SELECT DISTINCT p.id FROM livraison_ligne ll JOIN piece p ON p.id = ll.piece_id "
          "WHERE ll.livraison_id = ?1 AND ll.supprime = 0 AND p.etape_actuelle = 'archive'",
          variables: [Variable.withString(livraisonId)],
        )
        .get();
    for (final r in rows) {
      await flux.revenirA(
        r.read<String>('id'),
        EtapeCode.paiement.name,
        acteur: acteur,
        motif: motif,
        details: {'reouverture': 'paiement'},
      );
    }
  }

  // ------------------------------------------------------------ Crédit client (Y2, Y3, L2)
  static const _sqlCredit = '''
SELECT CAST(IFNULL(SUM(CASE WHEN livraison_id IS NULL THEN montant ELSE 0 END), 0)
  - IFNULL(SUM(CASE WHEN livraison_id IS NOT NULL AND mode = 'credit' THEN montant ELSE 0 END), 0) AS REAL) AS c
FROM paiement WHERE client_id = ?1 AND supprime = 0 AND statut = 'valide' ''';

  Future<double> _creditBrut(String clientId) async =>
      (await db.customSelect(_sqlCredit, variables: [Variable.withString(clientId)]).getSingle()).read<double>('c');

  /// Crédit du client (DA) : acomptes, reliquats et avoirs reçus hors BL, moins ce qui en
  /// a déjà été utilisé sur des BL. Utilisé automatiquement sur ses prochains BL.
  Future<double> creditClient(String clientId) async {
    final c = await _creditBrut(clientId);
    return c < 0.5 ? 0 : double.parse(c.toStringAsFixed(2));
  }

  Stream<double> surveillerCredit(String clientId) => db
      .customSelect(_sqlCredit, variables: [Variable.withString(clientId)], readsFrom: {db.paiements})
      .watchSingle()
      .map((r) => r.read<double>('c') < 0.5 ? 0.0 : double.parse(r.read<double>('c').toStringAsFixed(2)));

  /// Crédit devenu négatif (chèque d'acompte rejeté, acompte annulé) : les utilisations les
  /// plus récentes sont annulées jusqu'à revenir à zéro ; leurs BL redeviennent à payer.
  Future<void> _corrigerCredit(String clientId, {required Acteur acteur}) async {
    var c = await _creditBrut(clientId);
    while (c < -0.5) {
      final u =
          await (db.select(db.paiements)
                ..where((p) => p.clientId.equals(clientId) & p.mode.equals('credit') & p.statut.equals('valide') & p.supprime.equals(false))
                ..orderBy([(p) => OrderingTerm.desc(p.date), (p) => OrderingTerm.desc(p.createdAt)])
                ..limit(1))
              .getSingleOrNull();
      if (u == null) return;
      final now = horloge.maintenant();
      final garde = min(u.montant, u.montant + c); // part encore couverte par le crédit
      await (db.update(db.paiements)..where((x) => x.id.equals(u.id))).write(
        PaiementsCompanion(
          statut: const Value('annule'),
          note: const Value('Crédit insuffisant'),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      if (garde >= 0.5) {
        await db
            .into(db.paiements)
            .insert(
              PaiementsCompanion.insert(
                clientId: clientId,
                livraisonId: Value(u.livraisonId),
                factureId: Value(u.factureId),
                montant: double.parse(garde.toStringAsFixed(2)),
                date: u.date,
                mode: 'credit',
                note: const Value('Crédit client'),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ),
            );
      }
      if (u.livraisonId != null) await _rouvrir(u.livraisonId!, acteur: acteur, motif: 'credit_insuffisant');
      c = await _creditBrut(clientId);
    }
  }

  /// Y2 — acompte reçu (sur une commande ou non) : il devient du crédit client, déduit
  /// automatiquement des prochains BL du client.
  Future<String> enregistrerAcompte({
    required String clientId,
    String? commandeId,
    required double montant,
    required String mode,
    DateTime? date,
    DateTime? echeance,
    String? note,
    String? groupeId,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (montant <= 0 || montant.isNaN) throw const EncaissementException(ErreurEncaissement.montantInvalide);
    final now = horloge.maintenant();
    final id =
        (await db
                .into(db.paiements)
                .insertReturning(
                  PaiementsCompanion.insert(
                    clientId: clientId,
                    commandeId: Value(commandeId),
                    montant: double.parse(montant.toStringAsFixed(2)),
                    date: date ?? now,
                    mode: mode,
                    note: Value(note == null || note.trim().isEmpty ? null : note.trim()),
                    echeance: Value(mode == 'cheque' ? echeance : null),
                    chequeStatut: Value(mode == 'cheque' ? 'recu' : null),
                    groupeId: Value(groupeId),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    await historique.journaliser(
      acteur: acteur,
      entite: 'client',
      entiteId: clientId,
      action: mode == 'avoir' ? 'avoir' : 'acompte',
      details: {'montant': montant, 'mode': mode, 'commande': ?commandeId},
    );
    return id;
  });

  /// Acomptes reçus pour une commande (DA).
  Stream<double> surveillerAcomptesCommande(String commandeId) => db
      .customSelect(
        "SELECT CAST(IFNULL(SUM(montant), 0) AS REAL) AS m FROM paiement WHERE commande_id = ?1 AND supprime = 0 AND statut = 'valide'",
        variables: [Variable.withString(commandeId)],
        readsFrom: {db.paiements},
      )
      .watchSingle()
      .map((r) => r.read<double>('m'));

  /// Utilise le crédit du client sur un BL (jusqu'au reste dû). Renvoie le montant utilisé.
  Future<double> imputerCredit(String livraisonId, {required Acteur acteur}) => db.transaction(() async {
    final d = await detail(livraisonId);
    if (d.livraison.statut != 'valide' || d.reste <= 0) return 0.0;
    final c = await creditClient(d.livraison.clientId);
    if (c <= 0) return 0.0;
    final m = double.parse(min(c, d.reste).toStringAsFixed(2));
    await enregistrer(livraisonId: livraisonId, montant: m, mode: 'credit', note: 'Crédit client', acteur: acteur);
    return m;
  });

  /// BL soldé dès sa création (crédit, lignes à 0 DA) : ses pièces vont à l'Archive.
  Future<void> archiverSiSolde(String livraisonId, {required Acteur acteur}) async {
    if ((await detail(livraisonId)).solde) await _archiverSoldees(livraisonId, acteur);
  }

  /// Y3 — un seul versement pour plusieurs BL : réparti sur les plus anciens d'abord ;
  /// ce qui dépasse devient du crédit client.
  Future<({int nbBl, double surCredit})> enregistrerGlobal({
    required String clientId,
    required double montant,
    required String mode,
    DateTime? date,
    DateTime? echeance,
    String? note,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (montant <= 0 || montant.isNaN) throw const EncaissementException(ErreurEncaissement.montantInvalide);
    final groupe = nouvelId();
    var reste = montant;
    var n = 0;
    for (final b in await aEncaisser(clientId: clientId)) {
      if (reste < 0.5) break;
      final m = double.parse(min(reste, b.reste).toStringAsFixed(2));
      await enregistrer(
        livraisonId: b.livraison.id,
        montant: m,
        mode: mode,
        date: date,
        echeance: echeance,
        note: note,
        groupeId: groupe,
        acteur: acteur,
      );
      reste -= m;
      n++;
    }
    final surplus = reste >= 0.5 ? double.parse(reste.toStringAsFixed(2)) : 0.0;
    if (surplus > 0) {
      await enregistrerAcompte(
        clientId: clientId,
        montant: surplus,
        mode: mode,
        date: date,
        echeance: echeance,
        note: note,
        groupeId: groupe,
        acteur: acteur,
      );
    }
    return (nbBl: n, surCredit: surplus);
  });

  /// L2 — avoir accordé au client : déduit du reste dû du BL, le surplus devient du crédit.
  Future<void> donnerAvoir(String livraisonId, {required double montant, required String motif, required Acteur acteur}) =>
      db.transaction(() async {
        if (montant <= 0 || montant.isNaN) throw const EncaissementException(ErreurEncaissement.montantInvalide);
        if (motif.trim().isEmpty) throw const EncaissementException(ErreurEncaissement.motifObligatoire);
        final d = await detail(livraisonId);
        // Jamais plus que le BL entier : le surplus deviendrait du crédit pour le client.
        if (montant > d.aPayer + 0.5) throw const EncaissementException(ErreurEncaissement.montantInvalide);
        final surBl = min(montant, d.reste);
        if (surBl >= 0.5) {
          await enregistrer(livraisonId: livraisonId, montant: surBl, mode: 'avoir', note: motif, acteur: acteur);
        }
        if (montant - surBl >= 0.5) {
          await enregistrerAcompte(
            clientId: d.livraison.clientId,
            montant: montant - surBl,
            mode: 'avoir',
            note: '${d.livraison.numeroBl} — $motif',
            acteur: acteur,
          );
        }
      });

  // ------------------------------------------------------------ Chèques (Y4)
  Stream<List<ChequeEnAttente>> surveillerCheques() => db
      .customSelect(
        '''
SELECT pa.*, cl.societe AS societe, l.numero_bl AS bl FROM paiement pa JOIN client cl ON cl.id = pa.client_id
LEFT JOIN livraison l ON l.id = pa.livraison_id
WHERE pa.supprime = 0 AND pa.statut = 'valide' AND pa.mode = 'cheque' AND pa.cheque_statut = 'recu'
ORDER BY IFNULL(pa.echeance, pa.date)''',
        readsFrom: {db.paiements, db.clients, db.livraisons},
      )
      .watch()
      .map((rows) {
        final groupes = <String, List<QueryRow>>{};
        for (final r in rows) {
          groupes.putIfAbsent(r.readNullable<String>('groupe_id') ?? r.read<String>('id'), () => []).add(r);
        }
        return [
          for (final g in groupes.values)
            ChequeEnAttente(
              paiement: db.paiements.map(g.first.data),
              societe: g.first.read<String>('societe'),
              numeroBl: g.map((r) => r.readNullable<String>('bl')).whereType<String>().join(', ').nullSiVide,
              montant: g.fold<double>(0, (s, r) => s + r.read<double>('montant')),
            ),
        ];
      });

  /// Le chèque [p] et les autres morceaux du même versement global.
  Future<List<Paiement>> _morceauxCheque(Paiement p) async => p.groupeId == null
      ? [p]
      : (db.select(db.paiements)..where(
              (x) => x.groupeId.equals(p.groupeId!) & x.mode.equals('cheque') & x.statut.equals('valide') & x.chequeStatut.equals('recu'),
            ))
            .get();

  Future<Paiement> _cheque(String id) async {
    final p = await (db.select(db.paiements)..where((x) => x.id.equals(id))).getSingle();
    if (p.mode != 'cheque' || p.statut != 'valide' || p.chequeStatut != 'recu') {
      throw const EncaissementException(ErreurEncaissement.pasUnCheque);
    }
    return p;
  }

  /// Le chèque est passé à la banque : il est encaissé.
  Future<void> encaisserCheque(String paiementId, {required Acteur acteur}) => db.transaction(() async {
    final p = await _cheque(paiementId);
    final ids = [for (final m in await _morceauxCheque(p)) m.id];
    await (db.update(db.paiements)..where((x) => x.id.isIn(ids))).write(
      PaiementsCompanion(
        chequeStatut: const Value('encaisse'),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'livraison',
      entiteId: p.livraisonId,
      action: 'cheque_encaisse',
      details: {'montant': p.montant},
    );
  });

  /// Chèque rejeté (sans provision…) : le paiement ne compte plus, la dette revient ;
  /// les pièces archivées repassent au Paiement.
  Future<void> rejeterCheque(String paiementId, {required String motif, required Acteur acteur}) => db.transaction(() async {
    if (motif.trim().isEmpty) throw const EncaissementException(ErreurEncaissement.motifObligatoire);
    final premier = await _cheque(paiementId);
    for (final p in await _morceauxCheque(premier)) {
      await (db.update(db.paiements)..where((x) => x.id.equals(p.id))).write(
        PaiementsCompanion(
          statut: const Value('rejete'),
          chequeStatut: const Value('rejete'),
          note: Value([if (p.note != null) p.note!, 'Chèque rejeté : ${motif.trim()}'].join(' — ')),
          updatedAt: Value(horloge.maintenant()),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      await historique.journaliser(
        acteur: acteur,
        entite: 'livraison',
        entiteId: p.livraisonId,
        action: 'cheque_rejete',
        motif: motif.trim(),
        details: {'montant': p.montant},
      );
      if (p.livraisonId != null) await _rouvrir(p.livraisonId!, acteur: acteur, motif: 'cheque_rejete');
    }
    await _corrigerCredit(premier.clientId, acteur: acteur);
  });

  // ------------------------------------------------------------ Créance irrécouvrable (Y5)
  /// Le client ne paiera jamais le reste : passé en perte (motif obligatoire), le BL est
  /// clos et ses pièces archivées. Exclu des totaux encaissés.
  Future<void> passerEnPerte(String livraisonId, {required String motif, required Acteur acteur}) => db.transaction(() async {
    if (motif.trim().isEmpty) throw const EncaissementException(ErreurEncaissement.motifObligatoire);
    final d = await detail(livraisonId);
    if (d.reste <= 0) throw const EncaissementException(ErreurEncaissement.rienARegler);
    await enregistrer(livraisonId: livraisonId, montant: d.reste, mode: 'perte', note: motif.trim(), acteur: acteur);
  });

  // ------------------------------------------------------------ Relevé et relances (Y6)
  Future<ReleveClient> releve(String clientId, {required DateTime du, required DateTime au}) async {
    final c = await (db.select(db.clients)..where((x) => x.id.equals(clientId))).getSingle();
    final debut = DateTime(du.year, du.month, du.day);
    final fin = DateTime(au.year, au.month, au.day).add(const Duration(days: 1));
    final tout = <LigneReleve>[];
    final bls =
        await (db.select(db.livraisons)
              ..where((l) => l.clientId.equals(clientId) & l.statut.equals('valide') & l.supprime.equals(false))
              ..orderBy([(l) => OrderingTerm.asc(l.date)]))
            .get();
    for (final l in bls) {
      final f = await factureDuBl(l.id);
      tout.add(
        LigneReleve(
          date: l.date.toLocal(),
          libelle: f == null ? 'BL' : 'Facture',
          reference: f == null ? l.numeroBl : '${f.numero} (${l.numeroBl})',
          debit: f?.montantTtc ?? await montantBl(l.id),
        ),
      );
    }
    final pays = await db
        .customSelect(
          '''
SELECT pa.*, l.numero_bl AS bl FROM paiement pa LEFT JOIN livraison l ON l.id = pa.livraison_id
WHERE pa.client_id = ?1 AND pa.supprime = 0 AND pa.statut = 'valide' AND pa.mode <> 'credit' ORDER BY pa.date''',
          variables: [Variable.withString(clientId)],
        )
        .get();
    for (final r in pays) {
      final p = db.paiements.map(r.data);
      tout.add(
        LigneReleve(
          date: p.date.toLocal(),
          libelle: p.mode,
          reference: r.readNullable<String>('bl') ?? (p.mode == 'avoir' ? 'avoir' : 'acompte'),
          credit: p.montant,
        ),
      );
    }
    tout.sort((a, b) => a.date.compareTo(b.date));
    var initial = 0.0;
    final lignes = <LigneReleve>[];
    for (final x in tout) {
      if (x.date.isBefore(debut)) {
        initial += x.debit - x.credit;
      } else if (x.date.isBefore(fin)) {
        lignes.add(x);
      }
    }
    return ReleveClient(societe: c.societe, du: debut, au: DateTime(au.year, au.month, au.day), soldeInitial: initial, lignes: lignes);
  }

  /// Calcul pur (testé) : regroupe les BL non soldés par client et par ancienneté.
  static List<ClientARelancer> regrouperRelances(List<BlAEncaisser> bls, DateTime maintenant) {
    final parClient = <String, List<BlAEncaisser>>{};
    for (final b in bls) {
      parClient.putIfAbsent(b.livraison.clientId, () => []).add(b);
    }
    final res = <ClientARelancer>[];
    for (final e in parClient.entries) {
      final t = [0.0, 0.0, 0.0, 0.0];
      var ancien = e.value.first.livraison.date;
      for (final b in e.value) {
        final j = maintenant.difference(b.livraison.date).inDays;
        t[j <= 30
                ? 0
                : j <= 60
                ? 1
                : j <= 90
                ? 2
                : 3] +=
            b.reste;
        if (b.livraison.date.isBefore(ancien)) ancien = b.livraison.date;
      }
      res.add(ClientARelancer(clientId: e.key, societe: e.value.first.societe, tranches: t, plusAncien: ancien, nbBl: e.value.length));
    }
    res.sort((a, b) => a.plusAncien.compareTo(b.plusAncien));
    return res;
  }

  Future<List<ClientARelancer>> clientsARelancer() async => regrouperRelances(await aEncaisser(), horloge.maintenant());

  Future<void> _archiverSoldees(String livraisonId, Acteur acteur) async {
    final pieces = await db
        .customSelect(
          "SELECT DISTINCT p.id FROM livraison_ligne ll JOIN piece p ON p.id = ll.piece_id "
          "WHERE ll.livraison_id = ?1 AND ll.supprime = 0 AND p.etape_actuelle = 'paiement'",
          variables: [Variable.withString(livraisonId)],
        )
        .get();
    for (final r in pieces) {
      final id = r.read<String>('id');
      if (await _toutPaye(id)) await flux.avancer(id, acteur: acteur, details: {'solde': true});
    }
  }

  /// Archive une pièce dont tout est déjà payé (cas des anciennes données).
  Future<void> archiver(String pieceId, {required Acteur acteur}) async {
    final p = await flux.piece(pieceId);
    if (p.etapeActuelle != EtapeCode.paiement.name) return;
    await flux.avancer(pieceId, acteur: acteur, details: {'solde': true});
  }

  // ------------------------------------------------------------------ Facture
  /// Droit de timbre sur paiement en espèces : taux %, minimum et maximum en DA, réglés
  /// par l'atelier selon la loi de finances en vigueur (aucune valeur par défaut).
  static const cleTimbrePct = 'timbre_pct';
  static const cleTimbreMin = 'timbre_min';
  static const cleTimbreMax = 'timbre_max';

  Future<double?> _nombre(String cle) async {
    final r = await (db.select(db.parametres)..where((p) => p.cle.equals(cle))).getSingleOrNull();
    if (r == null) return null;
    final v = jsonDecode(r.valeur);
    final x = v is num ? v.toDouble() : double.tryParse('$v'.replaceAll(',', '.').replaceAll(' ', ''));
    return x == null || x <= 0 ? null : x;
  }

  /// Timbre = montant TTC × taux / 100, borné par le minimum et le maximum s'ils sont réglés,
  /// arrondi au dinar. Null si aucun taux n'est réglé.
  static double? calculerTimbre(double ttc, {required double? pct, double? min, double? max}) {
    if (pct == null || ttc <= 0) return null;
    var t = ttc * pct / 100;
    if (min != null && t < min) t = min;
    if (max != null && t > max) t = max;
    return t.roundToDouble();
  }

  /// Timbre de la facture si le BL a été (au moins en partie) payé en espèces.
  Future<double?> timbreFacture(Facture f) async {
    final pct = await _nombre(cleTimbrePct);
    if (pct == null || f.livraisonId == null) return null;
    final especes = await db
        .customSelect(
          "SELECT 1 FROM paiement WHERE livraison_id = ?1 AND supprime = 0 AND statut = 'valide' AND mode = 'especes' LIMIT 1",
          variables: [Variable.withString(f.livraisonId!)],
        )
        .getSingleOrNull();
    if (especes == null) return null;
    return calculerTimbre(f.montantTtc, pct: pct, min: await _nombre(cleTimbreMin), max: await _nombre(cleTimbreMax));
  }

  Future<double?> tauxTva() async {
    final r = await (db.select(db.parametres)..where((p) => p.cle.equals(cleTva))).getSingleOrNull();
    if (r == null) return null;
    final v = jsonDecode(r.valeur);
    final x = v is num ? v.toDouble() : double.tryParse('$v'.replaceAll(',', '.'));
    return x == null || x <= 0 ? null : x;
  }

  /// Facture du BL (créée une seule fois ; la même est rendue ensuite).
  Future<Facture> facturer(String livraisonId, {required bool surServeur, required Acteur acteur}) => db.transaction(() async {
    final existante = await factureDuBl(livraisonId);
    if (existante != null) return existante;
    if (!surServeur) throw const EncaissementException(ErreurEncaissement.factureServeurSeul);
    final l = await (db.select(db.livraisons)..where((x) => x.id.equals(livraisonId))).getSingle();
    if (l.statut != 'valide') throw const EncaissementException(ErreurEncaissement.blAnnule);
    final sansPrix = await db
        .customSelect(
          'SELECT 1 FROM livraison_ligne WHERE livraison_id = ?1 AND supprime = 0 AND prix_unitaire IS NULL LIMIT 1',
          variables: [Variable.withString(livraisonId)],
        )
        .getSingleOrNull();
    if (sansPrix != null) throw const EncaissementException(ErreurEncaissement.prixManquant);
    final ht = await montantBl(livraisonId);
    if (ht <= 0) throw const EncaissementException(ErreurEncaissement.blSansPrix);
    final tva = await tauxTva();
    final ttc = double.parse((ht * (1 + (tva ?? 0) / 100)).toStringAsFixed(2));
    final now = horloge.maintenant();
    final pieces = await (db.select(db.livraisonLignes)..where((x) => x.livraisonId.equals(livraisonId) & x.supprime.equals(false))).get();
    final demo = await numerotation.toutDemo([for (final x in pieces) x.pieceId]);
    final f = await db
        .into(db.factures)
        .insertReturning(
          FacturesCompanion.insert(
            numero: await numerotation.prochaineFacture(demo: demo),
            clientId: l.clientId,
            livraisonId: Value(livraisonId),
            date: now,
            montantHt: ht,
            tauxTvaPct: Value(tva),
            montantTtc: ttc,
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await historique.journaliser(
      acteur: acteur,
      entite: 'facture',
      entiteId: f.id,
      action: 'creation',
      details: {'numero': f.numero, 'bl': l.numeroBl, 'ttc': ttc},
    );
    return f;
  });
}

extension on String {
  String? get nullSiVide => isEmpty ? null : this;
}
