import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/domain/etapes.dart';
import 'package:usiflow/domain/permissions.dart';

import '../helpers.dart';

void main() {
  test('toutes les tables du modèle de données existent', () async {
    final db = await baseDeTest();
    final rows = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get();
    final noms = rows.map((r) => r.read<String>('name')).toSet();
    for (final t in [...tablesSynchronisees, 'sync_file_attente', 'sync_etat']) {
      expect(noms, contains(t), reason: t);
    }
    await db.close();
  });

  test('chaque table synchronisée a les colonnes de synchronisation', () async {
    final db = await baseDeTest();
    for (final t in tablesSynchronisees) {
      final cols = (await db.customSelect('PRAGMA table_info($t)').get()).map((r) => r.read<String>('name')).toSet();
      expect(cols, containsAll(['id', 'created_at', 'updated_at', 'rev', 'appareil_origine', 'supprime']), reason: t);
    }
    await db.close();
  });

  test('données initiales : uniquement ce que fixe le cahier des charges', () async {
    final db = await baseDeTest();
    final etapes = await (db.select(db.etapes)..orderBy([(e) => OrderingTerm.asc(e.ordre)])).get();
    expect(etapes.map((e) => e.code), EtapeCode.values.map((e) => e.name));
    final roles = await db.select(db.roles).get();
    expect(roles.map((r) => r.modele).toSet(), ModeleRole.values.map((m) => m.name).toSet());
    expect(roles.where((r) => r.systeme).single.modele, 'responsable');
    final motifs = await db.select(db.motifs).get();
    expect(motifs.where((m) => m.type == 'pause').map((m) => m.code), [
      'panne',
      'manque_matiere',
      'reglage',
      'attente_controle',
      'pause',
      'coupure',
      'attente_ingenieur',
    ]);
    expect((await db.select(db.niveauxPriorite).get()).length, 3);
    // Aucune machine, aucun taux, aucun client : c'est l'atelier qui les saisit.
    expect(await db.select(db.machines).get(), isEmpty);
    expect(await db.select(db.methodesTarification).get(), isEmpty);
    expect(await db.select(db.utilisateurs).get(), isEmpty);
    await db.close();
  });

  test('mode Serveur : chaque ligne a une révision unique, chaque écriture en crée une nouvelle', () async {
    final db = await baseDeTest();
    final revs = <int>[];
    for (final t in tablesSynchronisees) {
      revs.addAll((await db.customSelect('SELECT rev FROM $t').get()).map((r) => r.read<int>('rev')));
    }
    expect(revs, everyElement(greaterThan(0)));
    expect(revs.toSet().length, revs.length, reason: 'révisions uniques');

    final avant = int.parse((await db.lireEtat('rev_courante'))!);
    final etape = await (db.select(db.etapes)..where((e) => e.code.equals('achats'))).getSingle();
    await (db.update(db.etapes)..where((e) => e.id.equals(etape.id))).write(const EtapesCompanion(nom: Value('Achats')));
    final apres = await (db.select(db.etapes)..where((e) => e.id.equals(etape.id))).getSingle();
    expect(apres.rev, avant + 1);
    expect(int.parse((await db.lireEtat('rev_courante'))!), avant + 1);
    await db.close();
  });

  test('appareil client : pas de données initiales et pas de révision locale', () async {
    final db = await baseDeTest(serveur: false);
    expect(await db.select(db.etapes).get(), isEmpty);
    await db.into(db.machines).insert(MachinesCompanion.insert(nom: 'Tour CN 1', type: 'tour'));
    expect((await db.select(db.machines).getSingle()).rev, 0);
    await db.close();
  });

  test('activerModeServeur est idempotent', () async {
    final db = await baseDeTest();
    final n = (await db.select(db.roles).get()).length;
    await db.activerModeServeur();
    expect((await db.select(db.roles).get()).length, n);
    await db.close();
  });
}
