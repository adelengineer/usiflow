// Simulation d'un atelier complet : 1 Serveur (HTTP réel en boucle locale),
// postes clients et téléphones avec leur propre base, horloges indépendantes,
// coupures réseau (= pas de synchro), erreurs humaines.
// Chaque test décrit le comportement ATTENDU ; un échec = bug trouvé.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/envoi.dart';
import 'package:usiflow/network/serveur_local.dart';
import 'package:usiflow/network/synchronisation.dart';

import '../helpers.dart';

/// Un appareil de l'atelier (poste client ou téléphone) avec SA base et SON horloge.
class Appareil {
  Appareil(this.id, this.type, this.db, this.horloge, this.sync) {
    // Comme dans l'application : les dépôts travaillent à l'heure du Serveur.
    final horloge = sync.horloge;
    historique = HistoriqueRepository(db, horloge: horloge);
    flux = FluxRepository(db, historique, horloge: horloge);
    atelier = AtelierRepository(db, historique, flux, horloge: horloge);
    commandes = CommandesRepository(db, historique, horloge: horloge);
    clients = ClientsRepository(db, historique, horloge: horloge);
    encaissements = EncaissementsRepository(db, historique, flux, horloge: horloge);
  }
  final String id;
  final String type;
  final AppDatabase db;
  final HorlogeFixe horloge;
  final ServiceSynchronisation sync;
  late final HistoriqueRepository historique;
  late final FluxRepository flux;
  late final AtelierRepository atelier;
  late final CommandesRepository commandes;
  late final ClientsRepository clients;
  late final EncaissementsRepository encaissements;
  Future<int> synchro() => sync.synchroniser();
  Future<int> enAttente() => FileEnvoi(db).taille();
}

class Atelier {
  late Contexte s;
  late ServeurLocal http;
  late GestionAppairage appairage;
  late FluxRepository flux;
  late AtelierRepository atelier;
  late CommandesRepository commandes;
  late LivraisonsRepository livraisons;
  late EncaissementsRepository encaissements;
  late Acteur resp;
  late String clientId;
  final ouvriers = <String, String>{};
  final machines = <String, String>{};
  final appareils = <Appareil>[];

  Future<void> demarrer({AppDatabase? base}) async {
    s = base == null ? await Contexte.creer() : Contexte(base);
    resp = Acteur(utilisateurId: await s.creerAdmin(), appareilId: 'srv');
    for (final n in ['Karim', 'Yacine', 'Sofiane', 'Amine']) {
      ouvriers[n] = await s.creerOuvrier(n, pin: '1111');
    }
    final m = MachinesRepository(s.db, s.historique, horloge: s.horloge);
    for (final n in ['T1', 'T2', 'F1']) {
      machines[n] = await m.creer(
        SaisieMachine(nom: n, type: 'Tour CN', ouvrierIds: ouvriers.values.toSet()),
        acteur: resp,
      );
    }
    flux = FluxRepository(s.db, s.historique, horloge: s.horloge);
    atelier = AtelierRepository(s.db, s.historique, flux, horloge: s.horloge);
    commandes = CommandesRepository(s.db, s.historique, horloge: s.horloge);
    livraisons = LivraisonsRepository(s.db, s.historique, flux, horloge: s.horloge);
    encaissements = EncaissementsRepository(s.db, s.historique, flux, horloge: s.horloge);
    clientId = await ClientsRepository(
      s.db,
      s.historique,
      horloge: s.horloge,
    ).creer(const SaisieClient(societe: 'Sonatrach'), acteur: resp);
    final parametres = ParametresRepository(s.db, horloge: s.horloge);
    await parametres.ecrire('nom_atelier', 'Atelier simulé');
    appairage = GestionAppairage(horloge: const HorlogeSysteme());
    http = ServeurLocal(
      db: s.db,
      appareils: AppareilsRepository(s.db, s.historique),
      parametres: parametres,
      appairage: appairage,
      appareilServeurId: 'srv',
      versionApp: '0.3.30',
      horloge: s.horloge,
    );
    await http.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4);
  }

  Future<Appareil> appareil(String id, String type, {Duration decalage = Duration.zero, int? port}) async {
    final db = await baseDeTest(serveur: false);
    final client = ClientServeur(hote: '127.0.0.1', port: http.port!);
    final jeton = await client.appairer(
      code: appairage.generer().code,
      appareilId: id,
      type: type,
      nom: id,
      versionSchema: db.schemaVersion,
      versionApp: '0.3.30',
    );
    final h = HorlogeFixe(s.horloge.maintenant().add(decalage));
    final reseau = port == null ? client : ClientServeur(hote: '127.0.0.1', port: port); // à travers un mauvais réseau
    final sync = ServiceSynchronisation(db: db, client: reseau, appareilId: id, jeton: jeton, versionApp: '0.3.30', horloge: HorlogePartagee(h));
    final a = Appareil(id, type, db, h, sync);
    await a.synchro();
    appareils.add(a);
    return a;
  }

  /// Fait passer le temps partout (chaque appareil garde son décalage).
  void avancer(Duration d) {
    s.horloge.avancer(d);
    for (final a in appareils) {
      a.horloge.avancer(d);
    }
  }

  Future<void> toutSynchroniser() async {
    for (var i = 0; i < 2; i++) {
      for (final a in appareils) {
        await a.synchro();
      }
    }
  }

  /// Commande créée sur le Serveur, amenée jusqu'en Fabrication (matière client).
  Future<String> pieceEnFabrication({int quantite = 10, String designation = 'Axe'}) async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2027, 1, 10),
        matiereClient: true,
        lignes: [SaisieLigne(designation: designation, quantite: quantite)],
      ),
      acteur: resp,
      surServeur: true,
    );
    final p = (await commandes.pieces(id)).single.id;
    while ((await flux.piece(p)).etapeActuelle != 'fabrication') {
      await flux.avancer(p, acteur: resp);
    }
    return p;
  }

  Future<void> arreter() async {
    for (final a in appareils) {
      await a.sync.arreter();
      await a.db.close();
    }
    await http.arreter();
    await s.db.close();
  }
}

