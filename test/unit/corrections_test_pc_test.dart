import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/delais.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';

import '../helpers.dart';

void main() {
  test('délai : en retard seulement le lendemain (heure locale) ; délai choisi = fin du jour local', () {
    final d = delaiDuJour(DateTime(2026, 12, 24));
    expect(d.toLocal().day, 24, reason: 'plus de décalage +1 jour');
    expect(d.toLocal().hour, 23);
    final midiLe24 = DateTime(2026, 12, 24, 12).toUtc();
    expect(delaiDepasse(DateTime(2026, 12, 24, 8).toUtc(), midiLe24), isFalse, reason: 'délai = aujourd\'hui : pas en retard');
    expect(delaiDepasse(DateTime(2026, 12, 23, 23).toUtc(), midiLe24), isTrue);
    expect(delaiSuivi(statut: 'active', etape: 'fabrication'), isTrue);
    expect(delaiSuivi(statut: 'active', etape: 'paiement'), isFalse);
  });

  group('contrôle : rejet partiel', () {
    late Contexte c;
    late FluxRepository flux;
    late AtelierRepository atelier;
    late LivraisonsRepository livraisons;
    late Acteur resp;
    late String piece;
    late String clientId;
    late String tour;
    late String karim;

    setUp(() async {
      c = await Contexte.creer();
      flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
      atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
      livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
      resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
      karim = await c.creerOuvrier('Karim');
      clientId = await ClientsRepository(
        c.db,
        c.historique,
        horloge: c.horloge,
      ).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: resp);
      tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
        SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
        acteur: resp,
      );
      final cmds = CommandesRepository(c.db, c.historique, horloge: c.horloge);
      final cmd = await cmds.creer(
        SaisieCommande(
          clientId: clientId,
          delai: DateTime.utc(2026, 12, 20),
          matiereClient: true,
          lignes: const [SaisieLigne(designation: 'Axe', quantite: 6)],
        ),
        acteur: resp,
        surServeur: true,
      );
      piece = (await cmds.pieces(cmd)).single.id;
      await flux.avancer(piece, acteur: resp);
      await flux.avancer(piece, acteur: resp);
      final a = await atelier.affecter(pieceId: piece, machineId: tour, ouvrierId: karim, acteur: resp);
      await atelier.debut(a, acteur: resp);
      await expectLater(atelier.fin(a, quantite: 22423, acteur: resp), throwsA(isA<FluxException>()), reason: 'quantité faite bornée');
      await atelier.fin(a, quantite: 6, acteur: resp);
    });
    tearDown(() => c.db.close());

    test('retouche : 5 bonnes livrables tout de suite, 1 en retouche affichée « 1 à retoucher » avec le motif', () async {
      await flux.enregistrerControle(piece, quantiteControlee: 6, quantiteRejetee: 1, motifTexte: 'cote', acteur: resp);
      expect((await flux.piece(piece)).etapeActuelle, 'fabrication');
      final aAffecter = (await atelier.surveillerAAffecter().first).single;
      expect(aAffecter.rejetee, isTrue);
      expect(aAffecter.rejetQuantite, 1);
      expect(aAffecter.rejetTexte, 'cote');
      final aLivrer = await livraisons.surveillerALivrer().first;
      expect(aLivrer.single.disponible, 5, reason: 'les acceptées se livrent pendant la retouche');
      await livraisons.creerBl(clientId: clientId, quantites: {piece: 5}, surServeur: true, acteur: resp);
      expect((await flux.piece(piece)).etapeActuelle, 'fabrication');
    });

    test('rebut : les bonnes avancent ; livrées en avance + rebut → la pièce ne reste pas bloquée en Livraison', () async {
      await flux.enregistrerControle(piece, quantiteControlee: 6, quantiteRejetee: 1, motifTexte: 'fissure', rebut: true, acteur: resp);
      expect(await flux.quantiteRebut(piece), 1);
      expect((await flux.piece(piece)).etapeActuelle, isNot('fabrication'));
      expect((await flux.piece(piece)).etapeActuelle, 'tarification');
      await flux.fixerPrix(piece, prixUnitaire: 100, acteur: resp);
      expect((await flux.piece(piece)).etapeActuelle, 'livraison');
      await livraisons.creerBl(clientId: clientId, quantites: {piece: 5}, surServeur: true, acteur: resp);
      expect((await flux.piece(piece)).etapeActuelle, 'paiement', reason: '5 livrées + 1 rebut = 6');
    });
  });
}
