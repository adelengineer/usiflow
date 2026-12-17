import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/licence/licence.dart';
import 'package:usiflow/core/licence/licence_service.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';

import '../helpers.dart';

/// Paire de clés de TEST, tirée à chaque exécution (la vraie clé privée n'est jamais dans le dépôt).
Future<(List<int>, String)> paireDeTest() async {
  final graine = List<int>.generate(32, (i) => (i * 37 + 11) % 256);
  final paire = await Ed25519().newKeyPairFromSeed(graine);
  final pub = await paire.extractPublicKey();
  return (graine, base64Url.encode(pub.bytes));
}

void main() {
  const code = 'ABCD-1234-EF56-7890';
  final licence = Licence(codeMachine: code, societe: 'Atelier Test', fin: DateTime(2027, 12, 31), emise: DateTime(2026, 12, 12));

  group('Signature', () {
    test('une clé signée se vérifie et rend le contenu', () async {
      final (graine, pub) = await paireDeTest();
      final cle = await CodecLicence.signer(licence, graine);
      expect(cle, startsWith('USF1.'));
      final l = await CodecLicence.verifier(cle, codeMachine: 'abcd1234ef567890', clePublique: pub);
      expect(l.societe, 'Atelier Test');
      expect(l.fin, DateTime(2027, 12, 31));
    });

    test('espaces et retours à la ligne collés avec la clé sont ignorés', () async {
      final (graine, pub) = await paireDeTest();
      final cle = await CodecLicence.signer(licence, graine);
      final coupee = '  ${cle.substring(0, 20)}\n${cle.substring(20)} \n';
      expect((await CodecLicence.verifier(coupee, codeMachine: code, clePublique: pub)).societe, 'Atelier Test');
    });

    test('autre machine → refusée', () async {
      final (graine, pub) = await paireDeTest();
      final cle = await CodecLicence.signer(licence, graine);
      expect(
        () => CodecLicence.verifier(cle, codeMachine: 'FFFF-FFFF-FFFF-FFFF', clePublique: pub),
        throwsA(isA<LicenceException>().having((e) => e.erreur, 'erreur', ErreurLicence.autreMachine)),
      );
    });

    test('contenu modifié (date prolongée) → signature refusée', () async {
      final (graine, pub) = await paireDeTest();
      final cle = await CodecLicence.signer(licence, graine);
      final m = cle.split('.');
      final j = jsonDecode(utf8.decode(base64Url.decode(m[1]))) as Map<String, Object?>;
      j['e'] = '2099-12-31';
      final falsifiee = '${m[0]}.${base64Url.encode(utf8.encode(jsonEncode(j)))}.${m[2]}';
      expect(
        () => CodecLicence.verifier(falsifiee, codeMachine: code, clePublique: pub),
        throwsA(isA<LicenceException>().having((e) => e.erreur, 'erreur', ErreurLicence.signature)),
      );
    });

    test('clé signée par une autre clé privée → refusée par la clé publique intégrée', () async {
      final (graine, _) = await paireDeTest();
      final cle = await CodecLicence.signer(licence, graine);
      expect(
        () => CodecLicence.verifier(cle, codeMachine: code),
        throwsA(isA<LicenceException>().having((e) => e.erreur, 'erreur', ErreurLicence.signature)),
      );
    });

    test('texte quelconque → format', () async {
      for (final t in ['', 'bonjour', 'USF1.abc', 'XXX.a.b', 'USF1.%%%.%%%']) {
        expect(
          () => CodecLicence.verifier(t, codeMachine: code),
          throwsA(isA<LicenceException>().having((e) => e.erreur, 'erreur', ErreurLicence.format)),
          reason: t,
        );
      }
    });
  });

  group('États', () {
    final debut = DateTime(2026, 12, 1, 10);

    test('essai : 30 jours puis expirée (lecture seule)', () {
      expect(EtatLicence.calculer(maintenant: debut, premierDemarrage: debut).joursRestants, 30);
      final j29 = EtatLicence.calculer(maintenant: DateTime(2026, 12, 30, 8), premierDemarrage: debut);
      expect((j29.statut, j29.joursRestants, j29.lectureSeule), (StatutLicence.essai, 1, false));
      final j30 = EtatLicence.calculer(maintenant: DateTime(2026, 12, 31, 8), premierDemarrage: debut);
      expect((j30.statut, j30.lectureSeule), (StatutLicence.expiree, true));
    });

    EtatLicence avec(DateTime m) => EtatLicence.calculer(maintenant: m, premierDemarrage: debut, licence: licence);

    test('licence : active, alerte à J-30, dernier jour, grâce 7 jours, puis lecture seule', () {
      expect(avec(DateTime(2027, 6, 1)).statut, StatutLicence.active);
      expect(avec(DateTime(2027, 11, 30)).statut, StatutLicence.active); // 31 jours avant
      expect(avec(DateTime(2027, 12, 1)).statut, StatutLicence.alerte); // J-30
      final dernier = avec(DateTime(2027, 12, 31, 23));
      expect((dernier.statut, dernier.joursRestants), (StatutLicence.alerte, 0));
      expect(avec(DateTime(2028, 1, 1)).statut, StatutLicence.grace);
      final g7 = avec(DateTime(2028, 1, 7));
      expect((g7.statut, g7.lectureSeule), (StatutLicence.grace, false));
      final fin = avec(DateTime(2028, 1, 8));
      expect((fin.statut, fin.lectureSeule), (StatutLicence.expiree, true));
    });

    test('horloge reculée de plus de 24 h : la dernière date vue est utilisée', () {
      final e = EtatLicence.calculer(
        maintenant: DateTime(2027, 1, 1),
        premierDemarrage: debut,
        derniereDateVue: DateTime(2028, 2, 1),
        licence: licence,
      );
      expect((e.horlogeReculee, e.statut), (true, StatutLicence.expiree));
      final petit = EtatLicence.calculer(
        maintenant: DateTime(2027, 1, 1, 0),
        premierDemarrage: debut,
        derniereDateVue: DateTime(2027, 1, 1, 20),
        licence: licence,
      );
      expect(petit.horlogeReculee, isFalse); // changement d'heure / fuseau toléré
    });
  });

  test('code machine : 16 caractères en 4 groupes, stable', () {
    final a = CodeMachine.depuisIdentifiant('1b2c3d4e-0000-1111-2222-333344445555');
    expect(a, matches(RegExp(r'^[0-9A-F]{4}(-[0-9A-F]{4}){3}$')));
    expect(CodeMachine.depuisIdentifiant(' 1B2C3D4E-0000-1111-2222-333344445555 '), a);
    expect(CodeMachine.depuisIdentifiant('autre'), isNot(a));
  });

  group('Service (Serveur)', () {
    late Directory dossier;
    setUp(() async => dossier = await Directory.systemTemp.createTemp('usiflow-licence'));
    tearDown(() async => dossier.delete(recursive: true));

    test('essai au premier démarrage, installation, état publié pour les postes, clé abîmée → essai', () async {
      final db = await baseDeTest();
      final horloge = HorlogeFixe(DateTime(2026, 12, 12, 9));
      final params = ParametresRepository(db, horloge: horloge);
      final (graine, pub) = await paireDeTest();
      final service = LicenceService(parametres: params, dossierDonnees: dossier, horloge: horloge, clePublique: pub);

      expect((await service.etat()).statut, StatutLicence.essai);
      expect(etatDepuisJson(await params.lire<Object>(LicenceService.cleEtat))?.statut, StatutLicence.essai);

      final codeServeur = await service.codeMachine();
      expect(await service.codeMachine(), codeServeur);
      final cle = await CodecLicence.signer(
        Licence(codeMachine: codeServeur, societe: 'SARL Test', fin: DateTime(2027, 12, 11), emise: DateTime(2026, 12, 12)),
        graine,
      );

      await expectLater(service.installer('n\'importe quoi'), throwsA(isA<LicenceException>()));
      final l = await service.installer(cle);
      expect(l.societe, 'SARL Test');
      final e = await service.etat();
      expect(e.statut, StatutLicence.active);
      final publie = etatDepuisJson(await params.lire<Object>(LicenceService.cleEtat))!;
      expect((publie.statut, publie.licence?.societe, publie.licence?.fin), (StatutLicence.active, 'SARL Test', DateTime(2027, 12, 11)));

      // Mode éditeur absent tant que le fichier privé n'est pas là.
      expect(await service.estEditeur(), isFalse);
      await File('${dossier.path}/${LicenceService.fichierEditeur}').writeAsString(base64Url.encode(graine));
      expect(await service.estEditeur(), isTrue);
      final generee = await service.generer(codeMachine: codeServeur.toLowerCase(), societe: 'Autre', fin: DateTime(2028, 1, 1));
      expect((await CodecLicence.verifier(generee, codeMachine: codeServeur, clePublique: pub)).fin, DateTime(2028, 1, 1));

      // Clé enregistrée abîmée → retour à l'essai (fin de l'essai calculée depuis le premier démarrage).
      await params.ecrire(LicenceService.cleLicence, 'USF1.abc.def');
      horloge.valeur = DateTime(2027, 2, 1);
      expect((await service.etat()).statut, StatutLicence.expiree);
      await db.close();
    });

    test('X1 : base venue d\'un autre PC — licence gardée 7 jours, demande de transfert, puis nouvelle clé', () async {
      final db = await baseDeTest();
      final horloge = HorlogeFixe(DateTime(2026, 12, 12, 9));
      final params = ParametresRepository(db, horloge: horloge);
      final (graine, pub) = await paireDeTest();
      final service = LicenceService(parametres: params, dossierDonnees: dossier, horloge: horloge, clePublique: pub);
      await service.etat(); // premier démarrage : l'essai commence
      // La base restaurée contient la clé de l'ANCIEN PC.
      final ancienne = await CodecLicence.signer(
        Licence(codeMachine: 'AAAA-BBBB-CCCC-DDDD', societe: 'SARL Test', fin: DateTime(2027, 12, 11), emise: DateTime(2026, 1, 1)),
        graine,
      );
      await params.ecrire(LicenceService.cleLicence, ancienne);
      horloge.valeur = DateTime(2027, 3, 1, 9); // essai fini depuis longtemps
      var e = await service.etat();
      expect((e.statut, e.transfertJours, e.licence?.societe), (StatutLicence.active, 7, 'SARL Test'));
      final demande = (await service.demandeTransfert())!;
      expect(demande, contains('AAAA-BBBB-CCCC-DDDD'));
      expect(demande, contains(await service.codeMachine()));
      expect(demande, contains('2027-12-11'));
      expect(etatDepuisJson(await params.lire<Object>(LicenceService.cleEtat))?.transfertJours, 7);

      horloge.valeur = DateTime(2027, 3, 6, 9);
      expect((await service.etat()).transfertJours, 2);
      horloge.valeur = DateTime(2027, 3, 8, 9);
      e = await service.etat();
      expect((e.statut, e.transfertJours), (StatutLicence.expiree, null), reason: 'plus de 7 jours : lecture seule');

      // L'éditeur envoie une clé pour le nouveau code, même fin.
      final nouvelle = await CodecLicence.signer(
        Licence(codeMachine: await service.codeMachine(), societe: 'SARL Test', fin: DateTime(2027, 12, 11), emise: DateTime(2027, 3, 8)),
        graine,
      );
      await service.installer(nouvelle);
      e = await service.etat();
      expect((e.statut, e.transfertJours), (StatutLicence.active, null));
      await db.close();
    });
  });
}
