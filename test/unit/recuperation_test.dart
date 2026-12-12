import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/domain/services/auth_service.dart';
import 'package:usiflow/domain/services/recuperation_service.dart';

import '../helpers.dart';

void main() {
  late Contexte c;
  late Directory dossier;
  late RecuperationService r;
  setUp(() async {
    c = await Contexte.creer();
    dossier = await Directory.systemTemp.createTemp('usiflow-recup');
    r = RecuperationService(
      dossier: dossier,
      db: c.db,
      utilisateurs: c.utilisateurs,
      historique: c.historique,
      hachage: const Hachage.rapide(),
      horloge: c.horloge,
    );
  });
  tearDown(() async {
    await c.db.close();
    await dossier.delete(recursive: true);
  });

  String codeDuFichier() => RegExp(r'^\d{8}$', multiLine: true).firstMatch(r.fichier.readAsStringSync())!.group(0)!;

  test('mot de passe oublié : code du fichier → nouveau mot de passe, verrou levé, fichier supprimé', () async {
    final admin = await c.creerAdmin();
    for (var i = 0; i < 5; i++) {
      await c.auth.connexionMotDePasse('admin', 'faux');
    }
    expect(await c.auth.connexionMotDePasse('admin', 'secret123'), isA<CompteVerrouille>());

    await r.genererCode();
    expect(() => r.reinitialiser(admin, 'nouveau1'), throwsA(isA<RecuperationException>()));
    expect(() => r.verifierCode('00000000x'), throwsA(isA<RecuperationException>()));
    final admins = await r.verifierCode(codeDuFichier());
    expect(admins.map((u) => u.id), [admin]);
    await expectLater(() => r.reinitialiser(admin, '123'),
        throwsA(isA<RecuperationException>().having((e) => e.erreur, 'erreur', ErreurRecuperation.motDePasseCourt)));
    await r.reinitialiser(admin, 'nouveau1');

    expect(r.fichier.existsSync(), isFalse);
    expect(await c.auth.connexionMotDePasse('admin', 'nouveau1'), isA<ConnexionReussie>());
    final h = await (c.db.select(c.db.historiques)..where((e) => e.entiteId.equals(admin))).get();
    expect(h.map((e) => e.action), contains('recuperation_mot_de_passe'));
  });

  test('code expiré, ou annulé après 5 erreurs', () async {
    await c.creerAdmin();
    await r.genererCode();
    c.horloge.avancer(RecuperationService.validite + const Duration(seconds: 1));
    await expectLater(() => r.verifierCode(codeDuFichier()),
        throwsA(isA<RecuperationException>().having((e) => e.erreur, 'erreur', ErreurRecuperation.codeExpire)));

    await r.genererCode();
    final bon = codeDuFichier();
    final faux = bon == '11111111' ? '22222222' : '11111111';
    for (var i = 0; i < RecuperationService.essaisMax - 1; i++) {
      await expectLater(() => r.verifierCode(faux), throwsA(isA<RecuperationException>()));
    }
    await expectLater(() => r.verifierCode(faux),
        throwsA(isA<RecuperationException>().having((e) => e.erreur, 'erreur', ErreurRecuperation.tropDEssais)));
    await expectLater(() => r.verifierCode(bon), throwsA(isA<RecuperationException>()));
  });
}
