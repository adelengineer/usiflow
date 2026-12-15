import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';

import '../helpers.dart';

void main() {
  late Contexte c;
  late FluxRepository flux;
  late LivraisonsRepository livraisons;
  late EncaissementsRepository enc;
  late String piece;
  late String client;
  const acteur = Acteur(appareilId: 'pc-1');

  setUp(() async {
    c = await Contexte.creer();
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
    enc = EncaissementsRepository(c.db, c.historique, flux, horloge: c.horloge);
    client = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: acteur);
    final cmds = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    final cmd = await cmds.creer(
      SaisieCommande(
        clientId: client,
        delai: DateTime.utc(2027, 1, 20),
        lignes: const [SaisieLigne(designation: 'Axe', quantite: 10)],
      ),
      acteur: acteur,
      surServeur: true,
    );
    piece = (await cmds.pieces(cmd)).single.id;
    // Pièce acceptée au contrôle et tarifée 1 000 DA : à l'étape Livraison.
    await (c.db.update(c.db.pieces)..where((p) => p.id.equals(piece))).write(
      const PiecesCompanion(
        etapeActuelle: Value('livraison'),
        quantiteAcceptee: Value(10),
        quantiteFaite: Value(10),
        prixFinal: Value(1000),
      ),
    );
  });
  tearDown(() => c.db.close());

  Future<String> etape() async => (await flux.piece(piece)).etapeActuelle;

  test('deux BL partiels : la pièce n\'est archivée que quand TOUS ses BL sont soldés', () async {
    await livraisons.creerBl(clientId: client, quantites: {piece: 4}, surServeur: true, acteur: acteur);
    await livraisons.creerBl(clientId: client, quantites: {piece: 6}, surServeur: true, acteur: acteur);
    expect(await etape(), 'paiement');
    final bls = await enc.surveillerAEncaisser().first;
    expect([for (final b in bls) b.montant], [4000, 6000]);

    // Trop payé → refusé ; montant nul → refusé.
    expect(
      () => enc.enregistrer(livraisonId: bls[1].livraison.id, montant: 7000, mode: 'especes', acteur: acteur),
      throwsA(isA<EncaissementException>().having((e) => e.erreur, 'erreur', ErreurEncaissement.depasseReste)),
    );
    expect(
      () => enc.enregistrer(livraisonId: bls[1].livraison.id, montant: 0, mode: 'especes', acteur: acteur),
      throwsA(isA<EncaissementException>()),
    );

    await enc.enregistrer(livraisonId: bls[1].livraison.id, montant: 6000, mode: 'ccp', acteur: acteur);
    expect(await etape(), 'paiement', reason: 'le premier BL n\'est pas payé');
    await enc.enregistrer(livraisonId: bls[0].livraison.id, montant: 1500, mode: 'cheque', note: 'Chq 123', acteur: acteur);
    expect((await enc.detail(bls[0].livraison.id)).reste, 2500);
    expect(await etape(), 'paiement');
    final id = await enc.enregistrer(livraisonId: bls[0].livraison.id, montant: 2500, mode: 'especes', acteur: acteur);
    expect(await etape(), 'archive');
    expect(await enc.surveillerAEncaisser().first, isEmpty);

    // Paiement annulé (jamais supprimé) : le BL redevient à encaisser.
    await enc.annuler(id, motif: 'Erreur de saisie', acteur: acteur);
    expect((await enc.detail(bls[0].livraison.id)).reste, 2500);
    expect(await c.db.select(c.db.paiements).get(), hasLength(3));
  });

  test('facture : une par BL, FAC-AAAA-NNNNN, TVA réglable, TTC = HT × (1 + TVA/100)', () async {
    final numero = await livraisons.creerBl(clientId: client, quantites: {piece: 10}, surServeur: true, acteur: acteur);
    final bl = (await c.db.select(c.db.livraisons).getSingle()).id;
    expect(numero, 'BL-2026-00001');
    expect(() => enc.facturer(bl, surServeur: false, acteur: acteur), throwsA(isA<EncaissementException>()));

    final sansTva = await enc.facturer(bl, surServeur: true, acteur: acteur);
    expect((sansTva.numero, sansTva.montantHt, sansTva.tauxTvaPct, sansTva.montantTtc), ('FAC-2026-00001', 10000.0, null, 10000.0));
    expect((await enc.facturer(bl, surServeur: true, acteur: acteur)).id, sansTva.id, reason: 'pas de doublon');

    // Avec TVA 19 % sur un nouveau BL.
    await ParametresRepository(c.db, horloge: c.horloge).ecrire(EncaissementsRepository.cleTva, 19);
    await (c.db.update(c.db.pieces)..where((p) => p.id.equals(piece))).write(
      const PiecesCompanion(etapeActuelle: Value('livraison'), quantiteAcceptee: Value(20), quantite: Value(20)),
    );
    await livraisons.creerBl(clientId: client, quantites: {piece: 10}, surServeur: true, acteur: acteur);
    final bl2 = (await (c.db.select(c.db.livraisons)..where((l) => l.numeroBl.equals('BL-2026-00002'))).getSingle()).id;
    final f = await enc.facturer(bl2, surServeur: true, acteur: acteur);
    expect((f.numero, f.tauxTvaPct, f.montantTtc), ('FAC-2026-00002', 19.0, 11900.0));
    // Le reste à payer suit le TTC.
    expect((await enc.detail(bl2)).reste, 11900);
  });
}
