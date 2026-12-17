// Jeu 3 (2026-12-17) — cas 4 : une année de travail. La grande démo (46 jours ouvrés,
// 520 commandes) est recopiée 6 fois plus tôt dans le temps (≈ 300 jours, ≈ 3 640 commandes).
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/export/export_excel_service.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/data/repositories/rapport_repository.dart';
import 'package:usiflow/data/repositories/recherche_repository.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';
import 'package:usiflow/domain/services/demo_service.dart';
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/serveur_local.dart';
import 'package:usiflow/network/synchronisation.dart';

import '../helpers.dart';

const _production = [
  'commande', 'piece', 'operation', 'affectation', 'pointage', 'controle', 'tarification', 'livraison', //
  'livraison_ligne', 'paiement', 'facture', 'historique', 'notification', 'achat', 'mouvement_stock',
  'commentaire', 'transfert_operation', 'presence', 'retour_client', 'plan',
];

Future<void> recopier(AppDatabase db, int k, int jours) async {
  await db.customStatement('PRAGMA foreign_keys = OFF');
  final existantes = {for (final r in await db.customSelect("SELECT name FROM sqlite_master WHERE type='table'").get()) r.read<String>('name')};
  for (final t in _production.where(existantes.contains)) {
    final cols = await db.customSelect('PRAGMA table_info($t)').get();
    final fks = {for (final f in await db.customSelect('PRAGMA foreign_key_list($t)').get()) f.read<String>('from')};
    final exprs = <String>[];
    for (final c in cols) {
      final n = c.read<String>('name');
      final type = c.read<String>('type').toUpperCase();
      if (n == 'rev') {
        exprs.add('0');
      } else if (n == 'id' || fks.contains(n) || n.endsWith('_id') || n == 'numero' || n == 'numero_bl' || n == 'entite_id') {
        exprs.add("CASE WHEN $n IS NULL THEN NULL ELSE $n || '~$k' END");
      } else if (type.contains('TEXT') && const {'created_at', 'updated_at', 'date', 'debut', 'fin', 'delai', 'date_commande', 'echeance', 'quand', 'heure'}.contains(n)) {
        exprs.add("CASE WHEN $n GLOB '????-??-??T*' THEN strftime('%Y-%m-%dT%H:%M:%fZ', $n, '-${k * jours} days') ELSE $n END");
      } else {
        exprs.add(n);
      }
    }
    final noms = cols.map((c) => c.read<String>('name')).join(', ');
    await db.customStatement("INSERT INTO $t ($noms) SELECT ${exprs.join(', ')} FROM $t WHERE id NOT LIKE '%~%'");
  }
  await db.customStatement('PRAGMA foreign_keys = ON');
}