Acteur ouv(Atelier w, String nom, Appareil tel) => Acteur(utilisateurId: w.ouvriers[nom], appareilId: tel.id);

void main() {
  late Atelier w;
  setUp(() async {
    w = Atelier();
    await w.demarrer();
  });
  tearDown(() => w.arreter());

  // ----------------------------------------------------------------- B1
  test('B1 partage 6+4 sur deux machines, deux téléphones hors ligne → la pièce doit arriver au Contrôle', () async {
    final p = await w.pieceEnFabrication(quantite: 10);
    final a1 = await w.atelier.affecter(
      pieceId: p,
      machineId: w.machines['T1']!,
      ouvrierId: w.ouvriers['Karim']!,
      quantite: 6,
      acteur: w.resp,
    );
    final a2 = await w.atelier.affecter(
      pieceId: p,
      machineId: w.machines['T2']!,
      ouvrierId: w.ouvriers['Yacine']!,
      quantite: 4,
      acteur: w.resp,
    );
    final t1 = await w.appareil('tel-karim', 'telephone');
    final t2 = await w.appareil('tel-yacine', 'telephone');
    // Wi-Fi coupé : chacun travaille hors ligne.
    await t1.atelier.debut(a1, acteur: ouv(w, 'Karim', t1));
    await t2.atelier.debut(a2, acteur: ouv(w, 'Yacine', t2));
    w.avancer(const Duration(hours: 2));
    await t1.atelier.fin(a1, quantite: 6, acteur: ouv(w, 'Karim', t1));
    w.avancer(const Duration(minutes: 5));
    await t2.atelier.fin(a2, quantite: 4, acteur: ouv(w, 'Yacine', t2));
    // Wi-Fi revient.
    await w.toutSynchroniser();
    final piece = await w.flux.piece(p);
    final ops = await w.flux.operations(p);
    printOnFailure('Serveur : étape=${piece.etapeActuelle} faite=${piece.quantiteFaite} ops=${ops.map((o) => o.statut)}');
    expect(piece.quantiteFaite, 10, reason: 'les 6 + 4 sont faites');
    expect(ops.every((o) => o.statut == 'terminee'), isTrue, reason: 'opération terminée');
    expect(piece.etapeActuelle, 'controle', reason: 'les deux FIN sont arrivées : la pièce doit passer au Contrôle');
  });

  // ----------------------------------------------------------------- B2
  test('B2 FIN sur le téléphone hors ligne + même fiche papier saisie au PC → quantité comptée deux fois ?', () async {
    final p = await w.pieceEnFabrication(quantite: 5);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final t = await w.appareil('tel-karim', 'telephone');
    await t.atelier.debut(a, acteur: ouv(w, 'Karim', t));
    w.avancer(const Duration(hours: 1));
    await t.atelier.fin(a, quantite: 5, acteur: ouv(w, 'Karim', t));
    // Le téléphone n'a pas de réseau ; le bureau voit la fiche papier et la saisit.
    final debutH = w.s.horloge.maintenant().subtract(const Duration(hours: 1));
    await w.atelier.saisirFiche(a, debut: debutH, fin: w.s.horloge.maintenant(), quantite: 5, acteur: w.resp);
    await w.toutSynchroniser();
    final fins = await (w.s.db.select(
      w.s.db.pointages,
    )..where((x) => x.affectationId.equals(a) & x.type.equals('fin') & x.supprime.equals(false))).get();
    final piece = await w.flux.piece(p);
    printOnFailure('FIN actives=${fins.length} quantiteFaite=${piece.quantiteFaite}');
    expect(fins.length, 1, reason: 'une seule FIN valide pour la même affectation');
    // Temps réel : pas doublé.
    expect(await w.flux.tempsReelMinutes(p), lessThanOrEqualTo(61));
  });

  // ----------------------------------------------------------------- B3
  test('B3 le bureau retire une affectation pendant que l’ouvrier (hors ligne) l’a déjà commencée et finie', () async {
    final p = await w.pieceEnFabrication(quantite: 3);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final t = await w.appareil('tel-karim', 'telephone');
    await t.atelier.debut(a, acteur: ouv(w, 'Karim', t));
    w.avancer(const Duration(minutes: 30));
    await t.atelier.fin(a, quantite: 3, acteur: ouv(w, 'Karim', t));
    // Bureau (ne voit rien) : retire puis réaffecte à Yacine sur T2.
    w.avancer(const Duration(minutes: 1));
    await w.atelier.retirer(a, acteur: w.resp);
    final a2 = await w.atelier.affecter(pieceId: p, machineId: w.machines['T2']!, ouvrierId: w.ouvriers['Yacine']!, acteur: w.resp);
    await w.toutSynchroniser();
    final af = await (w.s.db.select(w.s.db.affectations)..where((x) => x.id.equals(a))).getSingle();
    final af2 = await (w.s.db.select(w.s.db.affectations)..where((x) => x.id.equals(a2))).getSingle();
    final piece = await w.flux.piece(p);
    final local = await (t.db.select(t.db.affectations)..where((x) => x.id.equals(a))).getSingle();
    printOnFailure(
      'Serveur: a1=${af.statut} a2=${af2.statut} etape=${piece.etapeActuelle} faite=${piece.quantiteFaite}; tél: a1=${local.statut}',
    );
    // Attendu : le Serveur voit que les 3 pièces sont faites (FIN reçue) et ne laisse pas
    // Yacine refaire les mêmes 3 pièces ; au minimum une alerte.
    final alertes = await w.s.db.select(w.s.db.notificationsAtelier).get();
    expect(af.statut == 'terminee' || alertes.isNotEmpty, isTrue, reason: 'conflit visible au bureau');
    expect(local.statut, af.statut, reason: 'téléphone et Serveur d’accord');
    expect(alertes.map((a) => a.texte), contains('travail_sur_retiree'));
  });

  // ----------------------------------------------------------------- B4
  test('B4 horloge du téléphone en retard de 20 min : sa FIN hors ligne est-elle gardée ?', () async {
    final p = await w.pieceEnFabrication(quantite: 2);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final t = await w.appareil('tel-karim', 'telephone', decalage: const Duration(minutes: -20));
    await t.atelier.debut(a, acteur: ouv(w, 'Karim', t));
    await t.synchro();
    w.avancer(const Duration(minutes: 10));
    // Le bureau met la pièce en tête de file d'une autre machine (rang) — petite modif de l'affectation.
    await w.atelier.mettreEnPremier(a, acteur: w.resp);
    w.avancer(const Duration(minutes: 5));
    await t.atelier.fin(a, quantite: 2, acteur: ouv(w, 'Karim', t));
    await w.toutSynchroniser();
    final af = await (w.s.db.select(w.s.db.affectations)..where((x) => x.id.equals(a))).getSingle();
    final piece = await w.flux.piece(p);
    printOnFailure('Serveur: affectation=${af.statut} étape=${piece.etapeActuelle}');
    expect(af.statut, 'terminee', reason: 'la FIN réelle doit gagner sur un simple changement de rang');
    expect(piece.etapeActuelle, 'controle');
  });

  // ----------------------------------------------------------------- H : horloges fausses
  for (final decalage in const [Duration(minutes: -20), Duration(hours: -26), Duration(hours: 5)]) {
    test('H1 DÉBUT au PC, FIN sur un téléphone décalé de ${decalage.inMinutes} min : terminé, 10 min comptées', () async {
      final p = await w.pieceEnFabrication(quantite: 2);
      final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
      final t = await w.appareil('tel-karim', 'telephone', decalage: decalage);
      await w.atelier.demarrerBureau(a, heure: w.s.horloge.maintenant(), acteur: w.resp);
      await t.synchro();
      w.avancer(const Duration(minutes: 10));
      await t.atelier.fin(a, quantite: 2, acteur: ouv(w, 'Karim', t));
      await w.toutSynchroniser();
      final af = await (w.s.db.select(w.s.db.affectations)..where((x) => x.id.equals(a))).getSingle();
      expect(af.statut, 'terminee');
      expect((await w.flux.piece(p)).etapeActuelle, 'controle');
      final pts = await (w.s.db.select(w.s.db.pointages)..orderBy([(x) => OrderingTerm.asc(x.horodatage)])).get();
      expect(pts.map((x) => x.type), ['debut', 'fin']);
      expect(pts.last.horodatage.difference(pts.first.horodatage), const Duration(minutes: 10));
    });
  }

  test('H2 poste client en retard de 20 min : sa modification faite APRÈS celle du PC est gardée', () async {
    final poste = await w.appareil('poste-1', 'poste_client', decalage: const Duration(minutes: -20));
    final clients = ClientsRepository(w.s.db, w.s.historique, horloge: w.s.horloge);
    await clients.modifier(w.clientId, const SaisieClient(societe: 'Sonatrach Blida'), acteur: w.resp);
    await poste.synchro();
    w.avancer(const Duration(minutes: 5));
    await poste.clients.modifier(w.clientId, const SaisieClient(societe: 'Sonatrach Alger'), acteur: Acteur(appareilId: poste.id));
    await poste.synchro();
    final c = await (w.s.db.select(w.s.db.clients)..where((x) => x.id.equals(w.clientId))).getSingle();
    expect(c.societe, 'Sonatrach Alger');
  });

  test('H3 téléphone dont l’heure est réparée hors ligne entre DÉBUT et FIN : la FIN reste après le DÉBUT, à vérifier', () async {
    final p = await w.pieceEnFabrication(quantite: 2);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final t = await w.appareil('tel-karim', 'telephone');
    t.horloge.avancer(const Duration(hours: 2)); // heure changée à la main, hors ligne
    await t.atelier.debut(a, acteur: ouv(w, 'Karim', t));
    t.horloge.avancer(const Duration(hours: -2)); // puis remise
    w.avancer(const Duration(minutes: 30));
    await t.atelier.fin(a, quantite: 2, acteur: ouv(w, 'Karim', t));
    await w.toutSynchroniser();
    final af = await (w.s.db.select(w.s.db.affectations)..where((x) => x.id.equals(a))).getSingle();
    expect(af.statut, 'terminee');
    final fin = await (w.s.db.select(w.s.db.pointages)..where((x) => x.type.equals('fin'))).getSingle();
    expect(fin.aVerifier, isTrue);
  });

  // ----------------------------------------------------------------- B5
  test('B5 deux postes clients hors ligne encaissent le même BL → paiement en double ?', () async {
    final p = await w.pieceEnFabrication(quantite: 2);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    await w.atelier.saisirFiche(
      a,
      debut: w.s.horloge.maintenant().subtract(const Duration(hours: 1)),
      fin: w.s.horloge.maintenant(),
      quantite: 2,
      acteur: w.resp,
    );
    await w.flux.enregistrerControle(p, quantiteControlee: 2, acteur: w.resp);
    while ((await w.flux.piece(p)).etapeActuelle == 'controle') {
      await w.flux.avancer(p, acteur: w.resp);
    }
    await w.flux.fixerPrix(p, prixUnitaire: 5000, acteur: w.resp);
    while ((await w.flux.piece(p)).etapeActuelle != 'livraison') {
      await w.flux.avancer(p, acteur: w.resp);
    }
    await w.livraisons.creerBl(clientId: w.clientId, quantites: {p: 2}, surServeur: true, acteur: w.resp);
    final bl = (await w.s.db.select(w.s.db.livraisons).get()).single.id;
    final caisse = await w.appareil('poste-caisse', 'poste_client');
    final compta = await w.appareil('poste-compta', 'poste_client');
    // Réseau coupé ; chacun encaisse le même BL de 10 000 DA.
    await caisse.encaissements.enregistrer(
      livraisonId: bl,
      montant: 10000,
      mode: 'especes',
      acteur: const Acteur(appareilId: 'poste-caisse'),
    );
    await compta.encaissements.enregistrer(
      livraisonId: bl,
      montant: 10000,
      mode: 'especes',
      acteur: const Acteur(appareilId: 'poste-compta'),
    );
    await w.toutSynchroniser();
    final paye = await w.encaissements.payeBl(bl);
    final alertes = await w.s.db.select(w.s.db.notificationsAtelier).get();
    printOnFailure('payé sur Serveur = $paye DA pour un BL de 10000 DA ; alertes=${alertes.length}');
    expect(paye, 10000, reason: 'le BL est payé une seule fois');
    expect(await w.encaissements.creditClient(w.clientId), 10000, reason: 'le reste devient du crédit client');
    expect(alertes.map((a) => a.type), contains('conflit_synchro'), reason: 'le bureau est prévenu');
    final total = (await w.s.db.select(w.s.db.paiements).get()).fold<double>(0, (a, p) => a + p.montant);
    expect(total, 20000, reason: 'aucun argent perdu');
  });

  test('BL encaissé hors ligne mais annulé entre-temps sur le PC Serveur → la pièce reste à livrer, l’argent en crédit', () async {
    final p = await w.pieceEnFabrication(quantite: 2);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    await w.atelier.saisirFiche(
      a,
      debut: w.s.horloge.maintenant().subtract(const Duration(hours: 1)),
      fin: w.s.horloge.maintenant(),
      quantite: 2,
      acteur: w.resp,
    );
    await w.flux.enregistrerControle(p, quantiteControlee: 2, acteur: w.resp);
    while ((await w.flux.piece(p)).etapeActuelle == 'controle') {
      await w.flux.avancer(p, acteur: w.resp);
    }
    await w.flux.fixerPrix(p, prixUnitaire: 5000, acteur: w.resp);
    while ((await w.flux.piece(p)).etapeActuelle != 'livraison') {
      await w.flux.avancer(p, acteur: w.resp);
    }
    await w.livraisons.creerBl(clientId: w.clientId, quantites: {p: 2}, surServeur: true, acteur: w.resp);
    final bl = (await w.s.db.select(w.s.db.livraisons).get()).single.id;
    final caisse = await w.appareil('poste-caisse', 'poste_client');
    await caisse.encaissements.enregistrer(
      livraisonId: bl,
      montant: 10000,
      mode: 'especes',
      acteur: const Acteur(appareilId: 'poste-caisse'),
    );
    await w.livraisons.annulerBl(bl, motif: 'erreur', acteur: w.resp);
    w.avancer(const Duration(minutes: 5));
    await w.toutSynchroniser();
    final x = await w.flux.piece(p);
    expect((x.etapeActuelle, x.quantiteAcceptee, x.quantiteLivree), ('livraison', 2, 0));
    expect((await caisse.flux.piece(p)).etapeActuelle, 'livraison', reason: 'le poste voit la même chose');
    expect(await w.encaissements.creditClient(w.clientId), 10000, reason: 'aucun argent perdu');
    await w.livraisons.creerBl(clientId: w.clientId, quantites: {p: 2}, surServeur: true, acteur: w.resp);
    expect((await w.flux.piece(p)).etapeActuelle, 'archive', reason: 'le crédit paie le nouveau BL tout seul');
    expect(await w.encaissements.creditClient(w.clientId), 0);
  });

  // ----------------------------------------------------------------- B6
  test('B6 poste client hors ligne toute la journée (> 500 lignes) : rien ne doit être rejeté', () async {
    final poste = await w.appareil('poste-bureau', 'poste_client');
    final acteur = const Acteur(appareilId: 'poste-bureau');
    final cli = await poste.clients.creer(const SaisieClient(societe: 'ENIEM'), acteur: acteur);
    final ids = <String>[];
    for (var i = 0; i < 150; i++) {
      poste.horloge.avancer(const Duration(minutes: 1));
      ids.add(
        await poste.commandes.creer(
          SaisieCommande(
            clientId: cli,
            delai: DateTime.utc(2027, 2, 1),
            matiereClient: true,
            lignes: [for (var j = 0; j < 3; j++) SaisieLigne(designation: 'Pièce $i-$j', quantite: 5)],
          ),
          acteur: acteur,
          surServeur: false,
        ),
      );
    }
    // En fin de journée on corrige le téléphone du client (le client « remonte » en fin de file).
    poste.horloge.avancer(const Duration(minutes: 1));
    await poste.clients.modifier(
      cli,
      const SaisieClient(societe: 'ENIEM', telephone: '0555 00 00 00'),
      acteur: acteur,
    );
    final attente = await poste.enAttente();
    await poste.synchro();
    // ignore: avoid_print
    print('B6 lignes en attente=$attente rejets=${poste.sync.etat.rejets}');
    final cmdSrv = await (w.s.db.select(w.s.db.commandes)..where((c) => c.clientId.equals(cli))).get();
    expect(poste.sync.etat.rejets, 0, reason: 'aucune ligne perdue');
    expect(cmdSrv.length, 150, reason: 'les 150 commandes arrivent au Serveur');
  });

  // ----------------------------------------------------------------- B7
  test('B7 deux postes créent une commande hors ligne au même moment → numéros définitifs distincts', () async {
    final p1 = await w.appareil('poste-1', 'poste_client');
    final p2 = await w.appareil('poste-2', 'poste_client');
    for (final p in [p1, p2]) {
      await p.commandes.creer(
        SaisieCommande(
          clientId: w.clientId,
          delai: DateTime.utc(2027, 1, 5),
          matiereClient: true,
          lignes: const [SaisieLigne(designation: 'Bague', quantite: 2)],
        ),
        acteur: Acteur(appareilId: p.id),
        surServeur: false,
      );
    }
    await w.toutSynchroniser();
    final nums = [for (final c in await w.s.db.select(w.s.db.commandes).get()) c.numero];
    expect(nums.whereType<String>().toSet().length, 2, reason: 'deux numéros définitifs distincts : $nums');
    for (final p in [p1, p2]) {
      final local = [for (final c in await p.db.select(p.db.commandes).get()) c.numero];
      expect(local.toSet(), nums.toSet(), reason: '${p.id} reçoit les numéros définitifs');
    }
  });

  // ----------------------------------------------------------------- B8
  test('B8 retour arrière au PC (Fabrication → Achats) pendant que le téléphone hors ligne pointe DÉBUT', () async {
    final p = await w.pieceEnFabrication(quantite: 4);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['F1']!, ouvrierId: w.ouvriers['Sofiane']!, acteur: w.resp);
    final t = await w.appareil('tel-sofiane', 'telephone');
    // Bureau : erreur, la matière n'est pas là → retour arrière.
    w.avancer(const Duration(minutes: 2));
    await w.flux.reculer(p, motifTexte: 'matière absente', acteur: w.resp);
    // Téléphone hors ligne : Sofiane voit toujours le travail et appuie DÉBUT puis FIN.
    w.avancer(const Duration(minutes: 1));
    await t.atelier.debut(a, acteur: ouv(w, 'Sofiane', t));
    w.avancer(const Duration(minutes: 40));
    await t.atelier.fin(a, quantite: 4, acteur: ouv(w, 'Sofiane', t));
    await w.toutSynchroniser();
    final piece = await w.flux.piece(p);
    final af = await (w.s.db.select(w.s.db.affectations)..where((x) => x.id.equals(a))).getSingle();
    final alertes = await w.s.db.select(w.s.db.notificationsAtelier).get();
    // ignore: avoid_print
    print('B8 Serveur : étape=${piece.etapeActuelle} affectation=${af.statut} faite=${piece.quantiteFaite} alertes=${alertes.length}');
    // Cohérence minimale : pas de pièce « terminée sur machine » dans une étape antérieure sans alerte.
    expect(
      !(af.statut == 'terminee' && piece.etapeActuelle != 'fabrication' && piece.etapeActuelle != 'controle') || alertes.isNotEmpty,
      isTrue,
    );
  });

  // ----------------------------------------------------------------- B9
  test('B9 deux téléphones (relève) : Karim FIN partielle, Amine prend la relève hors ligne', () async {
    final p = await w.pieceEnFabrication(quantite: 10);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final tk = await w.appareil('tel-karim', 'telephone');
    await tk.atelier.debut(a, acteur: ouv(w, 'Karim', tk));
    await tk.synchro();
    final ta = await w.appareil('tel-amine', 'telephone');
    w.avancer(const Duration(hours: 8));
    // Fin de poste : Amine prend la relève sur son téléphone, hors ligne, Karim déclare 6 faites.
    final nouvelle = await ta.atelier.prendreReleve(a, quantiteFaitePrecedent: 6, acteur: ouv(w, 'Amine', ta));
    w.avancer(const Duration(hours: 4));
    await ta.atelier.fin(nouvelle!, quantite: 4, acteur: ouv(w, 'Amine', ta));
    await w.toutSynchroniser();
    final piece = await w.flux.piece(p);
    printOnFailure('Serveur : étape=${piece.etapeActuelle} faite=${piece.quantiteFaite} rejets=${ta.sync.etat.rejets}');
    expect(ta.sync.etat.rejets, 0);
    expect(piece.quantiteFaite, 10);
    expect(piece.etapeActuelle, 'controle');
  });

  // ----------------------------------------------------------------- B10
  test('B10 coupure pendant l’envoi : le Serveur a appliqué mais la réponse est perdue → renvoi', () async {
    final poste = await w.appareil('poste-1', 'poste_client');
    await poste.commandes.creer(
      SaisieCommande(
        clientId: w.clientId,
        delai: DateTime.utc(2027, 1, 5),
        matiereClient: true,
        lignes: const [SaisieLigne(designation: 'Bague', quantite: 2)],
      ),
      acteur: const Acteur(appareilId: 'poste-1'),
      surServeur: false,
    );
    final lot = await FileEnvoi(poste.db).lot(500);
    final r = RecepteurEnvois(w.s.db);
    await r.appliquer(lot, appareilId: 'poste-1', typeAppareil: 'poste_client'); // réponse perdue
    await poste.synchro(); // renvoi complet
    final cmd = await w.s.db.select(w.s.db.commandes).get();
    final seq = await w.s.db.select(w.s.db.sequences).get();
    // ignore: avoid_print
    print(
      'B10 commandes=${cmd.map((c) => c.numero)} rejets=${poste.sync.etat.rejets} sequences=${seq.map((x) => '${x.serie}:${x.dernierNumero}')}',
    );
    expect(cmd.length, 1);
    expect(poste.sync.etat.rejets, 0);
  });

  // ----------------------------------------------------------------- B11
  test('B11 contrôle au PC pendant que le téléphone hors ligne annule sa FIN (FIN par erreur)', () async {
    final p = await w.pieceEnFabrication(quantite: 3);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final t = await w.appareil('tel-karim', 'telephone');
    await t.atelier.debut(a, acteur: ouv(w, 'Karim', t));
    w.avancer(const Duration(minutes: 20));
    await t.atelier.fin(a, quantite: 3, acteur: ouv(w, 'Karim', t));
    await t.synchro();
    // Contrôle accepte au bureau…
    w.avancer(const Duration(minutes: 5));
    await w.flux.enregistrerControle(p, quantiteControlee: 3, acteur: w.resp);
    // …pendant que le téléphone (réseau coupé) annule la FIN.
    await t.atelier.annulerFin(a, acteur: ouv(w, 'Karim', t));
    w.avancer(const Duration(minutes: 1));
    await w.toutSynchroniser();
    final piece = await w.flux.piece(p);
    final af = await (w.s.db.select(w.s.db.affectations)..where((x) => x.id.equals(a))).getSingle();
    final pl = await (t.db.select(t.db.pieces)..where((x) => x.id.equals(p))).getSingle();
    // ignore: avoid_print
    print(
      'B11 Serveur : étape=${piece.etapeActuelle} affectation=${af.statut} acceptée=${piece.quantiteAcceptee} ; tél étape=${pl.etapeActuelle}',
    );
    expect(
      !(af.statut == 'en_cours' && piece.etapeActuelle != 'fabrication'),
      isTrue,
      reason: 'pas de machine « en cours » sur une pièce déjà contrôlée',
    );
  });
}
