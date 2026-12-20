// Jeu 3 de la simulation (2026-12-17) — cas 2 : PC Serveur et téléphone restés en v0.3.0
// (schéma 2) avec de vraies données, mis à jour directement en v0.3.32.
// Les bases de test/simulation/donnees/ ont été produites par le code v0.3.0 (commit 2e94719).
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/export/export_excel_service.dart';
import 'package:usiflow/core/sauvegarde/sauvegarde_service.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/domain/services/auth_service.dart';
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/serveur_local.dart';
import 'package:usiflow/network/synchronisation.dart';

import '../helpers.dart';

void main() {
  late Directory tmp;
  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('usiflow-j3');
    for (final f in Directory('test/simulation/donnees').listSync().whereType<File>()) {
      f.copySync('${tmp.path}/${f.uri.pathSegments.last}');
    }
  });
  tearDown(() => tmp.delete(recursive: true));

  test('J3-2 v0.3.0 → v0.3.32 : rien n’est perdu, le travail continue, le téléphone envoie sa FIN en attente', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final compteAvant = {
      'commande': 40, 'piece': 40, 'affectation': 34, 'pointage': 60, 'livraison': 12, 'livraison_ligne': 12, //
      'tarification': 12, 'controle': 22, 'utilisateur': 4, 'machine': 2,
    };
    final db = AppDatabase(NativeDatabase(File('${tmp.path}/v030-serveur.db')), clesEtrangeres: true);
    final erreursFk = await db.customSelect('PRAGMA foreign_key_check').get();
    final c = Contexte(db, maintenant: DateTime.utc(2026, 12, 18, 8));
    expect(await db.lireEtat('est_serveur'), '1');
    final version = (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version');
    final integrite = (await db.customSelect('PRAGMA integrity_check').getSingle()).data.values.first;
    final compte = {
      for (final t in compteAvant.keys) t: (await db.customSelect('SELECT COUNT(*) AS n FROM $t').getSingle()).read<int>('n'),
    };
    printOnFailure('user_version=$version intégrité=$integrite fk=${erreursFk.length} compte=$compte');
    expect(version, db.schemaVersion);
    expect(integrite, 'ok');
    expect(erreursFk, isEmpty);
    expect(compte, compteAvant, reason: 'aucune ligne perdue');

    // Connexion du responsable avec son ancien mot de passe.
    final r = await c.auth.connexionMotDePasse('admin', 'secret123');
    expect(r, isA<ConnexionReussie>());

    final flux = FluxRepository(db, c.historique, horloge: c.horloge);
    final commandes = CommandesRepository(db, c.historique, horloge: c.horloge);
    final livraisons = LivraisonsRepository(db, c.historique, flux, horloge: c.horloge);
    final encaissements = EncaissementsRepository(db, c.historique, flux, horloge: c.horloge);
    final resp = Acteur(utilisateurId: (r as ConnexionReussie).session.id, appareilId: 'srv');

    // Numérotation continue.
    final client = (await db.select(db.clients).get()).first.id;
    final nouvelle = await commandes.creer(
      SaisieCommande(clientId: client, delai: DateTime.utc(2027, 1, 5), matiereClient: true, lignes: [SaisieLigne(designation: 'Bague', quantite: 3)]),
      acteur: resp,
      surServeur: true,
    );
    final num = (await (db.select(db.commandes)..where((x) => x.id.equals(nouvelle))).getSingle()).numero;
    expect(num, 'CMD-2026-00041');

    // Les pièces de chaque étape continuent.
    final pieces = await db.select(db.pieces).get();
    final parEtape = <String, int>{};
    for (final p in pieces) {
      parEtape[p.etapeActuelle] = (parEtape[p.etapeActuelle] ?? 0) + 1;
    }
    printOnFailure('étapes après mise à jour : $parEtape');
    // Contrôle → Tarification → Livraison → Paiement → Archive sur une pièce en Contrôle.
    final enControle = pieces.firstWhere((p) => p.etapeActuelle == 'controle');
    await flux.enregistrerControle(enControle.id, quantiteControlee: enControle.quantite, acteur: resp);
    await flux.fixerPrix(enControle.id, prixUnitaire: 2500, acteur: resp);
    final bl = await livraisons.creerBl(clientId: (await (db.select(db.commandes)..where((x) => x.id.equals(enControle.commandeId))).getSingle()).clientId, quantites: {enControle.id: enControle.quantite}, surServeur: true, acteur: resp);
    expect(bl, 'BL-2026-00013', reason: 'les BL continuent après les 12 de v0.3.0');
    final blId = (await (db.select(db.livraisons)..where((x) => x.numeroBl.equals(bl))).getSingle()).id;
    await encaissements.enregistrer(livraisonId: blId, montant: 2500.0 * enControle.quantite, mode: 'especes', acteur: resp);
    expect((await flux.piece(enControle.id)).etapeActuelle, 'archive');
    // Un ancien BL de v0.3.0 (étape Paiement) s'encaisse aussi.
    final ancienBl = (await db.select(db.livraisons).get()).firstWhere((l) => l.numeroBl == 'BL-2026-00002');
    await encaissements.enregistrer(livraisonId: ancienBl.id, montant: await encaissements.montantBl(ancienBl.id), mode: 'cheque', acteur: resp);

    // Sauvegarde et export Excel sur la base mise à jour.
    final sauv = await SauvegardeService(db, dossier: Directory('${tmp.path}/sauv'), horloge: c.horloge).sauvegarder();
    expect(SauvegardeService.estIntacte(sauv.fichier), isTrue);
    final ex = await ExportExcelService(db, dossier: Directory('${tmp.path}/excel'), dossierPlans: Directory('${tmp.path}/plans'), horloge: c.horloge).exporter();
    printOnFailure('export : $ex');

    // Le téléphone v0.3.0 (7 actions non envoyées) est mis à jour à son tour.
    final parametres = ParametresRepository(db, horloge: c.horloge);
    final http = ServeurLocal(
      db: db,
      appareils: AppareilsRepository(db, c.historique),
      parametres: parametres,
      appairage: GestionAppairage(horloge: const HorlogeSysteme()),
      appareilServeurId: 'srv',
      versionApp: '0.3.32',
      horloge: c.horloge,
    );
    await http.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4);
    final info = jsonDecode(File('${tmp.path}/v030-telephone.json').readAsStringSync()) as Map<String, dynamic>;
    final tel = AppDatabase(NativeDatabase(File('${tmp.path}/v030-telephone.db')), clesEtrangeres: false);
    final enAttente = (await tel.customSelect('SELECT COUNT(*) AS n FROM sync_file_attente').getSingle()).read<int>('n');
    expect(enAttente, info['enAttente'], reason: 'la file du téléphone survit à la mise à jour');
    final sync = ServiceSynchronisation(
      db: tel,
      client: ClientServeur(hote: '127.0.0.1', port: http.port!),
      appareilId: 'tel-karim',
      jeton: info['jeton'] as String,
      versionApp: '0.3.32',
      horloge: HorlogeFixe(c.horloge.maintenant()),
    );
    await sync.synchroniser();
    await sync.synchroniser();
    final aff = await (db.select(db.affectations)..where((a) => a.id.equals(info['affectation'] as String))).getSingle();
    final pts = await (db.select(db.pointages)..where((p) => p.affectationId.equals(aff.id))).get();
    printOnFailure('téléphone : état=${sync.etat.connexion} rejets=${sync.etat.rejets} reste=${await tailleFile(tel)} '
        'affectation=${aff.statut} pointages=${pts.map((p) => p.type)}');
    expect(sync.etat.connexion, EtatConnexion.connecte);
    expect(pts.map((p) => p.type), containsAll(['debut', 'fin']), reason: 'le travail du téléphone arrive');
    expect(aff.statut, 'terminee');
    expect(await tailleFile(tel), 0);
    expect(sync.etat.rejets, 0);
    await sync.arreter();
    await http.arreter();
    await tel.close();
    await db.close();
  });
}

Future<int> tailleFile(AppDatabase db) async =>
    (await db.customSelect('SELECT COUNT(*) AS n FROM sync_file_attente').getSingle()).read<int>('n');
