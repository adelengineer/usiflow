import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/listes_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';

import '../helpers.dart';

void main() {
  const acteur = Acteur.systeme;

  group('Machines', () {
    late Contexte c;
    late MachinesRepository machines;

    setUp(() async {
      c = await Contexte.creer();
      machines = MachinesRepository(c.db, c.historique, horloge: c.horloge);
    });
    tearDown(() => c.db.close());

    test('création avec ouvriers habilités, visibles des deux côtés', () async {
      final karim = await c.creerOuvrier('Karim');
      final yacine = await c.creerOuvrier('Yacine', pin: '2222');
      final id = await machines.creer(
        SaisieMachine(nom: ' Tour CN 1 ', type: 'Tour CN', commandeNum: 'Fanuc 0i-TF', tauxHoraire: 1500, ouvrierIds: {karim, yacine}),
        acteur: acteur,
      );
      final d = (await machines.lister()).single;
      expect(d.machine.id, id);
      expect(d.machine.nom, 'Tour CN 1');
      expect(d.machine.tauxHoraire, 1500);
      expect(d.ouvriers.map((u) => u.nom), ['Karim', 'Yacine']);
      expect(await machines.machinesDe(karim), {id});
      expect(await machines.typesUtilises(), ['Tour CN']);
    });

    test('taux horaire facultatif, jamais inventé', () async {
      await machines.creer(
        const SaisieMachine(nom: 'Perceuse', type: 'Perceuse', ouvrierIds: {}),
        acteur: acteur,
      );
      expect((await machines.lister()).single.machine.tauxHoraire, isNull);
    });

    test('nom en double (casse et espaces ignorés), nom/type vides, taux négatif refusés', () async {
      await machines.creer(
        const SaisieMachine(nom: 'Tour 1', type: 'Tour', ouvrierIds: {}),
        acteur: acteur,
      );
      Future<void> essai(SaisieMachine s) => machines.creer(s, acteur: acteur);
      Matcher err(ErreurMachine e) => throwsA(isA<MachineException>().having((x) => x.erreur, 'erreur', e));
      await expectLater(essai(const SaisieMachine(nom: ' tour 1', type: 'Tour', ouvrierIds: {})), err(ErreurMachine.nomPris));
      await expectLater(essai(const SaisieMachine(nom: ' ', type: 'Tour', ouvrierIds: {})), err(ErreurMachine.nomVide));
      await expectLater(essai(const SaisieMachine(nom: 'X', type: '', ouvrierIds: {})), err(ErreurMachine.typeVide));
      await expectLater(essai(const SaisieMachine(nom: 'X', type: 'T', tauxHoraire: -1, ouvrierIds: {})), err(ErreurMachine.tauxNegatif));
    });

    test('retirer un ouvrier = lien marqué supprimé (propagé par la synchro), puis remis', () async {
      final karim = await c.creerOuvrier('Karim');
      final id = await machines.creer(
        SaisieMachine(nom: 'F1', type: 'Fraiseuse', ouvrierIds: {karim}),
        acteur: acteur,
      );
      await machines.definirMachinesDe(karim, {}, acteur: acteur);
      expect((await machines.lister()).single.ouvriers, isEmpty);
      final liens = await c.db.select(c.db.utilisateurMachines).get();
      expect(liens.single.supprime, isTrue);
      await machines.definirMachinesDe(karim, {id}, acteur: acteur);
      expect((await c.db.select(c.db.utilisateurMachines).get()).single.supprime, isFalse, reason: 'même lien réutilisé');
    });

    test('panne puis remise en service', () async {
      final id = await machines.creer(
        const SaisieMachine(nom: 'T', type: 'Tour', ouvrierIds: {}),
        acteur: acteur,
      );
      await machines.definirEnPanne(id, true, acteur: acteur);
      expect((await machines.lister()).single.enPanne, isTrue);
      await machines.definirEnPanne(id, false, acteur: acteur);
      expect((await machines.lister()).single.enPanne, isFalse);
    });

    test('jamais utilisée → supprimée ; déjà affectée → archivée puis réactivable', () async {
      final a = await machines.creer(
        const SaisieMachine(nom: 'A', type: 'Tour', ouvrierIds: {}),
        acteur: acteur,
      );
      expect(await machines.retirer(a, acteur: acteur), ResultatRetraitMachine.supprimee);
      expect(await machines.lister(inclureArchives: true), isEmpty);

      final db = await baseDeTest(serveur: false); // sans clés étrangères : affectation minimale
      final m2 = MachinesRepository(db, HistoriqueRepository(db));
      final b = await m2.creer(
        const SaisieMachine(nom: 'B', type: 'Tour', ouvrierIds: {}),
        acteur: acteur,
      );
      await db.customStatement(
        "INSERT INTO affectation (id, operation_id, machine_id, quantite, rang_file, created_at, updated_at) VALUES ('af', 'op', ?, 5, 1, '2026-12-11T09:00:00.000Z', '2026-12-11T09:00:00.000Z')",
        [b],
      );
      expect(await m2.retirer(b, acteur: acteur), ResultatRetraitMachine.archivee);
      expect(await m2.lister(), isEmpty);
      expect((await m2.lister(inclureArchives: true)).single.machine.actif, isFalse);
      await m2.reactiver(b, acteur: acteur);
      expect((await m2.lister()).single.machine.nom, 'B');
      await db.close();
    });
  });

  group('Clients', () {
    late Contexte c;
    late ClientsRepository clients;

    setUp(() async {
      c = await Contexte.creer();
      clients = ClientsRepository(c.db, c.historique, horloge: c.horloge);
    });
    tearDown(() => c.db.close());

    test('normalisation : casse, espaces, accents', () {
      expect(ClientsRepository.normaliser('  SARL   Méca-Blida '), 'sarl meca-blida');
    });

    test('création avec contacts ; infos fiscales facultatives', () async {
      await clients.creer(
        const SaisieClient(
          societe: 'Sonatrach DP',
          telephone: '025 00 00 00',
          contacts: [SaisieContact(nom: 'M. Benali', telephone: '0550')],
        ),
        acteur: acteur,
      );
      final d = (await clients.lister()).single;
      expect(d.client.nif, isNull);
      expect(d.contacts.single.nom, 'M. Benali');
      expect(d.nombreCommandes, 0);
    });

    test('doublon détecté malgré la casse et les accents', () async {
      final id = await clients.creer(const SaisieClient(societe: 'Méca Blida'), acteur: acteur);
      await expectLater(
        clients.creer(const SaisieClient(societe: 'MECA  blida'), acteur: acteur),
        throwsA(isA<ClientException>().having((e) => e.erreur, 'erreur', ErreurClient.doublon).having((e) => e.doublonId, 'id', id)),
      );
      // Modifier le même client avec son propre nom n'est pas un doublon.
      await clients.modifier(
        id,
        const SaisieClient(societe: 'Méca Blida', nif: '123'),
        acteur: acteur,
      );
    });

    test('contacts : modifier, retirer, ajouter', () async {
      final id = await clients.creer(
        const SaisieClient(
          societe: 'X',
          contacts: [
            SaisieContact(nom: 'A'),
            SaisieContact(nom: 'B'),
          ],
        ),
        acteur: acteur,
      );
      final avant = (await clients.lister()).single.contacts;
      final a = avant.firstWhere((k) => k.nom == 'A');
      await clients.modifier(
        id,
        SaisieClient(
          societe: 'X',
          contacts: [
            SaisieContact(id: a.id, nom: 'A2'),
            const SaisieContact(nom: 'C'),
          ],
        ),
        acteur: acteur,
      );
      expect((await clients.lister()).single.contacts.map((k) => k.nom), ['A2', 'C']);
    });

    test('recherche par société, téléphone ou NIF', () async {
      await clients.creer(
        const SaisieClient(societe: 'Alpha', telephone: '0555 12'),
        acteur: acteur,
      );
      await clients.creer(
        const SaisieClient(societe: 'Beta', nif: '00099'),
        acteur: acteur,
      );
      expect((await clients.lister(filtre: 'alp')).map((d) => d.client.societe), ['Alpha']);
      expect((await clients.lister(filtre: '0555')).map((d) => d.client.societe), ['Alpha']);
      expect((await clients.lister(filtre: '099')).map((d) => d.client.societe), ['Beta']);
    });

    test('fusion : les commandes et contacts passent au client gardé', () async {
      final db = await baseDeTest(serveur: false);
      final repo = ClientsRepository(db, HistoriqueRepository(db));
      final x = await repo.creer(
        const SaisieClient(
          societe: 'SARL X',
          contacts: [SaisieContact(nom: 'K')],
        ),
        acteur: acteur,
      );
      final y = await repo.creer(const SaisieClient(societe: 'X'), acteur: acteur);
      await db.customStatement(
        "INSERT INTO commande (id, client_id, date_commande, delai, created_at, updated_at) VALUES ('cmd', ?, '2026-12-11T09:00:00.000Z', '2026-12-20T09:00:00.000Z', '2026-12-11T09:00:00.000Z', '2026-12-11T09:00:00.000Z')",
        [y],
      );
      await repo.fusionner(sourceId: y, cibleId: x, acteur: acteur);
      final liste = await repo.lister(inclureArchives: true);
      expect(liste.map((d) => d.client.societe), ['SARL X'], reason: 'le client fusionné disparaît des listes');
      expect(liste.single.nombreCommandes, 1);
      final source = await (db.select(db.clients)..where((t) => t.id.equals(y))).getSingle();
      expect(source.fusionneDans, x);
      await expectLater(repo.fusionner(sourceId: x, cibleId: x, acteur: acteur), throwsA(isA<ClientException>()));
      // Un client avec commande est archivé, pas supprimé.
      expect(await repo.retirer(x, acteur: acteur), ResultatRetraitClient.archive);
      await db.close();
    });

    test('sans document → supprimé', () async {
      final id = await clients.creer(const SaisieClient(societe: 'Vide'), acteur: acteur);
      expect(await clients.retirer(id, acteur: acteur), ResultatRetraitClient.supprime);
      expect(await clients.lister(inclureArchives: true), isEmpty);
    });
  });

  group('Étapes et motifs', () {
    late Contexte c;
    late ListesRepository listes;

    setUp(() async {
      c = await Contexte.creer();
      listes = ListesRepository(c.db, c.historique, horloge: c.horloge);
    });
    tearDown(() => c.db.close());

    Future<Etape> etape(String code) async => (await listes.etapes()).firstWhere((e) => e.code == code);
    Matcher err(ErreurListe e) => throwsA(isA<ListeException>().having((x) => x.erreur, 'erreur', e));

    test('9 étapes dans l’ordre du cahier des charges', () async {
      expect((await listes.etapes()).map((e) => e.code), [
        'commande',
        'ingenieur',
        'achats',
        'fabrication',
        'controle',
        'tarification',
        'livraison',
        'paiement',
        'archive',
      ]);
    });

    test('renommer puis revenir au nom traduit', () async {
      final e = await etape('ingenieur');
      await listes.renommerEtape(e.id, 'Bureau des méthodes', acteur: acteur);
      expect((await etape('ingenieur')).nom, 'Bureau des méthodes');
      await listes.renommerEtape(e.id, '  ', acteur: acteur);
      expect((await etape('ingenieur')).nom, isNull);
    });

    test('Commande, Fabrication, Contrôle : ni masquées ni facultatives', () async {
      for (final code in ['commande', 'fabrication', 'controle']) {
        final e = await etape(code);
        await expectLater(listes.definirVisible(e.id, false, acteur: acteur), err(ErreurListe.etapeVerrouillee));
        await expectLater(listes.definirObligatoire(e.id, false, acteur: acteur), err(ErreurListe.etapeVerrouillee));
      }
      final t = await etape('tarification');
      await listes.definirVisible(t.id, false, acteur: acteur);
      final apres = await etape('tarification');
      expect(apres.visible, isFalse);
      expect(apres.obligatoire, isFalse, reason: 'une étape non utilisée ne peut être obligatoire');
    });

    test('ordre : Commande première, Archive dernière, Fabrication avant Contrôle', () async {
      await listes.deplacerEtape((await etape('tarification')).id, -1, acteur: acteur); // avant Contrôle
      await listes.deplacerEtape((await etape('tarification')).id, -1, acteur: acteur); // avant Fabrication
      expect((await listes.etapes()).map((e) => e.code).take(5), ['commande', 'ingenieur', 'achats', 'tarification', 'fabrication']);
      expect((await listes.etapes()).map((e) => e.ordre), [1, 2, 3, 4, 5, 6, 7, 8, 9]);
      await expectLater(listes.deplacerEtape((await etape('ingenieur')).id, -1, acteur: acteur), err(ErreurListe.ordreInterdit));
      await expectLater(listes.deplacerEtape((await etape('paiement')).id, 1, acteur: acteur), err(ErreurListe.ordreInterdit));
      await expectLater(listes.deplacerEtape((await etape('controle')).id, -1, acteur: acteur), err(ErreurListe.ordreInterdit));
    });

    test('motifs : ajout en fin de liste, doublon refusé, renommage, désactivation, ordre', () async {
      final avant = await listes.motifs(TypeMotif.pause);
      expect(avant.map((m) => m.code), ['panne', 'manque_matiere', 'reglage', 'attente_controle', 'pause', 'coupure', 'attente_ingenieur']);
      final id = await listes.ajouterMotif(TypeMotif.pause, 'Changement d’outil', acteur: acteur);
      expect((await listes.motifs(TypeMotif.pause)).last.id, id);
      await expectLater(listes.ajouterMotif(TypeMotif.pause, ' changement d’OUTIL ', acteur: acteur), err(ErreurListe.doublon));
      await expectLater(listes.ajouterMotif(TypeMotif.pause, ' ', acteur: acteur), err(ErreurListe.libelleVide));
      // Le même libellé dans une autre liste est permis.
      await listes.ajouterMotif(TypeMotif.annulation, 'Changement d’outil', acteur: acteur);

      await listes.deplacerMotif(id, -1, acteur: acteur);
      final l2 = await listes.motifs(TypeMotif.pause);
      expect(l2[l2.length - 2].id, id);

      final panne = avant.first;
      await listes.renommerMotif(panne.id, 'Panne machine', acteur: acteur);
      await listes.renommerMotif(panne.id, '', acteur: acteur); // retour au libellé traduit
      expect((await listes.motifs(TypeMotif.pause)).first.libelle, isNull);
      await expectLater(listes.renommerMotif(id, '', acteur: acteur), err(ErreurListe.libelleVide));

      await listes.definirMotifActif(panne.id, false, acteur: acteur);
      expect((await listes.motifs(TypeMotif.pause, inclureInactifs: false)).map((m) => m.id), isNot(contains(panne.id)));
    });
  });
}
