import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/tarification_repository.dart';

import '../helpers.dart';

/// Lot 4 du « Cas réels » : remise, BL annulé, retour client, BL sans prix, acompte,
/// encaissement global, chèques, créance irrécouvrable, relevé et relances.
void main() {
  late Contexte c;
  late FluxRepository flux;
  late LivraisonsRepository livraisons;
  late EncaissementsRepository enc;
  late CommandesRepository cmds;
  late String client;
  late Acteur acteur;

  setUp(() async {
    c = await Contexte.creer();
    acteur = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc-1');
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
    enc = EncaissementsRepository(c.db, c.historique, flux, horloge: c.horloge);
    cmds = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    client = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: acteur);
  });
  tearDown(() => c.db.close());

  /// Pièce de [q] acceptée au contrôle, à l'étape Livraison, prix [prix] DA (null = pas encore tarifée).
  Future<String> pieceALivrer({int q = 10, double? prix = 1000, String etape = 'livraison'}) async {
    final cmd = await cmds.creer(
      SaisieCommande(
        clientId: client,
        delai: DateTime.utc(2027, 1, 20),
        matiereClient: true,
        lignes: [SaisieLigne(designation: 'Axe', quantite: q)],
      ),
      acteur: acteur,
      surServeur: true,
    );
    final p = (await cmds.pieces(cmd)).single.id;
    await flux.definirPreparation(p, operations: [(description: 'Tournage', typeMachine: null)], acteur: acteur);
    await (c.db.update(c.db.operations)..where((o) => o.pieceId.equals(p))).write(const OperationsCompanion(statut: Value('terminee')));
    await (c.db.update(c.db.pieces)..where((x) => x.id.equals(p))).write(
      PiecesCompanion(etapeActuelle: Value(etape), quantiteAcceptee: Value(q), quantiteFaite: Value(q), prixFinal: Value(prix)),
    );
    return p;
  }

  Future<String> blId(String numero) async =>
      (await (c.db.select(c.db.livraisons)..where((l) => l.numeroBl.equals(numero))).getSingle()).id;
  Future<Piece> piece(String id) => flux.piece(id);

  test('R1 remise : en % sur le BL, sur la facture, refusée après facture ou si plus grande que le BL', () async {
    final p = await pieceALivrer();
    final bl = await blId(await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: acteur));
    await expectLater(livraisons.appliquerRemise(bl, montant: 500, motif: ' ', acteur: acteur), throwsA(isA<FluxException>()));
    await expectLater(livraisons.appliquerRemise(bl, montant: 20000, motif: 'x', acteur: acteur), throwsA(isA<FluxException>()));
    await livraisons.appliquerRemise(bl, pct: 5, motif: 'Client fidèle', acteur: acteur);
    expect(await enc.montantBl(bl), 9500);
    final bons = await livraisons.surveillerBons().first;
    expect((bons.single.brut, bons.single.montant), (10000.0, 9500.0));
    final f = await enc.facturer(bl, surServeur: true, acteur: acteur);
    expect(f.montantHt, 9500);
    await expectLater(
      livraisons.appliquerRemise(bl, montant: 0, motif: '', acteur: acteur),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.blDejaFacture)),
    );
  });

  test('L1 annuler le BL : numéro gardé, pièces à livrer de nouveau, refus si payé', () async {
    final p = await pieceALivrer();
    final numero = await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: acteur);
    final bl = await blId(numero);
    expect((await piece(p)).etapeActuelle, 'paiement');
    final pay = await enc.enregistrer(livraisonId: bl, montant: 100, mode: 'especes', acteur: acteur);
    await expectLater(
      livraisons.annulerBl(bl, motif: 'Erreur', acteur: acteur),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.blDejaPaye)),
    );
    await enc.annuler(pay, motif: 'Erreur', acteur: acteur);
    await livraisons.annulerBl(bl, motif: 'BL fait pour le mauvais client', acteur: acteur);
    final l = await (c.db.select(c.db.livraisons)..where((x) => x.id.equals(bl))).getSingle();
    expect((l.numeroBl, l.statut, l.motifAnnulation), (numero, 'annule', 'BL fait pour le mauvais client'));
    final pi = await piece(p);
    expect((pi.quantiteLivree, pi.etapeActuelle), (0, 'livraison'));
    expect((await livraisons.surveillerALivrer().first).single.disponible, 10);
    expect(await enc.surveillerAEncaisser().first, isEmpty);
    // Le numéro suivant ne réutilise pas l'ancien.
    expect(await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: acteur), isNot(numero));
  });

  test('L2 + Z1 retour client (retouche) : pièce archivée rouverte, relivrée à 0 DA, pas de double facture', () async {
    final p = await pieceALivrer();
    final bl = await blId(await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: acteur));
    await enc.enregistrer(livraisonId: bl, montant: 10000, mode: 'virement', acteur: acteur);
    expect((await piece(p)).etapeActuelle, 'archive');

    await expectLater(
      livraisons.enregistrerRetour(
        livraisonId: bl,
        pieceId: p,
        quantite: 11,
        motif: 'Cote',
        decision: DecisionRetour.retouche,
        acteur: acteur,
      ),
      throwsA(isA<FluxException>()),
    );
    await livraisons.enregistrerRetour(
      livraisonId: bl,
      pieceId: p,
      quantite: 3,
      motif: 'Ø hors tolérance',
      decision: DecisionRetour.retouche,
      acteur: acteur,
    );
    var pi = await piece(p);
    expect(
      (pi.statut, pi.etapeActuelle, pi.quantiteAcceptee, pi.quantiteLivree, pi.quantiteSansFacture),
      ('active', 'fabrication', 7, 7, 3),
    );
    final ctl = await (c.db.select(c.db.controles)..where((x) => x.pieceId.equals(p))).get();
    expect(ctl.single.resultat, 'non_conforme', reason: 'apparaît comme une retouche dans Affectation / Notifications');

    // Retouchées puis acceptées : relivrées à 0 DA, le BL est soldé tout de suite.
    await (c.db.update(
      c.db.pieces,
    )..where((x) => x.id.equals(p))).write(const PiecesCompanion(etapeActuelle: Value('livraison'), quantiteAcceptee: Value(10)));
    final bl2 = await blId(await livraisons.creerBl(clientId: client, quantites: {p: 3}, surServeur: true, acteur: acteur));
    expect(await enc.montantBl(bl2), 0);
    pi = await piece(p);
    expect((pi.quantiteSansFacture, pi.etapeActuelle), (0, 'archive'));
  });

  test('L2 retour client : refabrication et avoir (surplus en crédit client)', () async {
    final p = await pieceALivrer();
    final bl = await blId(await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: acteur));
    await livraisons.enregistrerRetour(
      livraisonId: bl,
      pieceId: p,
      quantite: 2,
      motif: 'Fissure',
      decision: DecisionRetour.refabrication,
      acteur: acteur,
    );
    final pi = await piece(p);
    expect((pi.quantiteARefaire, pi.etapeActuelle, pi.quantiteSansFacture), (2, 'fabrication', 2));

    // Avoir de 1 500 DA sur un BL dont il reste 1 000 DA : 1 000 sur le BL, 500 en crédit.
    await enc.enregistrer(livraisonId: bl, montant: 9000, mode: 'especes', acteur: acteur);
    await livraisons.enregistrerRetour(
      livraisonId: bl,
      pieceId: p,
      quantite: 1,
      motif: 'Rayure',
      decision: DecisionRetour.avoir,
      montantAvoir: 1500,
      acteur: acteur,
    );
    expect((await enc.detail(bl)).reste, 0);
    expect(await enc.creditClient(client), 500);
    // Plus que le BL entier : faute de frappe, refusé.
    await expectLater(
      enc.donnerAvoir(bl, montant: 10001, motif: 'x', acteur: acteur),
      throwsA(isA<EncaissementException>().having((e) => e.erreur, 'e', ErreurEncaissement.montantInvalide)),
    );
  });

  test('L3 BL sans prix : droit requis, prix reporté au BL ensuite, facture bloquée avant', () async {
    final p = await pieceALivrer(prix: null, etape: 'tarification');
    await expectLater(
      livraisons.creerBl(clientId: client, quantites: {p: 4}, surServeur: true, sansPrixAutorise: false, acteur: acteur),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.livraisonSansPrix)),
    );
    final bl = await blId(await livraisons.creerBl(clientId: client, quantites: {p: 4}, surServeur: true, acteur: acteur));
    expect((await livraisons.surveillerBons().first).single.sansPrix, isTrue);
    await expectLater(
      enc.facturer(bl, surServeur: true, acteur: acteur),
      throwsA(isA<EncaissementException>().having((e) => e.erreur, 'e', ErreurEncaissement.prixManquant)),
    );
    await flux.fixerPrix(p, prixUnitaire: 1200, acteur: acteur);
    expect(await enc.montantBl(bl), 4800);
    expect((await enc.facturer(bl, surServeur: true, acteur: acteur)).montantHt, 4800);
  });

  test('Y2 acompte : crédit client utilisé automatiquement sur le BL suivant', () async {
    final p = await pieceALivrer();
    await enc.enregistrerAcompte(clientId: client, montant: 3000, mode: 'virement', acteur: acteur);
    expect(await enc.creditClient(client), 3000);
    final bl = await blId(await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: acteur));
    final d = await enc.detail(bl);
    expect((d.paye, d.reste), (3000.0, 7000.0));
    expect(d.paiements.single.mode, 'credit');
    expect(await enc.creditClient(client), 0);
  });

  test('Y3 encaissement global : les BL les plus anciens d\'abord, le surplus en crédit', () async {
    final p1 = await pieceALivrer();
    final p2 = await pieceALivrer(q: 5);
    final bl1 = await blId(await livraisons.creerBl(clientId: client, quantites: {p1: 10}, surServeur: true, acteur: acteur));
    c.horloge.avancer(const Duration(days: 1));
    final bl2 = await blId(await livraisons.creerBl(clientId: client, quantites: {p2: 5}, surServeur: true, acteur: acteur));
    final r = await enc.enregistrerGlobal(clientId: client, montant: 16000, mode: 'cheque', acteur: acteur);
    expect((r.nbBl, r.surCredit), (2, 1000.0));
    expect(((await enc.detail(bl1)).reste, (await enc.detail(bl2)).reste), (0.0, 0.0));
    final groupes = {for (final x in await c.db.select(c.db.paiements).get()) x.groupeId};
    expect(groupes, hasLength(1));
  });

  test('Y4 chèque rejeté : la dette revient, la pièce archivée repasse au Paiement', () async {
    final p = await pieceALivrer();
    final bl = await blId(await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: acteur));
    final ch = await enc.enregistrer(
      livraisonId: bl,
      montant: 10000,
      mode: 'cheque',
      echeance: DateTime.utc(2027, 1, 5),
      note: 'BNA 0012',
      acteur: acteur,
    );
    expect((await piece(p)).etapeActuelle, 'archive');
    expect((await enc.surveillerCheques().first).single.paiement.chequeStatut, 'recu');
    await expectLater(enc.rejeterCheque(ch, motif: ' ', acteur: acteur), throwsA(isA<EncaissementException>()));
    await enc.rejeterCheque(ch, motif: 'Sans provision', acteur: acteur);
    expect((await enc.detail(bl)).reste, 10000);
    expect((await piece(p)).etapeActuelle, 'paiement');
    expect(await enc.surveillerCheques().first, isEmpty);

    final ch2 = await enc.enregistrer(livraisonId: bl, montant: 10000, mode: 'cheque', acteur: acteur);
    await enc.encaisserCheque(ch2, acteur: acteur);
    expect((await (c.db.select(c.db.paiements)..where((x) => x.id.equals(ch2))).getSingle()).chequeStatut, 'encaisse');
    expect((await piece(p)).etapeActuelle, 'archive');
  });

  test('Y4 chèque d\'acompte rejeté après usage : l\'utilisation du crédit est annulée', () async {
    final p = await pieceALivrer();
    final ch = await enc.enregistrerAcompte(clientId: client, montant: 10000, mode: 'cheque', acteur: acteur);
    final bl = await blId(await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: acteur));
    expect((await piece(p)).etapeActuelle, 'archive');
    await enc.rejeterCheque(ch, motif: 'Sans provision', acteur: acteur);
    expect((await enc.detail(bl)).reste, 10000);
    expect(await enc.creditClient(client), 0);
    expect((await piece(p)).etapeActuelle, 'paiement');
  });

  test('Y5 créance irrécouvrable : BL clos, pièce archivée, hors des encaissements', () async {
    final p = await pieceALivrer();
    final bl = await blId(await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: acteur));
    await enc.enregistrer(livraisonId: bl, montant: 4000, mode: 'especes', acteur: acteur);
    await expectLater(enc.passerEnPerte(bl, motif: '', acteur: acteur), throwsA(isA<EncaissementException>()));
    await enc.passerEnPerte(bl, motif: 'Client disparu', acteur: acteur);
    expect((await enc.detail(bl)).solde, isTrue);
    expect((await piece(p)).etapeActuelle, 'archive');
  });

  test('Y6 relevé de compte et clients à relancer par ancienneté', () async {
    final p1 = await pieceALivrer();
    final p2 = await pieceALivrer(q: 2);
    await enc.enregistrerAcompte(clientId: client, montant: 1000, mode: 'especes', acteur: acteur);
    final bl1 = await blId(await livraisons.creerBl(clientId: client, quantites: {p1: 10}, surServeur: true, acteur: acteur));
    await enc.enregistrer(livraisonId: bl1, montant: 2000, mode: 'ccp', acteur: acteur);
    c.horloge.avancer(const Duration(days: 45));
    await livraisons.creerBl(clientId: client, quantites: {p2: 2}, surServeur: true, acteur: acteur);
    c.horloge.avancer(const Duration(days: 30));

    final debut = c.horloge.maintenant().subtract(const Duration(days: 365));
    final r = await enc.releve(client, du: debut, au: c.horloge.maintenant().toLocal());
    // Débits : 10 000 + 2 000 ; crédits : acompte 1 000 + 2 000 (l'utilisation du crédit ne compte pas deux fois).
    expect(r.lignes.fold<double>(0, (s, x) => s + x.debit), 12000);
    expect(r.lignes.fold<double>(0, (s, x) => s + x.credit), 3000);
    expect(r.solde, 9000);

    final rel = await enc.clientsARelancer();
    expect(rel.single.tranches, [2000, 0, 7000, 0], reason: 'BL de 75 jours : 7 000 ; BL de 30 jours : 2 000 (0–30 j)');
    expect(rel.single.total, 9000);
  });

  test('R2 retouche non facturée par défaut, R4 frais divers ajoutés sans marge', () {
    final sans = PropositionPrix.calculer(
      methode: const MethodeTarif(margePct: 10),
      temps: const [TempsMachine('Tour', 60, 1200)],
      prixAchats: const [],
      coutsExterieurs: const [],
      quantite: 10,
      fraisDivers: const [(libelle: 'Transport', montant: 500)],
      minutesRetouche: 30,
    );
    // (60/60 × 1 200) × 1,10 + 500 = 1 820 DA ; 182 DA / pièce.
    expect(sans.total, closeTo(1820, 0.001));
    expect(sans.unitaire, closeTo(182, 0.001));
    expect(sans.toJson()['retouche_facturee'], isFalse);
  });
}
