// Coupure de courant : pendant des centaines d'actions au hasard, on photographie les
// fichiers de la base du Serveur à des instants quelconques (même au milieu d'une
// écriture), on abîme parfois la fin du journal, puis on rouvre la copie comme après
// un redémarrage. Elle doit être intacte et respecter toutes les règles de l'atelier.
//
// COUPURE_GRAINES=1,2 COUPURE_PAS=400 flutter test test/simulation/coupure_courant_test.dart
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';

import '../helpers.dart';
import 'atelier_simule_test.dart' show Atelier;
import 'fuzz_atelier_test.dart' show Fuzz;

/// Photographie la base avant une écriture sur [sur], transaction ouverte ou non.
class _Coupures extends QueryInterceptor {
  _Coupures(this.base, this.dossier, this.r, {required this.sur, required this.max});
  final File base;
  final Directory dossier;
  final Random r;
  final int sur, max;
  final copies = <(File, bool)>[];
  int _transactions = 0;

  /// L'installation (rôles, atelier de départ) est finie : les coupures commencent.
  bool actif = false;

  void _peutEtre() {
    if (!actif || copies.length >= max || r.nextInt(sur) != 0) return;
    final n = File('${dossier.path}/coupure-${copies.length}.sqlite');
    base.copySync(n.path);
    final journal = File('${base.path}-wal');
    if (journal.existsSync()) {
      final copie = journal.copySync('${n.path}-wal');
      // Une écriture coupée en deux : des octets quelconques à la fin du journal.
      if (r.nextBool()) {
        copie.writeAsBytesSync(Uint8List.fromList(List.generate(1 + r.nextInt(6000), (_) => r.nextInt(256))), mode: FileMode.append);
      }
    }
    copies.add((n, _transactions > 0));
  }

  @override
  TransactionExecutor beginTransaction(QueryExecutor parent) {
    _transactions++;
    return super.beginTransaction(parent);
  }

  @override
  Future<void> commitTransaction(TransactionExecutor inner) async {
    await inner.send();
    _transactions--;
  }

  @override
  Future<void> rollbackTransaction(TransactionExecutor inner) async {
    await inner.rollback();
    _transactions--;
  }

  @override
  Future<int> runInsert(QueryExecutor executor, String statement, List<Object?> args) {
    _peutEtre();
    return executor.runInsert(statement, args);
  }

  @override
  Future<int> runUpdate(QueryExecutor executor, String statement, List<Object?> args) {
    _peutEtre();
    return executor.runUpdate(statement, args);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final graines = (Platform.environment['COUPURE_GRAINES'] ?? '1').split(',').map(int.parse);
  final pas = int.parse(Platform.environment['COUPURE_PAS'] ?? '120');
  final max = int.parse(Platform.environment['COUPURE_MAX'] ?? '25');
  for (final g in graines) {
    test('coupures de courant, graine $g ($pas pas)', () async {
      final dossier = Directory.systemTemp.createTempSync('coupure-');
      addTearDown(() => dossier.deleteSync(recursive: true));
      final base = File('${dossier.path}/base.sqlite');
      final coupures = _Coupures(base, dossier, Random(g), sur: 30, max: max);
      final db = AppDatabase(NativeDatabase(base).interceptWith(coupures));
      await db.activerModeServeur();
      expect((await db.customSelect('PRAGMA synchronous').getSingle()).data.values.single, 2, reason: 'écriture forcée sur le disque');
      final w = Atelier();
      await w.demarrer(base: db);
      coupures.actif = true;
      final f = Fuzz(w, g);
      await f.lancer(pas);
      expect(f.bugs, isEmpty, reason: f.rapport());
      await w.arreter();

      var milieu = 0;
      for (final (fichier, enTransaction) in coupures.copies) {
        if (enTransaction) milieu++;
        final apres = AppDatabase(NativeDatabase(fichier));
        final w2 = Atelier()..s = Contexte(apres, maintenant: w.s.horloge.maintenant());
        expect((await apres.customSelect('PRAGMA integrity_check').getSingle()).data.values.single, 'ok', reason: fichier.path);
        final f2 = Fuzz(w2, g);
        await f2.invariants('après coupure ${fichier.uri.pathSegments.last}');
        expect(f2.bugs, isEmpty, reason: f2.rapport());
        // Et on peut continuer à travailler.
        await w2.s.creerOuvrier('Après coupure', pin: '2468');
        await apres.close();
      }
      // ignore: avoid_print
      print('@@ graine $g : ${coupures.copies.length} coupures, dont $milieu au milieu d’une écriture');
      expect(coupures.copies.length, greaterThan(5));
      expect(milieu, greaterThan(0));
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
