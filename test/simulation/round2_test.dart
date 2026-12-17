// Jeu 2 de la simulation d'atelier (2026-12-17) : pannes et cas d'exploitation.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/sauvegarde/sauvegarde_service.dart';
import 'package:usiflow/data/repositories/sequences_repository.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/serveur_local.dart';

import '../helpers.dart';
import 'atelier_simule_test.dart' show Atelier, ouv;

/// Remplace la base du Serveur par une copie (restauration), même port.
Future<void> restaurer(Atelier w, File copie) async {
  final port = w.http.port!;
  await w.http.arreter();
  await w.s.db.close();
  final db = AppDatabase(NativeDatabase(copie), clesEtrangeres: true);
  await db.activerModeServeur();
  final h = w.s.horloge.maintenant();
  // Comme main() : numéros protégés + nouvelle époque.
  await SauvegardeService(db, dossier: copie.parent).appliquerProtection();
  await db.nouvelleEpoque(h);
  w.s = Contexte(db, maintenant: h);
  w.flux = FluxRepository(db, w.s.historique, horloge: w.s.horloge);
  w.atelier = AtelierRepository(db, w.s.historique, w.flux, horloge: w.s.horloge);
  w.commandes = CommandesRepository(db, w.s.historique, horloge: w.s.horloge);
  w.livraisons = LivraisonsRepository(db, w.s.historique, w.flux, horloge: w.s.horloge);
  w.encaissements = EncaissementsRepository(db, w.s.historique, w.flux, horloge: w.s.horloge);
  w.http = ServeurLocal(
    db: db,
    appareils: AppareilsRepository(db, HistoriqueRepository(db)),
    parametres: ParametresRepository(db, horloge: w.s.horloge),
    appairage: w.appairage,
    appareilServeurId: 'srv',
    versionApp: '0.3.31',
    horloge: w.s.horloge,
  );
  await w.http.demarrer(port: port, adresse: InternetAddress.loopbackIPv4);
}

