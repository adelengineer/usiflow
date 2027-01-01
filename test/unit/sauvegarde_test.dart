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
    // 3 copies quotidiennes + la plus récente de la semaine précédente (J4, v0.3.33).
    expect(liste.length, 4);
    expect(liste.first.date.isAfter(liste.last.date), isTrue);
  });

  test('J4 une année de copies quotidiennes → 7 jours + 4 semaines + 12 mois, pas 365', () {
    final debut = DateTime(2026, 1, 1, 9);
    final liste = [
      for (var i = 0; i < 365; i++)
        FichierSauvegarde(File('/x/${SauvegardeService.nomPour(debut.add(Duration(days: i)))}'), debut.add(Duration(days: i)), 1),
    ];
    final garder = SauvegardeService.aGarder(liste, 7);
    final dates = [
      for (final f in liste)
        if (garder.contains(f.fichier.path)) f.date,
    ]..sort();
    // 7 derniers jours gardés.
    for (var i = 358; i < 365; i++) {
      expect(garder, contains(liste[i].fichier.path));
    }
    expect(garder.length, inInclusiveRange(18, 25), reason: 'gardées : $dates');
    expect(dates.first.isBefore(DateTime(2026, 2, 1)), isTrue, reason: 'une copie d’il y a ~12 mois');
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
    await s.protectionsEcrites; // attend la file (pas un délai fixe : la CI peut être lente)
    expect((await SauvegardeService.lireProtection(dossier))['CMD:2026'], 5);

    await s.preparerRestauration(vieille, base: base);
    SequencesRepository.apresEmission = null; // « redémarrage » de l'application
    await s.protectionsEcrites;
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

  test('copie sur clé USB : sauvegarde fraîche + protection des séquences', () async {
    final s = SauvegardeService(db, dossier: dossier, horloge: horloge);
    await s.ecrireProtection();
    final cle = Directory('${tmp.path}/CLE');
    await cle.create();
    final copie = await s.copierVers(cle);
    expect(copie.path, '${cle.path}${Platform.pathSeparator}UsiFlow-Sauvegardes${Platform.pathSeparator}UsiFlow-20261212-230000.sqlite');
    expect(await copie.exists(), isTrue);
    expect(await File('${cle.path}/UsiFlow-Sauvegardes/${SauvegardeService.fichierProtection}').exists(), isTrue);
    expect(await s.lister(), hasLength(1), reason: 'la sauvegarde locale est gardée aussi');
    expect(SauvegardeService.cleDerniereCopieExterne('A1'), 'derniere_copie_externe_A1');
  });

  test('copie d\'un poste client restaurée sur un nouveau Serveur : pas de doublon, rev au-dessus', () async {
    // Base d'un poste : données reçues du Serveur avec des rev élevées, pas de seed local.
    final fichierPoste = File('${tmp.path}/poste.sqlite');
    final poste = AppDatabase(NativeDatabase(fichierPoste));
    await poste.customStatement('SELECT 1');
    for (final e in await db.select(db.etapes).get()) {
      await poste.into(poste.etapes).insert(e.copyWith(rev: e.rev + 5000));
    }
    final nbEtapes = (await poste.select(poste.etapes).get()).length;
    await poste.activerModeServeur();
    expect((await poste.select(poste.etapes).get()).length, nbEtapes, reason: 'pas de seed en double');
    final rev = int.parse((await poste.lireEtat('rev_courante'))!);
    expect(rev, greaterThan(5000));
    await poste.close();
  });

  test('plans recopiés avec la sauvegarde (seulement les nouveaux), sur la clé et à la restauration', () async {
    final plans = Directory('${tmp.path}/Plans');
    await Directory('${plans.path}/BC').create(recursive: true);
    await File('${plans.path}/a.pdf').writeAsBytes(List.filled(1000, 1));
    await File('${plans.path}/BC/bc.pdf').writeAsBytes([1, 2, 3]);
    await File('${plans.path}/en-cours.pdf.tmp').writeAsBytes([9]);
    final s = SauvegardeService(db, dossier: dossier, dossierPlans: plans, horloge: horloge);
    await s.sauvegarder();
    await s.travauxEnCours;
    expect(await File('${dossier.path}/Plans/a.pdf').length(), 1000);
    expect(await File('${dossier.path}/Plans/BC/bc.pdf').exists(), isTrue);
    expect(await File('${dossier.path}/Plans/en-cours.pdf.tmp').exists(), isFalse, reason: 'écriture en cours ignorée');
    expect(await s.copierPlans(), 0, reason: 'rien de nouveau');
    await File('${plans.path}/b.jpg').writeAsBytes([4, 5]);
    expect(await s.copierPlans(), 1);

    final cle = Directory('${tmp.path}/CLE');
    await cle.create();
    await s.copierVers(cle);
    expect(await File('${cle.path}/UsiFlow-Sauvegardes/Plans/b.jpg').exists(), isTrue);

    // Nouveau PC : dossier Plans vide, restauration → les plans reviennent.
    await plans.delete(recursive: true);
    await s.preparerRestauration((await s.lister()).first, base: base);
    await db.close();
    await SauvegardeService.appliquerRestaurationEnAttente(base);
    expect(await File('${plans.path}/a.pdf').length(), 1000);
    expect(await File('${plans.path}/BC/bc.pdf').exists(), isTrue);
    db = AppDatabase(NativeDatabase(base));
  });

  test('copies plus anciennes que la dernière compressées, vérifiées et restaurables', () async {
    final s = SauvegardeService(db, dossier: dossier, horloge: horloge);
    await s.sauvegarder();
    final taillePleine = (await s.lister()).first.taille;
    horloge.avancer(const Duration(hours: 25));
    await s.sauvegarder();
    await s.travauxEnCours;
    final liste = await s.lister();
    expect(liste, hasLength(2));
    expect(liste.first.nom, endsWith('.sqlite'), reason: 'la plus récente reste telle quelle');
    expect(liste.last.nom, 'UsiFlow-20261212-230000.sqlite.gz');
    expect(liste.last.taille, lessThan(taillePleine ~/ 3));
    expect(SauvegardeService.estIntacte(liste.last.fichier), isTrue);
    await File('${tmp.path}/abime.sqlite.gz').writeAsBytes([31, 139, 8, 0, 1, 2]);
    expect(SauvegardeService.estIntacte(File('${tmp.path}/abime.sqlite.gz')), isFalse);

    await (db.update(db.sequences)).write(const SequencesCompanion(dernierNumero: Value(77)));
    await s.preparerRestauration(liste.last, base: base);
    await db.close();
    expect(await SauvegardeService.appliquerRestaurationEnAttente(base), isNotNull);
    db = AppDatabase(NativeDatabase(base));
    expect(await db.select(db.etapes).get(), isNotEmpty);
    expect(await File('${base.path}.partiel').exists(), isFalse);
  });
}
