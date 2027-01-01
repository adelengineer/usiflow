import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/data/repositories/plans_repository.dart';
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/serveur_local.dart';
import 'package:usiflow/network/synchronisation.dart';

import '../helpers.dart';

void main() {
  late Contexte c;
  late Directory dossier;
  late PlansRepository plans;
  late CommandesRepository commandes;
  late Acteur resp;
  late String clientId;

  final pdf = Uint8List.fromList('%PDF-1.4 plan de test'.codeUnits);
  final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3]);

  setUp(() async {
    c = await Contexte.creer();
    dossier = await Directory.systemTemp.createTemp('usiflow-plans');
    plans = PlansRepository(c.db, c.historique, dossier: dossier, horloge: c.horloge);
    commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    clientId = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: resp);
  });
  tearDown(() async {
    await c.db.close();
    await dossier.delete(recursive: true);
  });

  Future<String> nouvellePiece() async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        lignes: [const SaisieLigne(designation: 'Axe Ø40', quantite: 5)],
      ),
      acteur: resp,
      surServeur: true,
    );
    return (await commandes.pieces(id)).single.id;
  }

  test('ajout d’un plan PDF puis remplacement par une photo : indices A → B, ancien fichier gardé', () async {
    final pieceId = await nouvellePiece();
    final a = await plans.ajouter(pieceId: pieceId, nomFichier: 'Axe.PDF', contenu: pdf, acteur: resp);
    expect(a.indice, 'A');
    expect(a.typeFichier, 'pdf');
    expect(await plans.lireLocal(a), pdf);
    expect((await plans.surveillerPourPiece(pieceId).first)?.id, a.id);

    c.horloge.avancer(const Duration(minutes: 1));
    final b = await plans.ajouter(pieceId: pieceId, nomFichier: 'photo.jpg', contenu: png, acteur: resp);
    expect(b.indice, 'B');
    expect(b.typeFichier, 'image');
    expect((await plans.surveillerPourPiece(pieceId).first)!.id, b.id);
    expect(plans.fichierLocal(a)!.existsSync(), isTrue, reason: 'ancien indice conservé');

    final h = await (c.db.select(c.db.historiques)..where((e) => e.pieceId.equals(pieceId))).get();
    expect(h.map((e) => e.action), containsAll(['plan_ajoute', 'plan_remplace']));
  });

  test('format refusé, fichier vide refusé', () async {
    final pieceId = await nouvellePiece();
    await expectLater(
      plans.ajouter(pieceId: pieceId, nomFichier: 'plan.docx', contenu: pdf, acteur: resp),
      throwsA(isA<PlanException>().having((e) => e.erreur, 'erreur', ErreurPlan.formatNonSupporte)),
    );
    await expectLater(
      plans.ajouter(pieceId: pieceId, nomFichier: 'plan.pdf', contenu: Uint8List(0), acteur: resp),
      throwsA(isA<PlanException>().having((e) => e.erreur, 'erreur', ErreurPlan.fichierVide)),
    );
    expect(PlansRepository.indiceSuivant('Z'), 'ZA');
  });

  test('nouvelle commande du même article : reprend le dernier plan', () async {
    final p1 = await nouvellePiece();
    final plan = await plans.ajouter(pieceId: p1, nomFichier: 'axe.pdf', contenu: pdf, acteur: resp);
    final p2 = await nouvellePiece();
    expect((await plans.surveillerPourPiece(p2).first)?.id, plan.id);
  });

  test('une photo jointe (défaut, montage) ne devient jamais le plan de la commande suivante', () async {
    final p1 = await nouvellePiece();
    final photo = await plans.ajouter(pieceId: p1, nomFichier: 'defaut.jpg', contenu: png, joint: true, acteur: resp);
    expect(PlansRepository.estPhotoJointe(photo), isTrue);
    expect(await plans.surveillerPourPiece(await nouvellePiece()).first, isNull);

    final plan = await plans.ajouter(pieceId: p1, nomFichier: 'plan.pdf', contenu: pdf, acteur: resp);
    c.horloge.avancer(const Duration(minutes: 1));
    await plans.ajouter(pieceId: p1, nomFichier: 'defaut2.jpg', contenu: png, joint: true, acteur: resp);
    expect((await plans.surveillerPourPiece(await nouvellePiece()).first)?.id, plan.id);
    expect((await plans.dernierPourArticle(plan.articleClientId!))?.id, plan.id);
  });

  test('téléphone : reçoit la ligne du plan puis télécharge le fichier (jeton obligatoire)', () async {
    final pieceId = await nouvellePiece();
    final plan = await plans.ajouter(pieceId: pieceId, nomFichier: 'axe.pdf', contenu: pdf, acteur: resp);
    final appairage = GestionAppairage(horloge: const HorlogeSysteme());
    final http = ServeurLocal(
      db: c.db,
      appareils: AppareilsRepository(c.db, c.historique),
      parametres: ParametresRepository(c.db, horloge: c.horloge),
      appairage: appairage,
      appareilServeurId: 'srv',
      versionApp: '0.3.2',
      dossierPlans: dossier,
    );
    await http.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4);
    final tel = await baseDeTest(serveur: false);
    final client = ClientServeur(hote: '127.0.0.1', port: http.port!);
    try {
      final jeton = await client.appairer(
        code: appairage.generer().code,
        appareilId: 'tel-1',
        type: 'telephone',
        nom: 'Tour 1',
        versionSchema: tel.schemaVersion,
        versionApp: '0.3.2',
      );
      final sync = ServiceSynchronisation(db: tel, client: client, appareilId: 'tel-1', jeton: jeton, versionApp: '0.3.2');
      await sync.synchroniser();
      final recu = await (tel.select(tel.plans)..where((p) => p.id.equals(plan.id))).getSingle();
      expect(recu.indice, 'A');
      expect((await (tel.select(tel.pieces)..where((p) => p.id.equals(pieceId))).getSingle()).planId, plan.id);

      expect(await client.telechargerPlan(planId: plan.id, appareilId: 'tel-1', jeton: jeton), pdf);
      await expectLater(
        client.telechargerPlan(planId: plan.id, appareilId: 'tel-1', jeton: 'faux'),
        throwsA(isA<ReseauException>().having((e) => e.erreur, 'erreur', ErreurReseau.nonAutorise)),
      );
      await expectLater(client.telechargerPlan(planId: 'inconnu', appareilId: 'tel-1', jeton: jeton), throwsA(isA<ReseauException>()));
      await sync.arreter();
    } finally {
      client.fermer();
      await http.arreter();
      await tel.close();
    }
  });

  test('fichier CAO : joint à la pièce sans remplacer le plan affiché', () async {
    final pieceId = await nouvellePiece();
    final a = await plans.ajouter(pieceId: pieceId, nomFichier: 'axe.pdf', contenu: pdf, acteur: resp);
    final cao = await plans.ajouter(pieceId: pieceId, nomFichier: 'Axe Ø40.STEP', contenu: png, acteur: resp);
    expect(cao.typeFichier, 'cao');
    expect(cao.nomOriginal, 'Axe Ø40.STEP');
    expect((await plans.surveillerPourPiece(pieceId).first)?.id, a.id);
    expect((await plans.surveillerFichiersPiece(pieceId).first).map((f) => f.id), containsAll([a.id, cao.id]));
    // Nouvelle commande du même article : reprend le plan, pas le fichier CAO.
    final p2 = await nouvellePiece();
    expect((await plans.surveillerPourPiece(p2).first)?.id, a.id);
  });

  test('migration v2 → v3 : colonnes des fichiers joints ajoutées, données gardées', () async {
    final f = File('${dossier.path}/v2.sqlite');
    final db1 = AppDatabase(NativeDatabase(f));
    await db1.customStatement("INSERT INTO sync_etat (cle, valeur) VALUES ('test', 'ok') ON CONFLICT DO NOTHING");
    await db1.close();
    final brut = sql.sqlite3.open(f.path);
    brut.execute('DROP INDEX IF EXISTS idx_plan_piece');
    brut.execute('ALTER TABLE plan DROP COLUMN piece_id');
    brut.execute('ALTER TABLE plan DROP COLUMN nom_original');
    brut.execute('PRAGMA user_version = 2');
    brut.close();
    final db2 = AppDatabase(NativeDatabase(f));
    final cols = (await db2.customSelect('PRAGMA table_info(plan)').get()).map((r) => r.read<String>('name'));
    expect(cols, containsAll(['piece_id', 'nom_original']));
    expect((await db2.customSelect("SELECT valeur FROM sync_etat WHERE cle = 'test'").getSingle()).read<String>('valeur'), 'ok');
    await db2.close();
  });

  test('migration v3 → v4 : table des présences créée', () async {
    final f = File('${dossier.path}/v3.sqlite');
    final db1 = AppDatabase(NativeDatabase(f));
    await db1.customStatement("INSERT INTO sync_etat (cle, valeur) VALUES ('test', 'ok') ON CONFLICT DO NOTHING");
    await db1.close();
    final brut = sql.sqlite3.open(f.path);
    brut.execute('DROP TABLE presence');
    brut.execute('PRAGMA user_version = 3');
    brut.close();
    final db2 = AppDatabase(NativeDatabase(f));
    final cols = (await db2.customSelect('PRAGMA table_info(presence)').get()).map((r) => r.read<String>('name'));
    expect(cols, containsAll(['ouvrier_id', 'debut', 'fin', 'source', 'rev']));
    expect((await db2.customSelect("SELECT valeur FROM sync_etat WHERE cle = 'test'").getSingle()).read<String>('valeur'), 'ok');
    await db2.close();
  });

  test('migration v4 → v5 : temps estimé par opération', () async {
    final f = File('${dossier.path}/v4.sqlite');
    final db1 = AppDatabase(NativeDatabase(f));
    await db1.customStatement("INSERT INTO sync_etat (cle, valeur) VALUES ('test', 'ok') ON CONFLICT DO NOTHING");
    await db1.close();
    final brut = sql.sqlite3.open(f.path);
    brut.execute('ALTER TABLE operation DROP COLUMN minutes_estimees');
    brut.execute('PRAGMA user_version = 4');
    brut.close();
    final db2 = AppDatabase(NativeDatabase(f));
    final cols = (await db2.customSelect('PRAGMA table_info(operation)').get()).map((r) => r.read<String>('name'));
    expect(cols, contains('minutes_estimees'));
    await db2.close();
  });

  test('migration v5 → v6 : tables des devis', () async {
    final f = File('${dossier.path}/v5.sqlite');
    final db1 = AppDatabase(NativeDatabase(f));
    await db1.customStatement("INSERT INTO sync_etat (cle, valeur) VALUES ('test', 'ok') ON CONFLICT DO NOTHING");
    await db1.close();
    final brut = sql.sqlite3.open(f.path);
    brut.execute('DROP TABLE devis_ligne');
    brut.execute('DROP TABLE devis');
    brut.execute('PRAGMA user_version = 5');
    brut.close();
    final db2 = AppDatabase(NativeDatabase(f));
    final tables = (await db2.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get()).map((r) => r.read<String>('name'));
    expect(tables, containsAll(['devis', 'devis_ligne']));
    await db2.close();
  });
}
