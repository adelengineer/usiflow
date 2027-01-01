import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/tableau_de_bord_repository.dart';
import 'package:usiflow/domain/natures_operation.dart';

import '../helpers.dart';

/// Opérations hors usinage (v10) : traitement thermique / de surface dans l'atelier
/// ou chez un sous-traitant (envoi par lots, retour partiel, refusées à renvoyer).
void main() {
  late Contexte c;
  late FluxRepository flux;
  late CommandesRepository commandes;
  late AtelierRepository atelier;
  late String clientId;
  late String karim;
  late String tour;
  late String four;
  late Acteur resp;
  late Acteur ouvrier;

  setUp(() async {
    c = Contexte(await baseDeTest(), maintenant: DateTime(2026, 12, 14, 9).toUtc());
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    karim = await c.creerOuvrier('Karim');
    ouvrier = Acteur(utilisateurId: karim, appareilId: 'tel');
    clientId = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: resp);
    final machines = MachinesRepository(c.db, c.historique, horloge: c.horloge);
    tour = await machines.creer(
      SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
      acteur: resp,
    );
    four = await machines.creer(
      SaisieMachine(nom: 'Four', type: 'Four', ouvrierIds: {karim}),
      acteur: resp,
    );
  });
  tearDown(() => c.db.close());

  /// Tournage → Traitement thermique (dehors chez Thermo DZ) → Rectification.
  Future<String> piece({int quantite = 10, bool thermiqueDehors = true}) async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        matiereClient: true,
        lignes: [SaisieLigne(designation: 'Axe trempé', quantite: quantite)],
      ),
      acteur: resp,
      surServeur: true,
    );
    final p = (await commandes.pieces(id)).single.id;
    await flux.definirPreparation(
      p,
      operations: [
        (description: 'Tournage', typeMachine: 'Tour CN'),
        (description: 'Trempe', typeMachine: thermiqueDehors ? null : 'Four'),
        (description: 'Rectification', typeMachine: 'Tour CN'),
      ],
      options: [
        const OptionsOperation(),
        OptionsOperation(nature: 'traitement_thermique', externe: thermiqueDehors, fournisseur: 'Thermo DZ'),
        const OptionsOperation(nature: 'rectification'),
      ],
      acteur: resp,
    );
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    return p;
  }

  Future<void> faire(String pieceId, String machine, int q, {String? operationId}) async {
    final a = await atelier.affecter(pieceId: pieceId, machineId: machine, ouvrierId: karim, operationId: operationId, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    await atelier.fin(a, quantite: q, acteur: ouvrier);
  }

  test('natures : types de base + types de l’atelier, réglages gardés', () {
    final l = NaturesOperation.depuisJson([
      {'code': 'traitement_thermique', 'externe': false, 'fournisseur': 'Four maison'},
      {'code': 'x_sablage', 'libelle': 'Sablage', 'externe': true},
    ]);
    expect(l.first.code, 'usinage');
    expect(l.firstWhere((n) => n.code == 'traitement_thermique').externe, isFalse);
    expect(l.firstWhere((n) => n.code == 'traitement_surface').externe, isTrue);
    expect(l.last.libelle, 'Sablage');
    expect(NaturesOperation.nouveauCode('Sablage', l.map((n) => n.code)), 'x_sablage_2');
  });

  test('opération dehors : pas dans « À affecter », envoi partiel, retour partiel, refusées renvoyées, puis la suite', () async {
    final p = await piece();
    final ops = await flux.operations(p);
    expect(ops[1].externe, isTrue);
    expect(ops[1].nature, 'traitement_thermique');

    await faire(p, tour, 10);
    // Le tournage est fini : la trempe n'est PAS affectable sur une machine…
    expect((await atelier.surveillerAAffecter().first).where((x) => x.piece.id == p), isEmpty);
    await expectLater(
      atelier.affecter(pieceId: p, machineId: four, ouvrierId: karim, operationId: ops[1].id, acteur: resp),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'erreur', ErreurFlux.operationExterne)),
    );
    // … elle est « à envoyer », avec le sous-traitant prévu.
    final aEnvoyer = await atelier.surveillerAEnvoyer().first;
    expect(aEnvoyer.single.operationId, ops[1].id);
    expect(aEnvoyer.single.fournisseurPrevu, 'Thermo DZ');
    expect(aEnvoyer.single.envoyables, 10);
    expect((await TableauDeBordRepository(c.db, horloge: c.horloge).surveillerCompteurs().first).aAffecter, 0);

    // 6 partent, puis 4.
    final e1 = await atelier.envoyerSousTraitance(pieceId: p, operationId: ops[1].id, fournisseur: 'Thermo DZ', quantite: 6, acteur: resp);
    expect((await atelier.surveillerAEnvoyer().first).single.envoyables, 4);
    // Il en reste 4 à envoyer : le compteur du menu ne disparaît pas.
    expect((await TableauDeBordRepository(c.db, horloge: c.horloge).surveillerCompteurs().first).sousTraitance, 1);
    expect(await atelier.dernierSousTraitant(ops[1].id), 'Thermo DZ');
    await expectLater(
      atelier.envoyerSousTraitance(pieceId: p, operationId: ops[1].id, fournisseur: 'Thermo DZ', quantite: 5, acteur: resp),
      throwsA(isA<FluxException>()),
    );
    await atelier.envoyerSousTraitance(
      pieceId: p,
      operationId: ops[1].id,
      fournisseur: 'Thermo DZ',
      quantite: 4,
      retourPrevu: DateTime.utc(2026, 12, 10),
      acteur: resp,
    );
    expect(await atelier.surveillerAEnvoyer().first, isEmpty);
    // Rectification ouverte en flux, mais rien n'est encore revenu.
    final rect = (await atelier.surveillerAAffecter().first).single;
    expect(rect.operationId, ops[2].id);
    expect(rect.pretesPrecedente, 0);
    // Retour prévu le 10/12 dépassé : compteur sous-traitance.
    expect((await TableauDeBordRepository(c.db, horloge: c.horloge).surveillerCompteurs().first).sousTraitance, 1);

    // 1er lot : 4 bonnes, 1 refusée (dureté), 1 encore chez lui.
    await atelier.recevoirSousTraitance(e1, bonnes: 4, refusees: 1, motifRefus: 'Dureté insuffisante', cout: 3000, acteur: resp);
    final envois = await atelier.surveillerEnvois().first;
    expect(envois.map((e) => e.envoi.quantite), unorderedEquals([4, 1]));
    expect((await flux.operations(p))[1].statut, 'en_cours');
    // La refusée est à renvoyer.
    expect((await atelier.surveillerAEnvoyer().first).single.envoyables, 1);
    // Les 4 revenues bonnes n'attendent pas la refusée : la rectification reste ouverte.
    expect((await atelier.surveillerAAffecter().first).single.pretesPrecedente, 4);

    // Renvoi de la refusée : la rectification peut commencer sur les 4 revenues.
    final e3 = await atelier.envoyerSousTraitance(pieceId: p, operationId: ops[1].id, fournisseur: 'Thermo DZ', quantite: 1, acteur: resp);
    expect((await atelier.surveillerAAffecter().first).single.pretesPrecedente, 4);
    for (final e in await atelier.surveillerEnvois().first) {
      await atelier.recevoirSousTraitance(e.envoi.id, bonnes: e.envoi.quantite, acteur: resp);
    }
    expect(e3, isNotEmpty);
    expect((await flux.operations(p))[1].statut, 'terminee');
    expect(await atelier.surveillerEnvois().first, isEmpty);

    // Rectification, puis la pièce part au Contrôle.
    await faire(p, tour, 10, operationId: ops[2].id);
    expect((await flux.piece(p)).etapeActuelle, 'controle');
    expect((await flux.piece(p)).quantiteFaite, 10);
  });

  test('opération précédente pas finie : les pièces déjà prêtes à partir comptent dans le menu', () async {
    final p = await piece();
    Future<int> compteur() async => (await TableauDeBordRepository(c.db, horloge: c.horloge).surveillerCompteurs().first).sousTraitance;
    expect(await compteur(), 0);
    await faire(p, tour, 6);
    expect((await flux.operations(p)).first.statut, isNot('terminee'));
    final aEnvoyer = (await atelier.surveillerAEnvoyer().first).single;
    expect(aEnvoyer.envoyables, 6);
    expect(await compteur(), 1);
    await atelier.envoyerSousTraitance(
      pieceId: p,
      operationId: aEnvoyer.operationId!,
      fournisseur: 'Thermo DZ',
      quantite: 6,
      acteur: resp,
    );
    expect(await compteur(), 0);
  });

  test('dernière opération dehors : la réception envoie la pièce au Contrôle ; refus sans motif interdit ; annulation', () async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        matiereClient: true,
        lignes: const [SaisieLigne(designation: 'Bride', quantite: 5)],
      ),
      acteur: resp,
      surServeur: true,
    );
    final p = (await commandes.pieces(id)).single.id;
    await flux.definirPreparation(
      p,
      operations: const [(description: 'Tournage', typeMachine: 'Tour CN'), (description: 'Zingage', typeMachine: null)],
      options: const [
        OptionsOperation(),
        OptionsOperation(nature: 'traitement_surface', externe: true),
      ],
      acteur: resp,
    );
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    await faire(p, tour, 5);
    final op = (await flux.operations(p)).last.id;
    await expectLater(
      atelier.envoyerSousTraitance(pieceId: p, operationId: op, fournisseur: ' ', quantite: 5, acteur: resp),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'erreur', ErreurFlux.fournisseurObligatoire)),
    );
    final e = await atelier.envoyerSousTraitance(pieceId: p, operationId: op, fournisseur: 'Galva Blida', quantite: 5, acteur: resp);
    await atelier.annulerEnvoi(e, motif: 'Saisi par erreur', acteur: resp);
    expect((await atelier.surveillerAEnvoyer().first).single.envoyables, 5);
    final e2 = await atelier.envoyerSousTraitance(pieceId: p, operationId: op, fournisseur: 'Galva Blida', quantite: 5, acteur: resp);
    await expectLater(
      atelier.recevoirSousTraitance(e2, bonnes: 4, refusees: 1, acteur: resp),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'erreur', ErreurFlux.motifObligatoire)),
    );
    await atelier.recevoirSousTraitance(e2, bonnes: 5, cout: 2500, acteur: resp);
    final piece = await flux.piece(p);
    expect(piece.etapeActuelle, 'controle');
    expect(piece.quantiteFaite, 5);
    expect(await atelier.sousTraitantsConnus(), contains('Galva Blida'));
  });

  test('traitement thermique DANS l’atelier : affecté au four comme une machine', () async {
    final p = await piece(thermiqueDehors: false);
    await faire(p, tour, 10);
    expect(await atelier.surveillerAEnvoyer().first, isEmpty);
    final l = (await atelier.surveillerAAffecter().first).single;
    expect(l.nature, 'traitement_thermique');
    expect(l.externe, isFalse);
    await faire(p, four, 10, operationId: l.operationId);
    expect((await flux.operations(p))[1].statut, 'terminee');
  });
}
