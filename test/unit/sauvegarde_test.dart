import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/sauvegarde/sauvegarde_service.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/sequences_repository.dart';

void main() {
  late Directory tmp;
  late Directory dossier;
  late File base;
  late AppDatabase db;
  late HorlogeFixe horloge;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tmp = await Directory.systemTemp.createTemp('usiflow_sauv');
    dossier = Directory('${tmp.path}/Sauvegardes');
    base = File('${tmp.path}/usiflow.sqlite');
    db = AppDatabase(NativeDatabase(base));
    await db.activerModeServeur();
    horloge = HorlogeFixe(DateTime(2026, 12, 12, 23));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  test('sauvegarde cohérente, une par 24 h, les plus anciennes supprimées', () async {
    final s = SauvegardeService(db, dossier: dossier, conserver: 3, horloge: horloge);
    final f = await s.sauvegarder();
    expect(f.nom, 'UsiFlow-20261212-230000.sqlite');
    final copie = AppDatabase(NativeDatabase(f.fichier));
    expect(await copie.select(copie.etapes).get(), isNotEmpty, reason: 'la copie est une base complète');
    await copie.close();

    horloge.avancer(const Duration(hours: 5));
    expect(await s.sauvegarderSiNecessaire(), isNull, reason: 'moins de 24 h');
    for (var i = 0; i < 4; i++) {
      horloge.avancer(const Duration(hours: 25));
      expect(await s.sauvegarderSiNecessaire(), isNotNull);
    }
    final liste = await s.lister();
    expect(liste.length, 3);
    expect(liste.first.date.isAfter(liste.last.date), isTrue);
  });

  test('restauration au démarrage + jamais de numéro réutilisé', () async {
    final seq = SequencesRepository(db, horloge: horloge);
    final s = SauvegardeService(db, dossier: dossier, horloge: horloge);
    SequencesRepository.apresEmission = () => s.ecrireProtection();
    addTearDown(() => SequencesRepository.apresEmission = null);

    expect(await seq.prochain('CMD', annee: 2026), 1);
    final vieille = await s.sauvegarder(); // contient CMD = 1
    for (var i = 0; i < 4; i++) {
      await seq.prochain('CMD', annee: 2026); // 2..5, émis après la sauvegarde
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((await SauvegardeService.lireProtection(dossier))['CMD:2026'], 5);

    await s.preparerRestauration(vieille, base: base);
    SequencesRepository.apresEmission = null; // « redémarrage » de l'application
    await db.close();
    final restaure = await SauvegardeService.appliquerRestaurationEnAttente(base);
    expect(restaure, isNotNull);
    expect(await tmp.list().any((e) => e.path.contains('avant-restauration-')), isTrue);

    db = AppDatabase(NativeDatabase(base));
    expect(await SequencesRepository(db).dernier('CMD', annee: 2026), 1, reason: 'base restaurée');
    await SauvegardeService(db, dossier: restaure!).appliquerProtection();
    expect(await SequencesRepository(db, horloge: horloge).prochain('CMD', annee: 2026), 6);
    expect(await SauvegardeService.appliquerRestaurationEnAttente(base), isNull, reason: 'une seule fois');
  });
}
