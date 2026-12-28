// Charge : 1 000 commandes par mois pendant 12 mois (≈ 12 000 commandes), demande d'Adel
// du 2026-12-22. La grande démo (≈ 520 commandes sur 46 jours) est recopiée 22 fois plus tôt
// dans le temps (tous les 16 jours). Les copies sont terminées (archivées) : seul le travail
// des 46 derniers jours reste en cours, comme dans un vrai atelier.
//
// La base est ensuite ouverte comme dans l'application (SQLite dans un isolate drift) et on
// mesure chaque écran, la sauvegarde, l'export Excel, la synchro d'un téléphone et d'un poste,
// et le plus long gel de l'écran du Serveur.
//
// Long (≈ 5 min) : USIFLOW_PERF=1 flutter test test/simulation/charge_annee_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/config/app_config.dart';
import 'package:usiflow/core/export/export_excel_service.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/data/repositories/performance_repository.dart';
import 'package:usiflow/data/repositories/rapport_repository.dart';
import 'package:usiflow/data/repositories/recherche_repository.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';
import 'package:usiflow/data/repositories/tableau_de_bord_repository.dart';
import 'package:usiflow/domain/services/demo_service.dart';
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/protocole.dart';
import 'package:usiflow/network/serveur_local.dart';
import 'package:usiflow/network/synchronisation.dart';

import '../helpers.dart';
import 'fluidite_pc_test.dart' show Moniteur;

const _production = [
  'commande', 'piece', 'operation', 'affectation', 'pointage', 'controle', 'tarification', 'livraison', //
  'livraison_ligne', 'paiement', 'facture', 'historique', 'notification', 'achat', 'mouvement_stock',
  'commentaire', 'transfert_operation', 'presence', 'retour_client', 'plan',
];