void main() {
  test('J3-4 une année : taille, sauvegarde, export, recherche, Suivi, téléphone et poste neufs', () async {
    final db = await baseDeTest();
    final dossier = await Directory.systemTemp.createTemp('usiflow-an');
    final h = HorlogeFixe(DateTime(2026, 12, 15, 15).toUtc());
    final out = StringBuffer();
    final c0 = Stopwatch()..start();
    await DemoService(db, hachage: const Hachage.rapide(), horloge: h, dossierPlans: dossier).chargerGrande(progression: (_, _) {});
    for (var k = 1; k <= 6; k++) {
      await recopier(db, k, 53);
    }
    out.writeln('génération ${c0.elapsed.inSeconds} s');
    Future<int> nb(AppDatabase d, String t) async => (await d.customSelect('SELECT COUNT(*) AS n FROM $t').getSingle()).read<int>('n');
    for (final t in ['commande', 'piece', 'pointage', 'historique', 'livraison', 'paiement', 'notification']) {
      out.writeln('Serveur $t = ${await nb(db, t)}');
    }
    final copie = File('${dossier.path}/copie.sqlite');
    final c = Stopwatch()..start();
    await db.customStatement('VACUUM INTO ?', [copie.path]);
    out.writeln('Sauvegarde ${c.elapsedMilliseconds} ms, ${copie.lengthSync() ~/ (1024 * 1024)} Mo');
    final tables = await db.customSelect(
      "SELECT name, SUM(pgsize) AS t FROM dbstat GROUP BY name ORDER BY t DESC LIMIT 6",
    ).get().catchError((_) => <QueryRow>[]);
    out.writeln('plus grosses tables : ${tables.map((r) => '${r.read<String>('name')}=${r.read<int>('t') ~/ 1024} Ko').join(', ')}');

    c.reset();
    final ex = await Directory.systemTemp.createTemp('usiflow-an-x');
    await ExportExcelService(db, dossier: ex, dossierPlans: dossier, horloge: h).exporter();
    var taille = 0, fichiers = 0;
    await for (final e in ex.list(recursive: true)) {
      if (e is File) {
        taille += await e.length();
        fichiers++;
      }
    }
    out.writeln('Export Excel ${c.elapsedMilliseconds} ms, $fichiers fichiers, ${taille ~/ 1024} Ko');

    final recherche = RechercheRepository(db);
    for (final q in ['CMD-2026-0', 'Axe', 'zzz-introuvable', 'Sonatrach']) {
      c.reset();
      final r = await recherche.rechercher(q);
      out.writeln('recherche « $q » : ${r.length} résultats en ${c.elapsedMilliseconds} ms');
    }
    c.reset();
    final suivi = await SuiviRepository(db).surveiller().first;
    out.writeln('Suivi (en cours) ${suivi.length} pièces en ${c.elapsedMilliseconds} ms');
    c.reset();
    final archives = await SuiviRepository(db).surveiller(inclureArchives: true).first;
    out.writeln('Suivi avec archives ${archives.length} pièces (limite 500) en ${c.elapsedMilliseconds} ms');
    c.reset();
    try {
      final r = RapportRepository(db);
      out.writeln('rapport : ${r.runtimeType} ${c.elapsedMilliseconds} ms');
    } catch (_) {}

    final parametres = ParametresRepository(db, horloge: h);
    final appairage = GestionAppairage(horloge: const HorlogeSysteme());
    final http = ServeurLocal(
      db: db,
      appareils: AppareilsRepository(db, HistoriqueRepository(db, horloge: h)),
      parametres: parametres,
      appairage: appairage,
      appareilServeurId: 'srv',
      versionApp: '0.3.32',
    );
    await http.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4);
    for (final type in ['telephone', 'poste_client']) {
      final local = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: http.port!);
      final jeton = await client.appairer(
        code: appairage.generer().code,
        appareilId: 'x-$type',
        type: type,
        nom: type,
        versionSchema: local.schemaVersion,
        versionApp: '0.3.32',
      );
      final sync = ServiceSynchronisation(db: local, client: client, appareilId: 'x-$type', jeton: jeton, versionApp: '0.3.32');
      c.reset();
      final n = await sync.synchroniser();
      final f = File('${dossier.path}/$type.sqlite');
      await local.customStatement('VACUUM INTO ?', [f.path]);
      out.writeln('$type : synchro initiale $n lignes en ${c.elapsedMilliseconds} ms ; base ${f.lengthSync() ~/ (1024 * 1024)} Mo ; '
          'pièces=${await nb(local, 'piece')} pointages=${await nb(local, 'pointage')} historique=${await nb(local, 'historique')}');
      if (type == 'telephone') {
        final o = (await local.customSelect("SELECT ouvrier_id AS o FROM affectation WHERE statut IN ('en_file','en_cours') LIMIT 1").getSingle()).read<String>('o');
        final hl = HistoriqueRepository(local);
        c.reset();
        final travaux = await AtelierRepository(local, hl, FluxRepository(local, hl)).surveillerTravauxOuvrier(o).first;
        out.writeln('téléphone : liste de travail (${travaux.length}) en ${c.elapsedMilliseconds} ms');
      }
      await sync.arreter();
      await local.close();
    }
    // ignore: avoid_print
    print(out);
    await http.arreter();
    await db.close();
    await dossier.delete(recursive: true);
    await ex.delete(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 20)));
}