void main() {
  late Atelier w;
  late Directory tmp;
  setUp(() async {
    w = Atelier();
    await w.demarrer();
    tmp = await Directory.systemTemp.createTemp('usiflow-r2');
  });
  tearDown(() async {
    await w.arreter();
    // Sous forte charge (suite complète en parallèle), un fichier -wal / -shm peut encore
    // se fermer : on réessaie le nettoyage du dossier temporaire.
    for (var i = 0; i < 10 && await tmp.exists(); i++) {
      try {
        await tmp.delete(recursive: true);
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
  });

  test('R1 PC Serveur en panne → sauvegarde de 8 h restaurée ; les téléphones ont le travail de la matinée', () async {
    final tel = await w.appareil('tel-karim', 'telephone');
    final copie = File('${tmp.path}/sauvegarde.sqlite');
    await w.s.db.customStatement('VACUUM INTO ?', [copie.path]);
    final protection = SauvegardeService(w.s.db, dossier: tmp);
    SequencesRepository.apresEmission = () => protection.ecrireProtection().catchError((Object _) {});
    addTearDown(() => SequencesRepository.apresEmission = null);
    // Matinée après la sauvegarde : commande, affectation, Karim fait DÉBUT/FIN, tout est synchronisé.
    w.avancer(const Duration(hours: 1));
    final p = await w.pieceEnFabrication(quantite: 5, designation: 'Matin');
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    await tel.synchro();
    await tel.atelier.debut(a, acteur: ouv(w, 'Karim', tel));
    w.avancer(const Duration(hours: 1));
    await tel.atelier.fin(a, quantite: 5, acteur: ouv(w, 'Karim', tel));
    await tel.synchro();
    expect((await w.flux.piece(p)).etapeActuelle, 'controle');
    // Panne du disque : restauration de la copie de 8 h.
    await protection.protectionsEcrites;
    await restaurer(w, copie);
    final p2Protection = SauvegardeService(w.s.db, dossier: tmp);
    SequencesRepository.apresEmission = () => p2Protection.ecrireProtection().catchError((Object _) {});
    // L'après-midi, le bureau crée une nouvelle commande et l'affecte à Karim.
    w.avancer(const Duration(hours: 2));
    final p2 = await w.pieceEnFabrication(quantite: 3, designation: 'Après-midi');
    final a2 = await w.atelier.affecter(pieceId: p2, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    await tel.synchro();
    final recu = await (tel.db.select(tel.db.affectations)..where((x) => x.id.equals(a2))).getSingleOrNull();
    final revSrv = await w.s.db.lireEtat('rev_courante');
    final revTel = await tel.db.lireEtat('derniere_rev_recue');
    final pieceMatin = await (w.s.db.select(w.s.db.pieces)..where((x) => x.id.equals(p))).getSingleOrNull();
    final numeros = [for (final c in await w.s.db.select(w.s.db.commandes).get()) c.numero];
    // ignore: avoid_print
    print('R1 rev Serveur=$revSrv rev reçue tél=$revTel ; affectation après-midi reçue=${recu != null} ; '
        'pièce du matin sur Serveur=${pieceMatin?.etapeActuelle} ; numéros=$numeros');
    expect(recu, isNotNull, reason: 'le téléphone doit recevoir le travail créé après la restauration');
    expect(numeros.toSet().length, numeros.length, reason: 'jamais deux commandes avec le même numéro');
    expect(pieceMatin, isNotNull, reason: 'le travail de la matinée, encore sur le téléphone, ne doit pas être perdu');
  });

  test('R2 Serveur mis à jour (nouvelle colonne) ; téléphone encore en ancienne version avec une FIN non envoyée', () async {
    final p = await w.pieceEnFabrication(quantite: 2);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final tel = await w.appareil('tel-karim', 'telephone');
    await tel.atelier.debut(a, acteur: ouv(w, 'Karim', tel));
    w.avancer(const Duration(minutes: 30));
    await tel.atelier.fin(a, quantite: 2, acteur: ouv(w, 'Karim', tel));
    // Le PC est mis à jour : une colonne de plus dans pointage et dans piece (comme toute nouvelle version).
    await w.s.db.customStatement('ALTER TABLE pointage ADD COLUMN nouvelle_info TEXT');
    await w.s.db.customStatement('ALTER TABLE piece ADD COLUMN nouvelle_info TEXT');
    Object? erreur;
    try {
      await tel.synchro();
    } catch (e) {
      erreur = e;
    }
    final fins = await (w.s.db.select(w.s.db.pointages)..where((x) => x.type.equals('fin'))).get();
    // ignore: avoid_print
    print('R2 erreur=${erreur.runtimeType} FIN reçues=${fins.length} connexion=${tel.sync.etat.connexion}');
    expect(fins, isNotEmpty, reason: 'la FIN du téléphone arrive');
    expect(erreur, isNull, reason: 'la synchro ne doit pas casser');
    expect(tel.sync.etat.miseAJourRequise, isFalse, reason: 'même version de schéma déclarée ici');
    // Un 2e cycle : le téléphone reçoit-il encore quelque chose ?
    final p2 = await w.pieceEnFabrication(quantite: 1, designation: 'Après mise à jour');
    final a2 = await w.atelier.affecter(pieceId: p2, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    try {
      await tel.synchro();
    } catch (_) {}
    expect(await (tel.db.select(tel.db.affectations)..where((x) => x.id.equals(a2))).getSingleOrNull(), isNotNull,
        reason: 'le téléphone non mis à jour reçoit encore le travail (ou un message clair « mettez à jour »)');
  });

  test('R3 téléphone mis à jour AVANT le PC : ses lignes ont une colonne inconnue du Serveur', () async {
    final p = await w.pieceEnFabrication(quantite: 2);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final tel = await w.appareil('tel-karim', 'telephone');
    await tel.db.customStatement('ALTER TABLE pointage ADD COLUMN nouvelle_info TEXT');
    await tel.atelier.debut(a, acteur: ouv(w, 'Karim', tel));
    await tel.atelier.fin(a, quantite: 2, acteur: ouv(w, 'Karim', tel));
    await tel.synchro();
    final pts = await w.s.db.select(w.s.db.pointages).get();
    // ignore: avoid_print
    print('R3 pointages reçus=${pts.length} rejets=${tel.sync.etat.rejets} en attente=${await tel.enAttente()}');
    expect(pts.length, 2, reason: 'DÉBUT et FIN ne doivent pas être perdus');
  });

  test('R8 appareil inconnu sur le Wi-Fi : essais de code d’appairage pendant que le responsable appaire un téléphone', () async {
    final vrai = w.appairage.generer().code;
    final client = ClientServeur(hote: '127.0.0.1', port: w.http.port!);
    final chrono = Stopwatch()..start();
    var essais = 0;
    var trouve = false;
    for (var i = 0; i < 1500; i++) {
      final code = i.toString().padLeft(6, '0');
      if (code == vrai) continue;
      essais++;
      try {
        await client.appairer(code: code, appareilId: 'pirate', type: 'poste_client', nom: 'X', versionSchema: w.s.db.schemaVersion, versionApp: '0.3.31');
        trouve = true;
      } on ReseauException catch (_) {}
    }
    final parSeconde = essais / (chrono.elapsedMilliseconds / 1000);
    // Le vrai code marche-t-il encore après 1500 essais ratés ?
    var encoreValide = false;
    try {
      await client.appairer(code: vrai, appareilId: 'pirate', type: 'poste_client', nom: 'X', versionSchema: w.s.db.schemaVersion, versionApp: '0.3.31');
      encoreValide = true;
    } on ReseauException catch (_) {}
    client.fermer();
    final minutes = 1000000 / parSeconde / 60;
    // ignore: avoid_print
    print('R8 ${parSeconde.toStringAsFixed(0)} essais/s → tous les codes en ${minutes.toStringAsFixed(1)} min (code valable 10 min) ; '
        'vrai code encore accepté après 1500 erreurs=$encoreValide');
    expect(trouve, isFalse);
    expect(encoreValide, isFalse, reason: 'après trop d’erreurs le code doit être bloqué');
  });
}