/// Recopie le travail [k] × [jours] jours plus tôt. Les clés vers les tables copiées sont
/// suffixées ; celles vers les clients, machines, ouvriers… restent : ce sont les mêmes.
Future<void> recopier(AppDatabase db, int k, int jours) async {
  await db.customStatement('PRAGMA foreign_keys = OFF');
  final existantes = {
    for (final r in await db.customSelect("SELECT name FROM sqlite_master WHERE type='table'").get()) r.read<String>('name'),
  };
  final copiees = _production.where(existantes.contains).toSet();
  const sansCle = {
    'piece_id', 'commande_id', 'operation_id', 'affectation_id', 'livraison_id', 'paiement_id', 'entite_id', //
    'groupe_id', 'controle_id', 'achat_id', 'facture_id', 'pointage_id', 'plan_id', 'retour_id',
  };
  for (final t in copiees) {
    final cols = await db.customSelect('PRAGMA table_info($t)').get();
    final fks = {
      for (final f in await db.customSelect('PRAGMA foreign_key_list($t)').get()) f.read<String>('from'): f.read<String>('table'),
    };
    final exprs = <String>[];
    for (final c in cols) {
      final n = c.read<String>('name');
      final type = c.read<String>('type').toUpperCase();
      final versCopie = fks.containsKey(n) ? copiees.contains(fks[n]) : sansCle.contains(n);
      if (n == 'rev') {
        exprs.add('0');
      } else if (n == 'id' || versCopie || n == 'numero' || n == 'numero_bl') {
        exprs.add("CASE WHEN $n IS NULL THEN NULL ELSE $n || '~$k' END");
      } else if (type.contains('TEXT') &&
          const {
            'created_at',
            'updated_at',
            'date',
            'debut',
            'fin',
            'delai',
            'date_commande',
            'echeance',
            'quand',
            'heure',
            'horodatage',
          }.contains(n)) {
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

/// Vrai appareil (base + ServiceSynchronisation) dans un autre isolate : téléchargement,
/// décodage ET écriture dans sa base, comme sur un poste neuf.
Future<(int, Map<String, int>)> _synchroReelle((int, String, String, String) a) => Isolate.run(() async {
  final (port, appareil, jeton, type) = a;
  final local = await baseDeTest(serveur: false);
  final client = ClientServeur(hote: '127.0.0.1', port: port);
  final sync = ServiceSynchronisation(db: local, client: client, appareilId: appareil, jeton: jeton, versionApp: '0.3.34');
  final n = await sync.synchroniser();
  final comptes = {
    for (final t in tablesSynchronisees) t: (await local.customSelect('SELECT COUNT(*) AS n FROM $t').getSingle()).read<int>('n'),
  };
  await sync.arreter();
  await local.close();
  return (n, comptes);
});

/// Hors de main() : la fermeture n'emporte pas la base (non transmissible) dans l'isolate.
Future<(int, int, int)> _tirerDansIsolate((int, String, String) a) => Isolate.run(() => _tirerTout(a));

/// Appareil client minimal (autre isolate) : tire toutes les pages jusqu'à « complet ».
Future<(int, int, int)> _tirerTout((int, String, String) a) async {
  final (port, appareil, jeton) = a;
  final client = HttpClient();
  var depuis = 0, lignes = 0, pages = 0, octets = 0;
  while (true) {
    final req = await client.get('127.0.0.1', port, '${Protocole.tirer}?depuis=$depuis');
    req.headers.set(Protocole.enteteAppareil, appareil);
    req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $jeton');
    final rep = await req.close();
    final texte = await rep.transform(utf8.decoder).join();
    octets += texte.length;
    final j = jsonDecode(texte) as Map<String, dynamic>;
    pages++;
    for (final t in (j['tables'] as Map).values) {
      lignes += (t as List).length;
    }
    depuis = j['jusqua'] as int;
    if (j['complet'] == true) break;
  }
  client.close();
  return (lignes, pages, octets);
}

void main() {
  final actif = Platform.environment['USIFLOW_PERF'] == '1';
  test(
    '12 mois × 1 000 commandes : écrans, sauvegarde, export, synchro',
    () async {
      final h = HorlogeFixe(DateTime(2026, 12, 15, 15).toUtc());
      final out = StringBuffer();
      void noter(String s) {
        out.writeln(s);
        // ignore: avoid_print
        print(s);
      }

      final dossier = await Directory.systemTemp.createTemp('usiflow-charge');
      addTearDown(() => dossier.delete(recursive: true));
      final c = Stopwatch()..start();
      final memoire = await baseDeTest();
      await DemoService(memoire, hachage: const Hachage.rapide(), horloge: h, dossierPlans: dossier).chargerGrande(progression: (_, _) {});
      for (var k = 1; k <= 22; k++) {
        await recopier(memoire, k, 16);
      }
      // Les copies sont du passé : tout est terminé, livré, archivé.
      await memoire.customStatement('PRAGMA foreign_keys = OFF');
      await memoire.customStatement(
        "UPDATE piece SET etape_actuelle = 'archive', statut = 'archivee' WHERE id LIKE '%~%' AND statut = 'active'",
      );
      await memoire.customStatement(
        "UPDATE affectation SET statut = 'terminee' WHERE id LIKE '%~%' AND statut IN ('en_file', 'en_cours', 'en_pause')",
      );
      await memoire.customStatement("UPDATE presence SET fin = debut WHERE id LIKE '%~%' AND fin IS NULL");
      // … et payé : un paiement soldant chaque BL copié qui ne l'était pas.
      await memoire.customStatement('''
INSERT INTO paiement (id, created_at, updated_at, rev, supprime, client_id, livraison_id, date, montant, mode, statut)
SELECT l.id || '~pay', l.date, l.date, 0, 0, l.client_id, l.id, l.date,
  (SELECT IFNULL(SUM(ll.quantite * IFNULL(ll.prix_unitaire, 0)), 0) FROM livraison_ligne ll WHERE ll.livraison_id = l.id AND ll.supprime = 0)
    - IFNULL(l.remise, 0) - (SELECT IFNULL(SUM(p.montant), 0) FROM paiement p WHERE p.livraison_id = l.id AND p.supprime = 0 AND p.statut = 'valide'),
  'virement', 'valide'
FROM livraison l WHERE l.id LIKE '%~%' AND l.statut = 'valide' AND l.supprime = 0''');
      await memoire.customStatement("DELETE FROM paiement WHERE id LIKE '%~pay' AND montant <= 0.005");
      await memoire.customStatement('PRAGMA foreign_keys = ON');
      final orphelins = await memoire.customSelect('PRAGMA foreign_key_check').get();
      noter('Clés étrangères cassées après copie : ${orphelins.length}');
      final fichier = File('${dossier.path}/serveur.sqlite');
      await memoire.customStatement('VACUUM INTO ?', [fichier.path]);
      await memoire.close();
      noter('Génération : ${c.elapsed.inSeconds} s');

      final db = AppDatabase(NativeDatabase.createInBackground(fichier));
      addTearDown(db.close);
      Future<int> nb(String sql) async => (await db.customSelect(sql).getSingle()).read<int>('n');
      noter(
        'Volume : ${await nb('SELECT COUNT(*) AS n FROM commande')} commandes, ${await nb('SELECT COUNT(*) AS n FROM piece')} pièces, '
        '${await nb('SELECT COUNT(*) AS n FROM pointage')} pointages, ${await nb('SELECT COUNT(*) AS n FROM historique')} historique, '
        '${await nb('SELECT COUNT(*) AS n FROM livraison')} BL, ${await nb('SELECT COUNT(*) AS n FROM paiement')} paiements ; '
        'en cours : ${await nb("SELECT COUNT(*) AS n FROM piece WHERE statut = 'active'")} pièces',
      );
      final parMois = await db
          .customSelect("SELECT substr(date_commande, 1, 7) AS m, COUNT(*) AS n FROM commande GROUP BY m ORDER BY m")
          .get();
      noter('Commandes par mois : ${parMois.map((r) => '${r.read<String>('m')}=${r.read<int>('n')}').join(', ')}');
      noter('Base : ${fichier.lengthSync() ~/ (1024 * 1024)} Mo');

      if (Platform.environment['GARDER_BASE'] != null) fichier.copySync(Platform.environment['GARDER_BASE']!);
      final resultats = <String, int>{};
      final lents = <String>[];
      Future<void> mesurer(String nom, Future<Object?> Function() f, {int limite = 2000}) async {
        final m = Moniteur();
        final sw = Stopwatch()..start();
        final r = await f();
        final ms = sw.elapsedMilliseconds;
        final gel = m.arreter();
        resultats[nom] = ms;
        noter('$nom : $ms ms (écran figé au plus $gel ms)${r is List ? ' — ${r.length} lignes' : ''}');
        if (ms >= limite) lents.add('$nom : $ms ms (limite $limite)');
      }

      final hist = HistoriqueRepository(db, horloge: h);
      final flux = FluxRepository(db, hist, horloge: h);
      final atelier = AtelierRepository(db, hist, flux, horloge: h);
      final suivi = SuiviRepository(db, horloge: h);

      // Écrans.
      await mesurer('Démarrage : 1ère requête', () => db.customSelect('SELECT 1').get());
      await mesurer('À faire maintenant', () => TableauDeBordRepository(db, horloge: h).surveillerCompteurs().first);
      await mesurer('Suivi (Kanban, en cours)', () => suivi.surveiller().first);
      await mesurer('Commandes (200 dernières)', () => CommandesRepository(db, hist, horloge: h).surveiller().first);
      await mesurer('Recherche commande dans la liste', () => CommandesRepository(db, hist, horloge: h).surveiller(filtre: 'Bride').first);
      await mesurer('Files des machines', () => atelier.surveillerFiles().first);
      await mesurer('À affecter', () => atelier.surveillerAAffecter().first);
      await mesurer('Alertes délai', () => suivi.surveillerAlertesDelai(joursAvant: 2).first);
      await mesurer(
        'Archive (1ère page)',
        () => suivi.surveiller(etape: 'archive', inclureArchives: true, limite: 200, recentesDAbord: true).first,
      );
      await mesurer(
        'Archive : recherche',
        () => suivi.surveiller(etape: 'archive', inclureArchives: true, limite: 200, recentesDAbord: true, filtre: 'bride').first,
      );
      final recherche = RechercheRepository(db);
      for (final q in ['DEMO-2026-0001', 'Axe', 'Sonelgaz', 'zzz-introuvable']) {
        await mesurer('Recherche globale « $q »', () => recherche.rechercher(q));
      }
      final livraisons = LivraisonsRepository(db, hist, flux, horloge: h);
      await mesurer('Livraison : à livrer', () => livraisons.surveillerALivrer().first);
      await mesurer('Livraison : bons (100)', () => livraisons.surveillerBons().first);
      final ancien = (await db.customSelect('SELECT id FROM livraison ORDER BY date LIMIT 1').getSingle()).read<String>('id');
      await mesurer('Facture d\'un BL ancien (bouton Facture)', () => livraisons.surveillerBons(limite: 1, livraisonId: ancien).first);
      final enc = EncaissementsRepository(db, hist, flux, horloge: h);
      await mesurer('Paiement : à encaisser (tout)', () => enc.surveillerAEncaisser(limite: 100000).first);
      await mesurer('Paiement : clients à relancer', () => enc.clientsARelancer());
      await mesurer(
        'TRS 30 jours',
        () => PerformanceRepository(db, horloge: h).trs(h.maintenant().subtract(const Duration(days: 30)), h.maintenant()),
      );
      await mesurer('Rapport de la semaine', () => RapportRepository(db, horloge: h).semaine(h.maintenant()));

      // Sauvegarde quotidienne + vérification.
      final copie = File('${dossier.path}/copie.sqlite');
      await mesurer('Sauvegarde (VACUUM INTO)', () => db.customStatement('VACUUM INTO ?', [copie.path]), limite: 60000);
      await mesurer('Vérification de la copie (quick_check)', () async {
        final v = AppDatabase(NativeDatabase.createInBackground(copie));
        final r = await v.customSelect('PRAGMA quick_check').get();
        await v.close();
        return r;
      }, limite: 60000);

      // Export Excel quotidien.
      await mesurer(
        'Export Excel',
        () => ExportExcelService(db, dossier: Directory('${dossier.path}/export'), dossierPlans: dossier, horloge: h).exporter(),
        limite: 120000,
      );
      var taille = 0;
      await for (final e in Directory('${dossier.path}/export').list(recursive: true)) {
        if (e is File && e.path.endsWith('.xlsx')) taille += await e.length();
      }
      noter('  classeurs Excel : ${taille ~/ 1024} Ko');

      // Synchro d'un appareil neuf (dans un autre isolate) : gel de l'écran du Serveur.
      final appairage = GestionAppairage(horloge: const HorlogeSysteme());
      final serveur = ServeurLocal(
        db: db,
        appareils: AppareilsRepository(db, hist),
        parametres: ParametresRepository(db, horloge: h),
        appairage: appairage,
        appareilServeurId: 'srv',
        versionApp: '0.3.34',
        horloge: h,
      );
      await serveur.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4);
      addTearDown(serveur.arreter);
      for (final type in ['telephone', 'poste_client']) {
        final jeton = await ClientServeur(hote: '127.0.0.1', port: serveur.port!).appairer(
          code: appairage.generer().code,
          appareilId: 'perf-$type',
          type: type,
          nom: type,
          versionSchema: db.schemaVersion,
          versionApp: '0.3.34',
        );
        final port = serveur.port!;
        final m = Moniteur();
        final sw = Stopwatch()..start();
        final (lignes, pages, octets) = await _tirerDansIsolate((port, 'perf-$type', jeton));
        noter(
          '1ère synchro $type (téléchargement) : $lignes lignes, $pages pages, ${octets ~/ (1024 * 1024)} Mo en ${sw.elapsed.inSeconds} s '
          '(écran du Serveur figé au plus ${m.arreter()} ms)',
        );
        final jeton2 = await ClientServeur(hote: '127.0.0.1', port: port).appairer(
          code: appairage.generer().code,
          appareilId: 'vrai-$type',
          type: type,
          nom: type,
          versionSchema: db.schemaVersion,
          versionApp: '0.3.34',
        );
        final m2 = Moniteur();
        sw.reset();
        final (n, comptes) = await _synchroReelle((port, 'vrai-$type', jeton2, type));
        noter(
          '1ère synchro $type COMPLÈTE (écrite dans sa base) : $n lignes, ${comptes['piece']} pièces en ${sw.elapsed.inSeconds} s '
          '(écran du Serveur figé au plus ${m2.arreter()} ms)',
        );
        // Chaque table de l'appareil a exactement les lignes que le Serveur doit lui envoyer.
        final filtres = type == 'telephone'
            ? filtresTelephone(h.maintenant().subtract(AppConfig.historiqueTelephone))
            : const <String, String>{};
        for (final t in type == 'telephone' ? tablesReferenceTelephone : tablesSynchronisees) {
          final attendu = await nb('SELECT COUNT(*) AS n FROM $t${filtres[t] == null ? '' : ' WHERE ${filtres[t]}'}');
          if (comptes[t] != attendu) {
            noter('  ÉCART $type $t : reçu ${comptes[t]}, attendu $attendu');
          }
          expect(comptes[t], attendu, reason: '$type : $t');
        }
      }

      File('${Directory.systemTemp.path}/charge-annee.txt').writeAsStringSync(out.toString());
      expect(lents, isEmpty);
    },
    skip: actif ? false : 'mesure longue : USIFLOW_PERF=1',
    timeout: const Timeout(Duration(minutes: 40)),
  );
}
