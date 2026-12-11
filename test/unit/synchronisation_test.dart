import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/client_serveur.dart';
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
        masquer: const {'utilisateur': {'mot_de_passe_hash', 'identifiant'}},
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
      expect(admin.pinHash, isNotNull);
      expect(admin.motDePasseHash, isNull);
      expect(await db.select(db.historiques).get(), isEmpty, reason: 'historique non envoyé au téléphone');
      await sync.arreter();
      await db.close();
    });

    test('code invalide, puis code à usage unique', () async {
      final db = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: port);
      Future<String> essai(String code) => client.appairer(
          code: code, appareilId: 'x', type: 'telephone', nom: 'X', versionSchema: db.schemaVersion, versionApp: '0.1.0');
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
