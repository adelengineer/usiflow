// Fluidité de l'écran du PC Serveur sur une base d'un an (≈ 3 640 commandes).
//
// Mesure le plus long « gel » de l'isolate principal (celui qui dessine l'écran) pendant :
//   1. l'export Excel quotidien ;
//   2. la première synchronisation complète d'un poste client servie par le Serveur.
// La base est ouverte comme dans l'application (SQLite dans un isolate drift en arrière-plan),
// et le poste client tourne dans un AUTRE isolate : seul le travail du Serveur est mesuré.
//
// Long (génération ≈ 1–2 min) : lancé seulement avec USIFLOW_PERF=1.
//   USIFLOW_PERF=1 flutter test test/simulation/fluidite_pc_test.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/export/export_excel_service.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/domain/services/demo_service.dart';
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/protocole.dart';
import 'package:usiflow/network/serveur_local.dart';

import '../helpers.dart';
import 'jeu3_annee_test.dart' show recopier;

/// Plus long intervalle entre deux tics d'une minuterie de 5 ms sur l'isolate principal.
class Moniteur {
  Moniteur() {
    _derniere = _c.elapsedMicroseconds;
    _t = Timer.periodic(const Duration(milliseconds: 5), (_) {
      final m = _c.elapsedMicroseconds;
      if (m - _derniere > pire) pire = m - _derniere;
      _derniere = m;
    });
  }
  final _c = Stopwatch()..start();
  late final Timer _t;
  late int _derniere;
  int pire = 0;
  int arreter() {
    _t.cancel();
    return pire ~/ 1000;
  }
}

/// Poste client minimal (autre isolate) : tire toutes les pages jusqu'à « complet ».
Future<(int, int)> _tirerTout((int, String, String) a) async {
  final (port, appareil, jeton) = a;
  final client = HttpClient();
  var depuis = 0, lignes = 0, pages = 0;
  while (true) {
    final req = await client.get('127.0.0.1', port, '${Protocole.tirer}?depuis=$depuis');
    req.headers.set(Protocole.enteteAppareil, appareil);
    req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $jeton');
    final rep = await req.close();
    final j = jsonDecode(await rep.transform(utf8.decoder).join()) as Map<String, dynamic>;
    pages++;
    for (final t in (j['tables'] as Map).values) {
      lignes += (t as List).length;
    }
    depuis = j['jusqua'] as int;
    if (j['complet'] == true) break;
  }
  client.close();
  return (lignes, pages);
}

void main() {
  final actif = Platform.environment['USIFLOW_PERF'] == '1';
  test(
    'écran du PC fluide pendant l\'export Excel et la synchro d\'un poste (base d\'un an)',
    () async {
      final h = HorlogeFixe(DateTime(2026, 12, 15, 15).toUtc());
      final dossier = await Directory.systemTemp.createTemp('usiflow-fluidite');
      addTearDown(() => dossier.delete(recursive: true));
      final c = Stopwatch()..start();
      final memoire = await baseDeTest();
      await DemoService(memoire, hachage: const Hachage.rapide(), horloge: h, dossierPlans: dossier).chargerGrande(progression: (_, _) {});
      for (var k = 1; k <= 6; k++) {
        await recopier(memoire, k, 53);
      }
      final fichier = File('${dossier.path}/serveur.sqlite');
      await memoire.customStatement('VACUUM INTO ?', [fichier.path]);
      await memoire.close();
      // ignore: avoid_print
      print('génération ${c.elapsed.inSeconds} s');

      // Comme l'application : SQLite dans un isolate drift en arrière-plan.
      final db = AppDatabase(NativeDatabase.createInBackground(fichier));
      addTearDown(db.close);
      await db.customSelect('SELECT 1').get();

      // 1. Export Excel.
      final ex = Directory('${dossier.path}/export');
      var m = Moniteur();
      c.reset();
      await ExportExcelService(db, dossier: ex, dossierPlans: dossier, horloge: h).exporter();
      final gelExport = m.arreter();
      // ignore: avoid_print
      print('Export Excel : ${c.elapsedMilliseconds} ms au total, écran figé au plus $gelExport ms');

      // 2. Première synchro d'un poste client.
      final appairage = GestionAppairage(horloge: const HorlogeSysteme());
      final serveur = ServeurLocal(
        db: db,
        appareils: AppareilsRepository(db, HistoriqueRepository(db, horloge: h)),
        parametres: ParametresRepository(db, horloge: h),
        appairage: appairage,
        appareilServeurId: 'srv',
        versionApp: '0.3.34',
      );
      await serveur.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4);
      addTearDown(serveur.arreter);
      final jeton = await ClientServeur(hote: '127.0.0.1', port: serveur.port!).appairer(
        code: appairage.generer().code,
        appareilId: 'poste-perf',
        type: 'poste_client',
        nom: 'Poste',
        versionSchema: db.schemaVersion,
        versionApp: '0.3.34',
      );
      final port = serveur.port!;
      m = Moniteur();
      c.reset();
      final (lignes, pages) = await Isolate.run(() => _tirerTout((port, 'poste-perf', jeton)));
      final gelSynchro = m.arreter();
      // ignore: avoid_print
      print('Synchro poste : $lignes lignes, $pages pages en ${c.elapsedMilliseconds} ms, écran du Serveur figé au plus $gelSynchro ms');

      // Une image toutes les 16 ms : au-delà de ~250 ms l'utilisateur voit l'écran « bloqué ».
      expect(gelExport, lessThan(120), reason: 'export Excel');
      expect(gelSynchro, lessThan(250), reason: 'synchro poste');
    },
    skip: actif ? false : 'mesure longue : USIFLOW_PERF=1',
    timeout: const Timeout(Duration(minutes: 20)),
  );
}
