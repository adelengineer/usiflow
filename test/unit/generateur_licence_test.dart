import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/licence/editeur.dart';
import 'package:usiflow/core/licence/licence.dart';

import 'licence_test.dart' show paireDeTest;

void main() {
  test('nouvelle paire : la graine signe, la clé publique vérifie', () async {
    final p = await OutilEditeur.nouvellePaire();
    final graine = OutilEditeur.lireGraine('${p.graine}\r\n')!;
    expect(graine, hasLength(32));
    expect(await OutilEditeur.correspondAuProgramme(graine, clePublique: p.clePublique), isTrue);
    final cle = await OutilEditeur.generer(
      graine: graine,
      codeMachine: 'ab12cd34ef56a7b8',
      societe: ' Atelier Benali ',
      fin: DateTime(2027, 12, 19),
      aujourdhui: DateTime(2026, 12, 20),
      clePublique: p.clePublique,
    );
    final l = await CodecLicence.verifier(cle, codeMachine: 'AB12-CD34-EF56-A7B8', clePublique: p.clePublique);
    expect(l.societe, 'Atelier Benali');
    expect(l.fin, DateTime(2027, 12, 19));
    expect(l.emise, DateTime(2026, 12, 20));
  });

  test('une clé éditeur qui ne correspond pas au programme est détectée (licences refusées chez le client)', () async {
    final (graine, _) = await paireDeTest();
    expect(await OutilEditeur.correspondAuProgramme(graine), isFalse);
    expect(
      () => OutilEditeur.generer(
        graine: graine,
        codeMachine: 'AB12CD34EF56A7B8',
        societe: 'X',
        fin: DateTime(2027),
        aujourdhui: DateTime(2026),
      ),
      throwsA(isA<LicenceException>()),
    );
    expect(OutilEditeur.lireGraine('pas une clé'), isNull);
    expect(OutilEditeur.lireGraine(base64Url.encode(List.filled(16, 1))), isNull);
  });

  test('clé .lic enregistrée avec le Bloc-notes (BOM, retour à la ligne) acceptée', () async {
    final (graine, pub) = await paireDeTest();
    final cle = await OutilEditeur.generer(
      graine: graine,
      codeMachine: 'AB12CD34EF56A7B8',
      societe: 'Atelier',
      fin: DateTime(2027, 12, 19),
      aujourdhui: DateTime(2026, 12, 20),
      clePublique: pub,
    );
    final lic = '\uFEFF${cle.substring(0, 30)}\r\n${cle.substring(30)}\r\n';
    expect((await CodecLicence.verifier(lic, codeMachine: 'AB12CD34EF56A7B8', clePublique: pub)).societe, 'Atelier');
  });

  test('codes machine, dates et fin d\'abonnement', () {
    expect(OutilEditeur.codeValide('3f2a-91c0-7b44-e0d1'), isTrue);
    expect(OutilEditeur.codeValide('3F2A-91C0-7B44'), isFalse);
    expect(OutilEditeur.codeValide('ZZZZ-91C0-7B44-E0D1'), isFalse);
    expect(OutilEditeur.formaterCode('3f2a91c07b44e0d1'), '3F2A-91C0-7B44-E0D1');
    expect(OutilEditeur.lireDate('31/12/2027'), DateTime(2027, 12, 31));
    expect(OutilEditeur.lireDate('1-3-2027'), DateTime(2027, 3, 1));
    expect(OutilEditeur.lireDate('2027-12-31'), DateTime(2027, 12, 31));
    expect(OutilEditeur.lireDate('31/02/2027'), isNull);
    expect(OutilEditeur.lireDate('demain'), isNull);
    expect(OutilEditeur.finUnAn(DateTime(2026, 12, 20)), DateTime(2027, 12, 19));
    expect(OutilEditeur.finUnAn(DateTime(2027, 1, 1)), DateTime(2027, 12, 31));
  });

  test('demande de transfert copiée depuis Paramètres → Licence', () {
    const texte = '''UsiFlow — demande de transfert de licence
Société : Atelier Benali : Précision
Fin de la licence : 2027-12-19
Ancien code machine : AB12-CD34-EF56-A7B8
Nouveau code machine : 1111222233334444''';
    final d = OutilEditeur.lireDemandeTransfert(texte)!;
    expect(d.societe, 'Atelier Benali : Précision');
    expect(d.fin, DateTime(2027, 12, 19));
    expect(d.ancienCode, 'AB12-CD34-EF56-A7B8');
    expect(d.nouveauCode, '1111-2222-3333-4444');
    expect(OutilEditeur.lireDemandeTransfert('Société : X'), isNull);
  });

  test('journal CSV et nom du fichier .lic', () {
    expect(
      OutilEditeur.ligneJournal(
        emise: DateTime(2026, 12, 20),
        societe: 'SARL "Le Tour"',
        code: 'AB12-CD34-EF56-A7B8',
        fin: DateTime(2027, 12, 19),
        cle: 'USF1.a.b',
      ),
      '2026-12-20;"SARL ""Le Tour""";AB12-CD34-EF56-A7B8;2027-12-19;USF1.a.b',
    );
    expect(OutilEditeur.nomFichierLicence('A/B: C?', 'AB12-CD34-EF56-A7B8', DateTime(2027, 12, 19)), 'A B C - A7B8 - fin 2027-12-19.lic');
  });
}
