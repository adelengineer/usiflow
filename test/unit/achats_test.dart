import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/repositories/achats_repository.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';

import '../helpers.dart';

/// Achats réels (A2–A7, P5) : commande fournisseur et date promise, réception partielle
/// ou non conforme, lancement avec une partie de la matière, manque matière, BCF.
void main() {
  late Contexte c;
  late FluxRepository flux;
  late CommandesRepository commandes;
  late AtelierRepository atelier;
  late AchatsRepository achats;
  late String clientId;
  late String karim;
  late String tour;
  late Acteur resp;
  late Acteur ouvrier;

  setUp(() async {
    c = Contexte(await baseDeTest(), maintenant: DateTime(2026, 12, 14, 9).toUtc());
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
    achats = AchatsRepository(c.db, c.historique, flux, horloge: c.horloge);
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    karim = await c.creerOuvrier('Karim');
    ouvrier = Acteur(utilisateurId: karim, appareilId: 'tel');
    clientId = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'Cosider'), acteur: resp);
    tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
      acteur: resp,
    );
  });
  tearDown(() => c.db.close());

  /// Pièce arrivée aux Achats (gamme : une opération de tournage).
  Future<String> pieceAuxAchats({int quantite = 10}) async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        lignes: [SaisieLigne(designation: 'Bague', quantite: quantite)],
      ),
      acteur: resp,
      surServeur: true,
    );
    final p = (await commandes.pieces(id)).single.id;
    await flux.definirPreparation(p, operations: [(description: 'Tournage', typeMachine: 'Tour CN')], acteur: resp);
    while ((await flux.piece(p)).etapeActuelle != 'achats') {
      await flux.avancer(p, acteur: resp);
    }
    expect((await flux.piece(p)).etapeActuelle, 'achats');
    return p;
  }

  test('commande avec date promise, en retard, réception partielle puis complète → Fabrication', () async {
    final p = await pieceAuxAchats();
    final a = await achats.commander(
      pieceId: p,
      quantite: 20,
      unite: 'kg',
      fournisseur: 'Métal Blida',
      prix: 9000,
      dateLivraisonPrevue: DateTime(2026, 12, 13),
      acteur: resp,
    );
    var enCours = await achats.surveillerEnCours().first;
    expect(enCours.single.enRetard(c.horloge.maintenant()), isTrue);
    expect(enCours.single.resteARecevoir, 20);

    await achats.recevoir(a, conforme: 12, numeroCoulee: 'C-4471', numeroCertificat: '3.1 n° 88', acteur: resp);
    expect((await flux.piece(p)).etapeActuelle, 'achats', reason: 'il manque 8 kg');
    enCours = await achats.surveillerEnCours().first;
    expect(enCours.single.resteARecevoir, 8);

    await achats.recevoir(a, conforme: 8, acteur: resp);
    expect((await flux.piece(p)).etapeActuelle, 'fabrication');
    expect(await achats.surveillerEnCours().first, isEmpty);
    final t = await achats.tracabilite(p);
    expect(t.single.coulee, 'C-4471');
    expect(t.single.certificat, '3.1 n° 88');
  });

  test('matière non conforme : motif obligatoire, elle reste à recevoir', () async {
    final p = await pieceAuxAchats();
    final a = await achats.commander(pieceId: p, quantite: 10, fournisseur: 'Métal Blida', acteur: resp);
    await expectLater(achats.recevoir(a, conforme: 6, nonConforme: 4, acteur: resp), throwsA(isA<FluxException>()));
    await achats.recevoir(a, conforme: 6, nonConforme: 4, motifNonConforme: 'Mauvaise nuance (C45 au lieu de 42CD4)', acteur: resp);
    final l = (await achats.surveillerEnCours().first).single;
    expect(l.achat.quantiteNonConforme, 4);
    expect(l.resteARecevoir, 4);
    expect((await flux.piece(p)).etapeActuelle, 'achats');
  });

  test('lancer avec la matière reçue : seules ces pièces s’affectent, le reste à la réception', () async {
    final p = await pieceAuxAchats(quantite: 10);
    final a = await achats.commander(pieceId: p, quantite: 10, unite: 'barre', fournisseur: 'Métal Blida', acteur: resp);
    await achats.recevoir(a, conforme: 4, acteur: resp);
    await achats.lancerPartiel(p, quantite: 4, acteur: resp);
    expect((await flux.piece(p)).etapeActuelle, 'fabrication');
    var aff = await atelier.surveillerAAffecter().first;
    expect(aff.single.reste, 4);
    final x = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(x, acteur: ouvrier);
    await atelier.fin(x, quantite: 4, acteur: ouvrier);
    expect(await atelier.surveillerAAffecter().first, isEmpty);
    expect((await flux.piece(p)).etapeActuelle, 'fabrication', reason: '6 pièces attendent la matière');

    await achats.recevoir(a, conforme: 6, acteur: resp);
    expect((await flux.piece(p)).quantiteLancee, isNull);
    aff = await atelier.surveillerAAffecter().first;
    expect(aff.single.reste, 6);
  });

  test('besoin d’outillage, BCF groupé par fournisseur, annulation avec motif', () async {
    final p = await pieceAuxAchats();
    final b = await achats.creerBesoin(
      pieceId: p,
      nature: 'outillage',
      designation: 'Plaquette CNMG 120408',
      quantite: 10,
      unite: 'u',
      acteur: resp,
    );
    final m = await achats.commander(pieceId: p, quantite: 20, fournisseur: 'Outils Pro', acteur: resp);
    await achats.commander(besoinId: b, quantite: 10, unite: 'u', fournisseur: 'outils pro ', prix: 12000, acteur: resp);
    final autre = await achats.commander(pieceId: p, quantite: 1, fournisseur: 'Autre', acteur: resp);
    await expectLater(achats.creerBonCommande([m, autre], acteur: resp), throwsA(isA<FluxException>()));
    final bc = await achats.creerBonCommande([m, b], acteur: resp);
    final (entete, lignes) = await achats.bonCommande(bc);
    expect(entete.numero, startsWith('BCF-2026-'));
    expect(lignes, hasLength(2));
    await expectLater(achats.annuler(autre, motif: ' ', acteur: resp), throwsA(isA<FluxException>()));
    await achats.annuler(autre, motif: 'Doublon', acteur: resp);
    // L'outillage reçu ne fait pas avancer la pièce : la matière manque encore.
    await achats.recevoir(b, conforme: 10, acteur: resp);
    expect((await flux.piece(p)).etapeActuelle, 'achats');
    await achats.recevoir(m, conforme: 20, acteur: resp);
    expect((await flux.piece(p)).etapeActuelle, 'fabrication');
  });

  test('manque matière : PAUSE « manque matière » visible aux Achats', () async {
    final p = await pieceAuxAchats();
    await flux.confirmerAchat(p, quantite: 5, fournisseur: 'Métal Blida', acteur: resp);
    final x = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(x, acteur: ouvrier);
    final motif = await (c.db.select(c.db.motifs)..where((m) => m.code.equals('manque_matiere'))).getSingle();
    await atelier.pause(x, motifId: motif.id, acteur: ouvrier);
    final manques = await achats.surveillerManquesMatiere().first;
    expect(manques.single.pieceId, p);
    expect(manques.single.machine, 'Tour CN 1');
    expect(manques.single.ouvrier, 'Karim');
  });

  test('C6 réparation d’une pièce du client : état noté, Achats sauté', () async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        lignes: [
          const SaisieLigne(designation: 'Arbre de pompe', quantite: 1, reparation: true, etatReception: 'Portée Ø40 usée, filetage abîmé'),
        ],
      ),
      acteur: resp,
      surServeur: true,
    );
    final p = (await commandes.pieces(id)).single;
    expect(p.reparation, isTrue);
    expect(p.etatReception, 'Portée Ø40 usée, filetage abîmé');
    await flux.definirPreparation(p.id, operations: [(description: 'Rechargement + tournage', typeMachine: 'Tour CN')], acteur: resp);
    await flux.avancer(p.id, acteur: resp);
    await flux.avancer(p.id, acteur: resp);
    expect((await flux.piece(p.id)).etapeActuelle, 'fabrication');
  });
}
