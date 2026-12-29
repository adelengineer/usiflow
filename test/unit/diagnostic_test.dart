import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:usiflow/core/config/app_config.dart';
import 'package:usiflow/core/diagnostic/controle_sante.dart';
import 'package:usiflow/core/diagnostic/espace_disque.dart';
import 'package:usiflow/core/diagnostic/journal_erreurs.dart';
import 'package:usiflow/core/diagnostic/rapport_erreur.dart';
import 'package:usiflow/core/licence/licence.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/features/assistance/assistance_providers.dart';
import 'package:usiflow/features/assistance/ecran_secours.dart';
import 'package:usiflow/providers.dart';

import '../helpers.dart';

const _go = 1024 * 1024 * 1024;

void main() {
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('usiflow_diag'));
  tearDown(() => tmp.delete(recursive: true));

  group('masquage', () {
    test('valeurs SQLite, chemins, contacts et clés retirés ; le technique reste', () {
      final t = masquer(
        "SqliteException(2067): while executing, UNIQUE constraint failed: client.societe, constraint failed (code 2067)\n"
        "  Causing statement: INSERT INTO client VALUES ('SARL Atlas', ?), parameters: SARL L'Atlas, 0550 12 34 56, 125000",
      );
      expect(t, contains('UNIQUE constraint failed: client.societe'));
      expect(t, contains('INSERT INTO client'));
      for (final secret in ['Atlas', '0550', '125000']) {
        expect(t, isNot(contains(secret)));
      }
      final f = masquer(
        r"PathNotFoundException: Cannot open file, path = 'C:\Users\ADEL\Documents\UsiFlow Données\SARL L'Atlas\2026.xlsx' (OS Error: Accès refusé, errno = 5)",
      );
      expect(f, "PathNotFoundException: Cannot open file, path = '<chemin>' (OS Error: Accès refusé, errno = 5)");
      expect(masquer(r'copie vers \\PC-ADEL\partage\Atlas'), 'copie vers <chemin>');
      expect(masquer('lecture de /data/user/0/dz.usiflow/files/Atlas.pdf'), 'lecture de <chemin>');
      expect(masquer('contact@atlas.dz ou +213 550 12 34 56'), '<email> ou <numéro>');
      expect(masquer('Bearer rUDa3Ns80RM0hYxvrpOGbLs2RFdjUplOR_n-l4HbFrk='), 'Bearer <clé>');
    });

    test('une pile d’appels et un type restent lisibles', () {
      const pile = '#3 _SauvegardeTabState._maintenant (package:usiflow/features/settings/atelier_tabs.dart:1016:9)';
      expect(masquer(pile), pile);
      const type = "type 'Null' is not a subtype of type 'String' in type cast";
      expect(masquer(type), type);
      expect(masquer('2026-12-29T18:54:57.123456Z HTTP 192.168.1.10:8742'), contains('2026-12-29T18:54:57'));
    });
  });

  group('journal', () {
    test('gardé après redémarrage ; une erreur en boucle ne le remplit pas', () {
      final j = JournalErreurs()..noter('ecran', StateError('avant ouverture'));
      j.ouvrir(tmp);
      for (var i = 0; i < 250; i++) {
        j.noter('synchro', StateError('en boucle'));
      }
      final apres = (JournalErreurs()..ouvrir(tmp)).dernieres();
      expect(apres.map((e) => e.fois).toList()..sort(), [1, 1, 10, 100]);
      expect(apres.map((e) => e.source).toSet(), {'ecran', 'synchro'});
    });

    test('taille bornée ; ligne coupée ignorée ; dossier absent : aucune exception', () {
      final f = File('${tmp.path}/${JournalErreurs.nomFichier}')..writeAsStringSync('x' * (JournalErreurs.tailleMax + 1));
      final j = JournalErreurs()..ouvrir(tmp);
      j.noter('ecran', StateError('a'));
      expect(f.lengthSync(), lessThan(5000));
      f.writeAsStringSync('{"t":"2026-', mode: FileMode.append);
      expect(j.dernieres(), hasLength(1));

      final perdu = JournalErreurs()..ouvrir(Directory('${tmp.path}/absent'));
      perdu.noter('ecran', StateError('b'));
      expect(perdu.dernieres(), hasLength(1), reason: 'gardée en mémoire');
    });
  });

  group('contrôle de santé', () {
    ResultatSante r({bool? base = true, int? libre = 50 * _go, int? sauv, int taille = 0}) =>
        ResultatSante(faitLe: DateTime(2026), baseIntacte: base, libreDonnees: libre, libreSauvegardes: sauv, tailleBase: taille);

    test('niveaux', () {
      expect(r().niveau, NiveauSante.bon);
      expect(r(base: null, libre: null).niveau, NiveauSante.bon, reason: 'inconnu : pas de fausse alerte');
      expect(r(base: false).niveau, NiveauSante.danger);
      expect(r(libre: AppConfig.espaceDisqueAttention - 1).niveau, NiveauSante.attention);
      expect(r(libre: AppConfig.espaceDisqueDanger - 1).niveau, NiveauSante.danger);
      expect(r(sauv: AppConfig.espaceDisqueDanger - 1).niveau, NiveauSante.danger, reason: 'disque des sauvegardes plein');
      expect(
        r(sauv: 5 * _go, taille: 3 * _go).niveau,
        NiveauSante.danger,
        reason: 'plus la place d’une copie',
      );
    });

    test('base ouverte par l’application : intacte, puis endommagée, puis absente', () async {
      final base = File('${tmp.path}/usiflow.sqlite');
      final db = AppDatabase(NativeDatabase(base));
      await db.activerModeServeur();
      expect(await verifierBaseOuverte(base.path), isTrue);
      await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
      await db.close();

      // Pages du milieu écrasées (secteurs abîmés), en-tête intact.
      final octets = base.readAsBytesSync();
      final alea = Random(1);
      for (var i = 8192; i < octets.length; i++) {
        octets[i] = alea.nextInt(256);
      }
      base.writeAsBytesSync(octets);
      final sante = await controlerSante(base: base, maintenant: DateTime(2026), espace: (_) async => 50 * _go);
      expect(sante.baseIntacte, isFalse);
      expect(sante.tailleBase, octets.length);

      base.writeAsStringSync('pas une base ' * 500);
      expect(await verifierBaseOuverte(base.path), isFalse);
      expect(await verifierBaseOuverte('${tmp.path}/absente.sqlite'), isNull, reason: 'absente ≠ endommagée');
    });

    test('au démarrage puis à la demande, avec le dossier de sauvegarde noté pour l’écran de secours', () async {
      final db = AppDatabase(NativeDatabase(fichierBaseDans(tmp)));
      await db.activerModeServeur();
      final ailleurs = Directory('${tmp.path}/Ailleurs')..createSync();
      await ParametresRepository(db).ecrire('dossier_sauvegarde', ailleurs.path);
      final c = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          dossierDonneesProvider.overrideWithValue(tmp),
          configInitialeProvider.overrideWithValue(const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur)),
        ],
      );
      addTearDown(() async {
        c.dispose();
        await db.close();
      });
      final un = (await c.read(santeProvider.future))!;
      expect(un.baseIntacte, isTrue);
      expect(un.libreDonnees, isNotNull);
      expect(un.libreSauvegardes, isNotNull);
      expect(EcranSecours.dossierSauvegardes(tmp).path, ailleurs.path);

      final suite = c.read(santeProvider.notifier).refaire();
      expect(c.read(santeProvider).isLoading, isTrue);
      expect(c.read(santeProvider).value, un, reason: 'le résultat précédent reste affiché');
      await suite;
      expect(c.read(santeProvider).isLoading, isFalse);
      expect(c.read(santeProvider).value, isNot(same(un)));
    });

    test('codes SQLite reconnus, même en texte', () {
      expect(estBaseEndommagee(sql.SqliteException(extendedResultCode: 11, message: 'malformed')), isTrue);
      expect(estBaseEndommagee(Exception('DriftRemoteException: SqliteException(267): database disk image is malformed')), isTrue);
      expect(estBaseEndommagee(Exception('SqliteException(26): file is not a database')), isTrue);
      expect(estBaseEndommagee(Exception('SqliteException(13): database or disk is full')), isFalse);
      expect(estBaseEndommagee(StateError('autre')), isFalse);
    });

    // Lancé aussi sous Windows par la CI (appel système différent).
    test('place libre : valeur plausible, dossier pas encore créé accepté', () async {
      final libre = await espaceLibre(tmp.path);
      expect(libre, isNotNull);
      expect(libre, greaterThan(1024 * 1024));
      expect(await espaceLibre('${tmp.path}${Platform.pathSeparator}pas${Platform.pathSeparator}encore'), isNotNull);
    });

    test('sortie de df (Linux et Android)', () {
      expect(
        lireDf('Filesystem 1024-blocks Used Available Capacity Mounted on\n/dev/block/dm-9 112000000 90000000 21500000 81% /data/user/0\n'),
        21500000 * 1024,
      );
      expect(lireDf('df: erreur'), isNull);
    });
  });

  group('rapport', () {
    test('contient le technique, jamais les données de l’atelier', () async {
      final c = await Contexte.creer();
      addTearDown(c.db.close);
      await c.creerAdmin();
      final clients = ClientsRepository(c.db, c.historique, horloge: c.horloge);
      await clients.creer(const SaisieClient(societe: 'SARL Atlas Industrie'), acteur: Acteur.systeme);
      await clients.creer(const SaisieClient(societe: 'مؤسسة النور'), acteur: Acteur.systeme);
      await ParametresRepository(c.db).ecrire('nom_atelier', 'Atelier Blida');
      await ParametresRepository(c.db).ecrire('licence', 'CLE-SECRETE-123');

      final j = JournalErreurs()
        ..noter(
          'ecran',
          StateError('client sarl atlas industrie et مؤسسة النور refusés chez Atelier Blida par Adel Responsable'),
          StackTrace.current,
        );
      final r = await RapportErreur.creer(
        ContexteRapport(
          version: '9.9.9',
          maintenant: DateTime(2026, 12, 29, 19, 54),
          mode: 'serveur',
          langue: 'ar',
          appareilId: '0190-abcd-1234',
          db: c.db,
          sante: ResultatSante(faitLe: DateTime(2026, 12, 29), baseIntacte: true, tailleBase: 2 * 1024 * 1024, libreDonnees: _go),
          sauvegardes: const [],
          licence: const EtatLicence(statut: StatutLicence.essai, joursRestants: 12),
        ),
        description: 'Le bouton FIN ne répond pas',
        journal: j,
      );
      expect(r.reference, 'UF-1229-1954');
      expect(r.nomFichier, 'UsiFlow-rapport-UF-1229-1954.txt');
      for (final attendu in [
        '9.9.9',
        'Le bouton FIN ne répond pas',
        'intacte',
        'client : 2',
        'essai, 12 jours',
        'AUCUNE',
        'diagnostic_test.dart',
      ]) {
        expect(r.texte, contains(attendu));
      }
      for (final secret in ['atlas', 'النور', 'blida', 'adel', 'cle-secrete', 'secret123']) {
        expect(r.texte.toLowerCase(), isNot(contains(secret)), reason: secret);
      }
    });

    test('possible même quand la base ne se lit plus', () async {
      final base = File('${tmp.path}/usiflow.sqlite')..writeAsStringSync('pas une base ' * 500);
      final db = AppDatabase(NativeDatabase(base));
      final r = await RapportErreur.creer(
        ContexteRapport(version: '1', maintenant: DateTime(2026), db: db, erreurOuverture: 'SqliteException(26): file is not a database'),
        journal: JournalErreurs(),
      );
      await db.close(); // Windows : un fichier encore ouvert ne se supprime pas.
      expect(r.texte, contains('non disponible'));
      expect(r.texte, contains('file is not a database'));
      expect(r.texte, contains('(rien)'));
    });
  });
}
