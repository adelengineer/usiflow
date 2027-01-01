import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/envoi.dart';
import 'package:usiflow/network/serveur_local.dart';
import 'package:usiflow/network/synchronisation.dart';

import '../helpers.dart';

void main() {
  group('LecteurRevisions (pagination)', () {
    test('aucune ligne perdue quand une table dépasse la limite', () async {
      final db = await baseDeTest();
      await db.batch((b) {
        for (var i = 0; i < 25; i++) {
          b.insert(db.machines, MachinesCompanion.insert(nom: 'M$i', type: 'tour'));
        }
      });
      final total = (await Future.wait(tablesSynchronisees.map((t) => db.customSelect('SELECT COUNT(*) AS n FROM $t').getSingle())))
          .fold<int>(0, (a, r) => a + r.read<int>('n'));
      final lecteur = LecteurRevisions(db);
      var depuis = 0;
      final vus = <String>{};
      var pages = 0;
      while (true) {
        final p = await lecteur.page(depuis: depuis, tables: tablesSynchronisees, limite: 4);
        for (final l in p.tables.values.expand((x) => x)) {
          expect(vus.add(l['id'] as String), isTrue, reason: 'pas de doublon');
        }
        depuis = p.jusqua;
        pages++;
        if (p.complet) break;
        expect(pages, lessThan(100));
      }
      expect(vus.length, total);
      await db.close();
    });

    test('masquage de colonnes (hash du mot de passe jamais envoyé au téléphone)', () async {
      final c = await Contexte.creer();
      await c.creerAdmin();
      final p = await LecteurRevisions(c.db).page(
        depuis: 0,
        tables: tablesReferenceTelephone,
        limite: 500,
        masquer: const {
          'utilisateur': {'mot_de_passe_hash', 'identifiant'},
        },
      );
      final u = p.tables['utilisateur']!.single;
      expect(u.containsKey('mot_de_passe_hash'), isFalse);
      expect(u['pin_hash'], isNotNull);
      expect(p.tables.keys, isNot(contains('client')));
      await c.db.close();
    });
  });

  group('Serveur ↔ appareil (HTTP réel sur la boucle locale)', () {
    late Contexte serveur;
    late ServeurLocal http;
    late GestionAppairage appairage;
    late int port;

    setUp(() async {
      serveur = await Contexte.creer();
      await serveur.creerAdmin();
      await serveur.creerOuvrier('Karim', pin: '1111');
      final parametres = ParametresRepository(serveur.db, horloge: serveur.horloge);
      await parametres.ecrire('nom_atelier', 'Atelier Blida');
      appairage = GestionAppairage(horloge: const HorlogeSysteme());
      http = ServeurLocal(
        db: serveur.db,
        appareils: AppareilsRepository(serveur.db, serveur.historique),
        parametres: parametres,
        appairage: appairage,
        appareilServeurId: 'srv',
        versionApp: '0.1.0',
      );
      await http.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4);
      port = http.port!;
    });

    tearDown(() async {
      await http.arreter();
      await serveur.db.close();
    });

    Future<String> appairer(ClientServeur client, String appareilId, String type, AppDatabase db) => client.appairer(
      code: appairage.generer().code,
      appareilId: appareilId,
      type: type,
      nom: 'Appareil $appareilId',
      versionSchema: db.schemaVersion,
      versionApp: '0.1.0',
    );

    test('info : nom de l’atelier et versions', () async {
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      final info = await client.info();
      expect(info.nomAtelier, 'Atelier Blida');
      expect(info.versionSchema, serveur.db.schemaVersion);
      client.fermer();
    });

    test('poste client : appairage, synchro complète, puis incrémentale', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      final jeton = await appairer(client, 'poste-1', 'poste_client', db);
      final sync = ServiceSynchronisation(db: db, client: client, appareilId: 'poste-1', jeton: jeton, versionApp: '0.1.0');

      expect(await sync.synchroniser(), greaterThan(20));
      final users = await db.select(db.utilisateurs).get();
      expect(users.map((u) => u.nom), containsAll(['Adel Responsable', 'Karim']));
      expect(users.firstWhere((u) => u.nom == 'Adel Responsable').motDePasseHash, isNotNull);
      // Mêmes identifiants que sur le Serveur.
      final roleServeur = await serveur.db.select(serveur.db.roles).get();
      expect((await db.select(db.roles).get()).map((r) => r.id).toSet(), roleServeur.map((r) => r.id).toSet());

      // Rien de nouveau → rien reçu.
      expect(await sync.synchroniser(), 0);

      // Une modification sur le Serveur arrive seule.
      await serveur.creerOuvrier('Yacine', pin: '2222');
      final recus = await sync.synchroniser();
      expect(recus, greaterThanOrEqualTo(2)); // utilisateur + lien de rôle (+ historique)
      expect((await db.select(db.utilisateurs).get()).map((u) => u.nom), contains('Yacine'));
      expect(sync.etat.connexion, EtatConnexion.connecte);
      await sync.arreter();
      await db.close();
    });

    test('téléphone : reçoit les utilisateurs avec PIN mais pas les mots de passe PC', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      final jeton = await appairer(client, 'tel-1', 'telephone', db);
      final sync = ServiceSynchronisation(db: db, client: client, appareilId: 'tel-1', jeton: jeton, versionApp: '0.1.0');
      await sync.synchroniser();
      final admin = await (db.select(db.utilisateurs)..where((u) => u.nom.equals('Adel Responsable'))).getSingle();
      // R9 (v0.3.32) : le PIN n'est envoyé qu'aux ouvriers liés à une machine ; le
      // responsable sans machine n'a pas son PIN sur le téléphone.
      expect(admin.pinHash, isNull);
      expect(admin.motDePasseHash, isNull);
      expect(await db.select(db.historiques).get(), isEmpty, reason: 'historique non envoyé au téléphone');
      await sync.arreter();
      await db.close();
    });

    test('envoi : une machine créée sur un poste client arrive au Serveur avec ses ouvriers', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      final jeton = await appairer(client, 'poste-2', 'poste_client', db);
      final sync = ServiceSynchronisation(db: db, client: client, appareilId: 'poste-2', jeton: jeton, versionApp: '0.1.0');
      await sync.synchroniser();
      expect(await FileEnvoi(db).taille(), 0, reason: 'les lignes reçues ne repartent pas');

      final karim = (await (db.select(db.utilisateurs)..where((u) => u.nom.equals('Karim'))).getSingle()).id;
      final machines = MachinesRepository(db, HistoriqueRepository(db));
      final id = await machines.creer(
        SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
        acteur: const Acteur(appareilId: 'poste-2'),
      );
      expect(await FileEnvoi(db).taille(), 3); // machine + lien + historique
      expect(sync.etat.enAttente, 0);

      await sync.synchroniser();
      expect(await FileEnvoi(db).taille(), 0);
      expect(sync.etat.enAttente, 0);
      final m = await (serveur.db.select(serveur.db.machines)..where((x) => x.id.equals(id))).getSingle();
      expect(m.nom, 'Tour CN 1');
      expect(m.rev, greaterThan(0), reason: 'le Serveur donne sa propre révision');
      expect(m.appareilOrigine, 'poste-2');
      final liens = await serveur.db.select(serveur.db.utilisateurMachines).get();
      expect(liens.single.utilisateurId, karim);

      // Retour : la ligne revient avec la rev du Serveur, sans repartir.
      final local = await (db.select(db.machines)..where((x) => x.id.equals(id))).getSingle();
      expect(local.rev, m.rev);
      expect(await FileEnvoi(db).taille(), 0);
      await sync.arreter();
      await db.close();
    });

    test('envoi : le Serveur garde la version la plus récente et la renvoie', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      final jeton = await appairer(client, 'poste-3', 'poste_client', db);
      final sync = ServiceSynchronisation(db: db, client: client, appareilId: 'poste-3', jeton: jeton, versionApp: '0.1.0');
      final machinesSrv = MachinesRepository(serveur.db, serveur.historique, horloge: serveur.horloge);
      final id = await machinesSrv.creer(
        const SaisieMachine(nom: 'F1', type: 'Fraiseuse', ouvrierIds: {}),
        acteur: Acteur.systeme,
      );
      await sync.synchroniser();

      // Le poste modifie hors ligne avec une heure ANCIENNE ; le Serveur a modifié après.
      final ancienne = DateTime.utc(2026, 12, 11, 8);
      final machinesPoste = MachinesRepository(db, HistoriqueRepository(db), horloge: HorlogeFixe(ancienne));
      await machinesPoste.modifier(
        id,
        const SaisieMachine(nom: 'F1 poste', type: 'Fraiseuse', ouvrierIds: {}),
        acteur: Acteur.systeme,
      );
      serveur.horloge.avancer(const Duration(hours: 1));
      await machinesSrv.modifier(
        id,
        const SaisieMachine(nom: 'F1 serveur', type: 'Fraiseuse', ouvrierIds: {}),
        acteur: Acteur.systeme,
      );

      await sync.synchroniser();
      expect((await (serveur.db.select(serveur.db.machines)..where((x) => x.id.equals(id))).getSingle()).nom, 'F1 serveur');
      expect((await (db.select(db.machines)..where((x) => x.id.equals(id))).getSingle()).nom, 'F1 serveur');
      expect(await FileEnvoi(db).taille(), 0);
      await sync.arreter();
      await db.close();
    });

    test('envoi : une modification locale en attente n’est pas écrasée par la réception', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      final jeton = await appairer(client, 'poste-4', 'poste_client', db);
      final sync = ServiceSynchronisation(db: db, client: client, appareilId: 'poste-4', jeton: jeton, versionApp: '0.1.0');
      final machinesSrv = MachinesRepository(serveur.db, serveur.historique, horloge: serveur.horloge);
      final id = await machinesSrv.creer(
        const SaisieMachine(nom: 'T1', type: 'Tour', ouvrierIds: {}),
        acteur: Acteur.systeme,
      );
      await sync.synchroniser();
      await MachinesRepository(db, HistoriqueRepository(db), horloge: HorlogeFixe(DateTime.utc(2026, 12, 11, 12))).modifier(
        id,
        const SaisieMachine(nom: 'T1 local', type: 'Tour', ouvrierIds: {}),
        acteur: Acteur.systeme,
      );
      // Le Serveur change autre chose entre-temps : la réception ne doit pas effacer le travail local.
      await machinesSrv.definirEnPanne(id, true, acteur: Acteur.systeme);
      await ApplicateurRevisions(db)
          .appliquer((await client.tirer(depuis: 0, appareilId: 'poste-4', jeton: jeton, versionApp: '0.1.0')).page);
      expect((await (db.select(db.machines)..where((x) => x.id.equals(id))).getSingle()).nom, 'T1 local');
      await sync.synchroniser();
      expect((await (serveur.db.select(serveur.db.machines)..where((x) => x.id.equals(id))).getSingle()).nom, 'T1 local');
      await sync.arreter();
      await db.close();
    });

    test('envoi : droits par type d’appareil (rôles refusés, téléphone limité)', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      final jeton = await appairer(client, 'tel-2', 'telephone', db);
      final sync = ServiceSynchronisation(db: db, client: client, appareilId: 'tel-2', jeton: jeton, versionApp: '0.1.0');
      await sync.synchroniser();
      final karimSrv = await (serveur.db.select(serveur.db.utilisateurs)..where((u) => u.nom.equals('Karim'))).getSingle();

      // Le téléphone change la langue de Karim (permis) et tente de changer son PIN et son nom (ignorés).
      await (db.update(db.utilisateurs)..where((u) => u.id.equals(karimSrv.id))).write(
        UtilisateursCompanion(
          langue: const Value('ar'),
          nom: const Value('Pirate'),
          pinHash: const Value('faux'),
          updatedAt: Value(DateTime.utc(2030)),
        ),
      );
      // Il tente aussi une machine (table interdite au téléphone).
      await db.into(db.machines).insert(MachinesCompanion.insert(nom: 'X', type: 'Y'));
      await sync.synchroniser();

      final apres = await (serveur.db.select(serveur.db.utilisateurs)..where((u) => u.id.equals(karimSrv.id))).getSingle();
      expect(apres.langue, 'ar');
      expect(apres.nom, 'Karim');
      expect(apres.pinHash, karimSrv.pinHash);
      expect(await (serveur.db.select(serveur.db.machines)..where((m) => m.nom.equals('X'))).get(), isEmpty);
      expect(sync.etat.rejets, 1);
      expect(await FileEnvoi(db).taille(), 0, reason: 'un rejet ne bloque pas la file');
      await sync.arreter();
      await db.close();
    });

    test('envoi : un poste client ne peut pas modifier les rôles', () async {
      final r = await RecepteurEnvois(serveur.db).appliquer(
        [
          const LigneEnvoyee(seq: 1, table: 'role', donnees: {'id': 'r', 'nom': 'Pirate', 'permissions': '{}'}),
        ],
        appareilId: 'p',
        typeAppareil: 'poste_client',
      );
      expect(r.rejetees.single.raison, RaisonRejet.tableInterdite);
      final r2 = await RecepteurEnvois(serveur.db).appliquer(
        [
          const LigneEnvoyee(seq: 2, table: 'machine', donnees: {'id': 'm', 'nom; DROP TABLE x': 'a'}),
        ],
        appareilId: 'p',
        typeAppareil: 'poste_client',
      );
      // R3 (v0.3.32) : une colonne inconnue est écartée (jamais mise dans le SQL) ; la ligne,
      // privée de son nom obligatoire, est refusée par la contrainte NOT NULL.
      expect(r2.rejetees.single.raison, RaisonRejet.contrainte);
      expect(await (serveur.db.select(serveur.db.machines)..where((m) => m.id.equals('m'))).getSingleOrNull(), isNull);
    });

    test('atelier : commande créée sur un poste hors ligne puis numérotée par le Serveur ; pointage du téléphone', () async {
      // Poste client : commande provisoire.
      final poste = await baseDeTest(serveur: false);
      final clientP = ClientServeur(hote: '127.0.0.1', port: port);
      final jetonP = await appairer(clientP, 'poste-9', 'poste_client', poste);
      final syncP = ServiceSynchronisation(db: poste, client: clientP, appareilId: 'poste-9', jeton: jetonP, versionApp: '0.1.0');
      await syncP.synchroniser();
      final histP = HistoriqueRepository(poste);
      final clientId = await ClientsRepository(poste, histP).creer(
        const SaisieClient(societe: 'Cosider'),
        acteur: const Acteur(appareilId: 'poste-9'),
      );
      final cmdId = await CommandesRepository(poste, histP).creer(
        SaisieCommande(
          clientId: clientId,
          delai: DateTime.utc(2027, 1, 10),
          matiereClient: true,
          lignes: const [SaisieLigne(designation: 'Bride', quantite: 4)],
        ),
        acteur: const Acteur(appareilId: 'poste-9'),
        surServeur: false,
      );
      expect((await (poste.select(poste.commandes)..where((c) => c.id.equals(cmdId))).getSingle()).numero, isNull);
      await syncP.synchroniser();
      expect((await (serveur.db.select(serveur.db.commandes)..where((c) => c.id.equals(cmdId))).getSingle()).numero, 'CMD-${DateTime.now().year}-00001');
      await syncP.synchroniser(); // le numéro définitif revient au poste
      final pieceLocale = (await poste.select(poste.pieces).get()).single;
      expect(pieceLocale.numero, 'CMD-${DateTime.now().year}-00001-01');

      // Le Serveur fait avancer la pièce jusqu'en Fabrication et l'affecte à Karim.
      final s = serveur;
      final flux = FluxRepository(s.db, s.historique, horloge: s.horloge);
      final atelier = AtelierRepository(s.db, s.historique, flux, horloge: s.horloge);
      final karim = (await (s.db.select(s.db.utilisateurs)..where((u) => u.nom.equals('Karim'))).getSingle()).id;
      final tour = await MachinesRepository(s.db, s.historique).creer(
        SaisieMachine(nom: 'T1', type: 'Tour', ouvrierIds: {karim}),
        acteur: Acteur.systeme,
      );
      await flux.avancer(pieceLocale.id, acteur: Acteur.systeme);
      await flux.avancer(pieceLocale.id, acteur: Acteur.systeme);
      final af = await atelier.affecter(pieceId: pieceLocale.id, machineId: tour, ouvrierId: karim, acteur: Acteur.systeme);

      // Téléphone : reçoit le travail (sans le prix), pointe Début puis Fin hors ligne, puis synchronise.
      final tel = await baseDeTest(serveur: false);
      final clientT = ClientServeur(hote: '127.0.0.1', port: port);
      final jetonT = await appairer(clientT, 'tel-9', 'telephone', tel);
      final syncT = ServiceSynchronisation(db: tel, client: clientT, appareilId: 'tel-9', jeton: jetonT, versionApp: '0.1.0');
      await syncT.synchroniser();
      final histT = HistoriqueRepository(tel);
      final fluxT = FluxRepository(tel, histT);
      final atelierT = AtelierRepository(tel, histT, fluxT);
      final travaux = await atelierT.surveillerTravauxOuvrier(karim).first;
      expect(travaux.single.affectation.id, af);
      expect(await tel.select(tel.clients).get(), isEmpty, reason: 'pas de clients sur le téléphone');
      final acteurT = Acteur(utilisateurId: karim, appareilId: 'tel-9');
      await atelierT.debut(af, acteur: acteurT);
      await atelierT.fin(af, quantite: 4, acteur: acteurT);
      await syncT.synchroniser();
      final pieceSrv = await flux.piece(pieceLocale.id);
      expect(pieceSrv.etapeActuelle, 'controle');
      expect(pieceSrv.quantiteFaite, 4);
      expect((await s.db.select(s.db.pointages).get()).length, 2);
      expect(syncT.etat.rejets, 0);

      // v9 : FIN appuyé par erreur sur le téléphone, puis problème signalé → le Serveur suit.
      await atelierT.annulerFin(af, acteur: acteurT);
      await atelierT.signalerProbleme(af, texte: 'Cote 12 illisible', acteur: acteurT);
      await syncT.synchroniser();
      expect(syncT.etat.rejets, 0);
      expect((await flux.piece(pieceLocale.id)).etapeActuelle, 'fabrication');
      final finSrv = (await s.db.select(s.db.pointages).get()).where((p) => p.type == 'fin').single;
      expect(finSrv.supprime, isTrue, reason: 'pointage annulé, jamais effacé');
      expect((await s.db.select(s.db.notificationsAtelier).get()).map((n) => n.texte), contains('Cote 12 illisible'));
      await syncP.arreter();
      await syncT.arreter();
      await poste.close();
      await tel.close();
    });

    test('code invalide, puis code à usage unique', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      Future<String> essai(String code) =>
          client.appairer(code: code, appareilId: 'x', type: 'telephone', nom: 'X', versionSchema: db.schemaVersion, versionApp: '0.1.0');
      await expectLater(essai('000000'), throwsA(isA<ReseauException>().having((e) => e.erreur, 'erreur', ErreurReseau.codeInvalide)));
      final code = appairage.generer().code;
      expect(await essai(code), isNotEmpty);
      await expectLater(essai(code), throwsA(isA<ReseauException>().having((e) => e.erreur, 'erreur', ErreurReseau.codeInvalide)));
      client.fermer();
      await db.close();
    });

    test('version de schéma différente refusée', () async {
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      await expectLater(
        client.appairer(code: appairage.generer().code, appareilId: 'x', type: 'telephone', nom: 'X', versionSchema: 999, versionApp: '9'),
        throwsA(isA<ReseauException>().having((e) => e.erreur, 'erreur', ErreurReseau.versionIncompatible)),
      );
      client.fermer();
    });

    test('appareil désactivé (téléphone perdu) : plus de synchronisation', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      final jeton = await appairer(client, 'perdu', 'telephone', db);
      await AppareilsRepository(serveur.db, serveur.historique).definirActif('perdu', false, acteur: Acteur.systeme);
      final sync = ServiceSynchronisation(db: db, client: client, appareilId: 'perdu', jeton: jeton, versionApp: '0.1.0');
      await expectLater(sync.synchroniser(), throwsA(isA<ReseauException>()));
      expect(sync.etat.connexion, EtatConnexion.refuse);
      await sync.arreter();
      await db.close();
    });

    test('mauvais jeton refusé', () async {
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      await expectLater(
        client.tirer(depuis: 0, appareilId: 'inconnu', jeton: 'faux', versionApp: '0.1.0'),
        throwsA(isA<ReseauException>().having((e) => e.erreur, 'erreur', ErreurReseau.nonAutorise)),
      );
      client.fermer();
    });

    test('Serveur éteint → hors ligne, sans exception', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      final jeton = await appairer(client, 'p', 'poste_client', db);
      await http.arreter();
      final sync = ServiceSynchronisation(db: db, client: client, appareilId: 'p', jeton: jeton, versionApp: '0.1.0');
      expect(await sync.synchroniser(), 0);
      expect(sync.etat.connexion, EtatConnexion.horsLigne);
      await sync.arreter();
      await db.close();
    });
  });
}
