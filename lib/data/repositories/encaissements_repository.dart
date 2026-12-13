import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../domain/etapes.dart';
import '../db/database.dart';
import 'commandes_repository.dart';
import 'flux_repository.dart';
import 'historique_repository.dart';

/// Modes d'encaissement proposés (code enregistré → libellé traduit à l'écran).
const modesPaiement = ['especes', 'ccp', 'cheque', 'virement', 'baridimob'];

enum ErreurEncaissement { montantInvalide, depasseReste, blAnnule, factureServeurSeul, blSansPrix }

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

  Future<double> montantBl(String livraisonId) async => (await db.customSelect(
        'SELECT CAST(IFNULL(SUM(quantite * IFNULL(prix_unitaire, 0)), 0) AS REAL) AS m FROM livraison_ligne WHERE livraison_id = ?1 AND supprime = 0',
        variables: [Variable.withString(livraisonId)],
      ).getSingle())
          .read<double>('m');

  Future<double> payeBl(String livraisonId) async => (await db.customSelect(
        "SELECT CAST(IFNULL(SUM(montant), 0) AS REAL) AS m FROM paiement WHERE livraison_id = ?1 AND supprime = 0 AND statut = 'valide'",
        variables: [Variable.withString(livraisonId)],
      ).getSingle())
          .read<double>('m');

  Future<Facture?> factureDuBl(String livraisonId) => (db.select(db.factures)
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
      paiements: await (db.select(db.paiements)
            ..where((p) => p.livraisonId.equals(livraisonId) & p.supprime.equals(false) & p.statut.equals('valide'))
            ..orderBy([(p) => OrderingTerm.asc(p.date)]))
          .get(),
      facture: await factureDuBl(livraisonId),
    );
  }

  /// BL valides pas encore soldés (les plus anciens d'abord).
  Stream<List<BlAEncaisser>> surveillerAEncaisser({int limite = 300}) => db.customSelect(
        '''
SELECT l.id,
  (SELECT IFNULL(SUM(ll.quantite * IFNULL(ll.prix_unitaire, 0)), 0) FROM livraison_ligne ll WHERE ll.livraison_id = l.id AND ll.supprime = 0) AS m,
  (SELECT IFNULL(SUM(pa.montant), 0) FROM paiement pa WHERE pa.livraison_id = l.id AND pa.supprime = 0 AND pa.statut = 'valide') AS p,
  (SELECT f.montant_ttc FROM facture f WHERE f.livraison_id = l.id AND f.supprime = 0 AND f.statut = 'valide' LIMIT 1) AS ttc
FROM livraison l
WHERE l.supprime = 0 AND l.statut = 'valide'
  AND IFNULL((SELECT f.montant_ttc FROM facture f WHERE f.livraison_id = l.id AND f.supprime = 0 AND f.statut = 'valide' LIMIT 1),
      (SELECT IFNULL(SUM(ll.quantite * IFNULL(ll.prix_unitaire, 0)), 0) FROM livraison_ligne ll WHERE ll.livraison_id = l.id AND ll.supprime = 0))
    - (SELECT IFNULL(SUM(pa.montant), 0) FROM paiement pa WHERE pa.livraison_id = l.id AND pa.supprime = 0 AND pa.statut = 'valide') >= 0.5
ORDER BY l.date LIMIT ?1''',
        variables: [Variable.withInt(limite)],
        readsFrom: {db.livraisons, db.livraisonLignes, db.paiements, db.factures, db.clients},
      ).watch().asyncMap((rows) async => [for (final r in rows) await detail(r.read<String>('id'))]);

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
    final bls = await db.customSelect(
      "SELECT DISTINCT l.id FROM livraison_ligne ll JOIN livraison l ON l.id = ll.livraison_id "
      "WHERE ll.piece_id = ?1 AND ll.supprime = 0 AND l.supprime = 0 AND l.statut = 'valide'",
      variables: [Variable.withString(pieceId)],
    ).get();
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
    required Acteur acteur,
  }) =>
      db.transaction(() async {
        if (montant <= 0 || montant.isNaN) throw const EncaissementException(ErreurEncaissement.montantInvalide);
        final d = await detail(livraisonId);
        if (d.livraison.statut != 'valide') throw const EncaissementException(ErreurEncaissement.blAnnule);
        if (montant > d.reste + 0.5) throw const EncaissementException(ErreurEncaissement.depasseReste);
        final now = horloge.maintenant();
        final id = (await db.into(db.paiements).insertReturning(PaiementsCompanion.insert(
          clientId: d.livraison.clientId,
          livraisonId: Value(livraisonId),
          factureId: Value(d.facture?.id),
          montant: double.parse(montant.toStringAsFixed(2)),
          date: date ?? now,
          mode: mode,
          note: Value(note == null || note.trim().isEmpty ? null : note.trim()),
          createdAt: Value(now),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        )))
            .id;
        await historique.journaliser(
          acteur: acteur,
          entite: 'livraison',
          entiteId: livraisonId,
          action: 'paiement',
          details: {'montant': montant, 'mode': mode, 'bl': d.livraison.numeroBl},
        );
        if (d.reste - montant < 0.5) await _archiverSoldees(livraisonId, acteur);
        return id;
      });

  /// Paiement saisi par erreur : annulé (jamais supprimé), avec motif.
  Future<void> annuler(String paiementId, {required String motif, required Acteur acteur}) => db.transaction(() async {
        final p = await (db.select(db.paiements)..where((x) => x.id.equals(paiementId))).getSingle();
        final now = horloge.maintenant();
        await (db.update(db.paiements)..where((x) => x.id.equals(paiementId))).write(PaiementsCompanion(
          statut: const Value('annule'),
          note: Value([if (p.note != null) p.note!, 'Annulé : $motif'].join(' — ')),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ));
        await historique.journaliser(
            acteur: acteur, entite: 'livraison', entiteId: p.livraisonId, action: 'paiement_annule', motif: motif, details: {'montant': p.montant});
      });

  Future<void> _archiverSoldees(String livraisonId, Acteur acteur) async {
    final pieces = await db.customSelect(
      "SELECT DISTINCT p.id FROM livraison_ligne ll JOIN piece p ON p.id = ll.piece_id "
      "WHERE ll.livraison_id = ?1 AND ll.supprime = 0 AND p.etape_actuelle = 'paiement'",
      variables: [Variable.withString(livraisonId)],
    ).get();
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
    final especes = await db.customSelect(
      "SELECT 1 FROM paiement WHERE livraison_id = ?1 AND supprime = 0 AND statut <> 'annule' AND mode = 'especes' LIMIT 1",
      variables: [Variable.withString(f.livraisonId!)],
    ).getSingleOrNull();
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
        final ht = await montantBl(livraisonId);
        if (ht <= 0) throw const EncaissementException(ErreurEncaissement.blSansPrix);
        final tva = await tauxTva();
        final ttc = double.parse((ht * (1 + (tva ?? 0) / 100)).toStringAsFixed(2));
        final now = horloge.maintenant();
        final f = await db.into(db.factures).insertReturning(FacturesCompanion.insert(
              numero: await numerotation.prochaineFacture(),
              clientId: l.clientId,
              livraisonId: Value(livraisonId),
              date: now,
              montantHt: ht,
              tauxTvaPct: Value(tva),
              montantTtc: ttc,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ));
        await historique.journaliser(
            acteur: acteur, entite: 'facture', entiteId: f.id, action: 'creation', details: {'numero': f.numero, 'bl': l.numeroBl, 'ttc': ttc});
        return f;
      });
}
