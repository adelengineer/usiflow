// Jeu 3 (2026-12-17) — cas 3 : disque plein sur le PC Serveur (tmpfs de 3 Mo monté sur /tmp/plein).
// Lancer seulement si /tmp/plein existe (sinon le test est sauté).
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/sauvegarde/sauvegarde_service.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';

import '../helpers.dart';

void main() {
  final plein = Directory('/tmp/plein');
  test('J3-3 disque plein : base, sauvegarde, reprise après libération', () async {
    for (final f in plein.listSync()) {
      f.deleteSync(recursive: true);
    }
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(NativeDatabase(File('${plein.path}/usiflow.db')), clesEtrangeres: true);
    await db.activerModeServeur();
    final c = Contexte(db);
    final resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'srv');
    final client = await ClientsRepository(db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: resp);
    final commandes = CommandesRepository(db, c.historique, horloge: c.horloge);
    final sauv = SauvegardeService(db, dossier: Directory('${plein.path}/Sauvegardes'), horloge: c.horloge);
    final premiere = await sauv.sauvegarder();
    // Le disque se remplit (photos, vidéos…) : il reste ~150 Ko.
    final bourrage = File('${plein.path}/bourrage.bin');
    final libre = 3 * 1024 * 1024 - plein.listSync(recursive: true).whereType<File>().fold<int>(0, (a, f) => a + f.lengthSync());
    bourrage.writeAsBytesSync(List.filled(libre - 150 * 1024, 1));
    c.horloge.avancer(const Duration(days: 1));
    Object? erreurSauvegarde;
    try {
      await sauv.sauvegarder();
    } catch (e) {
      erreurSauvegarde = e;
    }
    final fichiers = Directory('${plein.path}/Sauvegardes').listSync().map((f) => f.uri.pathSegments.last).toList();
    // Saisie de commandes jusqu'à l'erreur.
    var creees = 0;
    Object? erreurSaisie;
    try {
      for (var i = 0; i < 2000; i++) {
        await commandes.creer(
          SaisieCommande(
            clientId: client,
            delai: DateTime.utc(2027),
            matiereClient: true,
            lignes: [SaisieLigne(designation: 'Pièce $i ${'x' * 200}', quantite: 1)],
          ),
          acteur: resp,
          surServeur: true,
        );
        creees++;
      }
    } catch (e) {
      erreurSaisie = e;
    }
    final integrite = (await db.customSelect('PRAGMA integrity_check').getSingle()).data.values.first;
    final enBase = (await db.customSelect('SELECT COUNT(*) AS n FROM commande').getSingle()).read<int>('n');
    final seq = (await db.select(db.sequences).get()).map((s) => '${s.serie}:${s.dernierNumero}').toList();
    // Place libérée : tout repart ?
    bourrage.deleteSync();
    await commandes.creer(
      SaisieCommande(clientId: client, delai: DateTime.utc(2027), matiereClient: true, lignes: [const SaisieLigne(designation: 'Après', quantite: 1)]),
      acteur: resp,
      surServeur: true,
    );
    final apres = await sauv.sauvegarder();
    // ignore: avoid_print
    print('J3-3 sauvegarde disque plein : ${erreurSauvegarde.runtimeType} ${'$erreurSauvegarde'.split('\n').first} ; fichiers=$fichiers ; '
        'commandes créées avant erreur=$creees, en base=$enBase, erreur=${erreurSaisie.runtimeType} ${'$erreurSaisie'.split('\n').first} ; '
        'intégrité=$integrite ; séquences=$seq ; après libération sauvegarde ok=${SauvegardeService.estIntacte(apres.fichier)} '
        '(première gardée=${premiere.fichier.existsSync()})');
    expect(integrite, 'ok');
    expect(enBase, creees, reason: 'aucune commande à moitié enregistrée');
    await db.close();
  }, skip: !plein.existsSync());
}
