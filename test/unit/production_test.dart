import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/devis_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/journee_repository.dart';
import 'package:usiflow/data/repositories/performance_repository.dart';
import 'package:usiflow/data/repositories/listes_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/matieres_repository.dart';
import 'package:usiflow/data/repositories/sequences_repository.dart';
import 'package:usiflow/data/repositories/stock_repository.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';
import 'package:usiflow/data/repositories/tarification_repository.dart';

import '../helpers.dart';

void main() {
  late Contexte c;
  late FluxRepository flux;
  late CommandesRepository commandes;
  late AtelierRepository atelier;
  late LivraisonsRepository livraisons;
  late String clientId;
  late String karim;
  late String tour;
  late Acteur resp;
  late Acteur ouvrier;

  setUp(() async {
    c = await Contexte.creer();
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
    livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    karim = await c.creerOuvrier('Karim');
    ouvrier = Acteur(utilisateurId: karim, appareilId: 'tel');
    clientId = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: resp);
    tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
      acteur: resp,
    );
  });
  tearDown(() => c.db.close());

  Future<String> nouvelleCommande({bool matiereClient = false, int quantite = 10}) async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        matiereClient: matiereClient,
        lignes: [SaisieLigne(designation: 'Axe Ø40', quantite: quantite, reference: 'AX-40')],
      ),
      acteur: resp,
      surServeur: true,
    );
    return (await commandes.pieces(id)).single.id;
  }

  Future<String> etape(String pieceId) async => (await flux.piece(pieceId)).etapeActuelle;

  test('numérotation définitive sur le Serveur : CMD-2026-00001 et pièce -01', () async {
    final p = await nouvelleCommande();
    final piece = await flux.piece(p);
    expect(piece.numero, 'CMD-2026-00001-01');
    await nouvelleCommande();
    final liste = await commandes.surveiller().first;
    expect(liste.map((x) => x.numeroAffiche), ['CMD-2026-00002', 'CMD-2026-00001']);
    expect(liste.first.piecesALaCommande, 1);
    expect((await commandes.articlesDuClient(clientId)).single.designation, 'Axe Ø40', reason: 'mémorisé pour les suggestions');
  });

  test('commande hors ligne : numéro provisoire, puis définitif donné par le Serveur', () async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        lignes: const [SaisieLigne(designation: 'X', quantite: 1)],
      ),
      acteur: const Acteur(appareilId: 'abcd-1234'),
      surServeur: false,
    );
    var cmd = await (c.db.select(c.db.commandes)..where((x) => x.id.equals(id))).getSingle();
    expect(cmd.numero, isNull);
    expect(cmd.numeroProvisoire, 'CMD-PROV-ABCD-1');
    await NumerotationServeur(c.db, horloge: c.horloge).completer();
    cmd = await (c.db.select(c.db.commandes)..where((x) => x.id.equals(id))).getSingle();
    expect(cmd.numero, 'CMD-2026-00001');
    expect((await commandes.pieces(id)).single.numero, 'CMD-2026-00001-01');
  });

  test('saisies invalides refusées', () async {
    Future<void> essai(SaisieCommande s) => commandes.creer(s, acteur: resp, surServeur: true);
    final d = DateTime.utc(2026, 12, 20);
    await expectLater(essai(SaisieCommande(clientId: clientId, delai: d, lignes: const [])), throwsA(isA<CommandeException>()));
    await expectLater(
      essai(
        SaisieCommande(
          clientId: clientId,
          delai: d,
          lignes: const [SaisieLigne(designation: 'X', quantite: 0)],
        ),
      ),
      throwsA(isA<CommandeException>()),
    );
    await expectLater(
      essai(
        SaisieCommande(
          clientId: clientId,
          delai: DateTime.utc(2026, 1, 1),
          lignes: const [SaisieLigne(designation: 'X', quantite: 1)],
        ),
      ),
      throwsA(isA<CommandeException>()),
    );
  });

  test('parcours complet : commande → … → archive, avec rejet, retouche et livraison partielle', () async {
    final p = await nouvelleCommande();
    expect(await etape(p), 'commande');
    await flux.avancer(p, acteur: resp);
    expect(await etape(p), 'ingenieur');

    await flux.definirPreparation(
      p,
      operations: const [(description: 'Tournage', typeMachine: 'Tour CN')],
      brut: 'Ø45 × 120',
      acteur: resp,
    );
    await flux.avancer(p, acteur: resp);
    expect(await etape(p), 'achats');

    // Achats : impossible d'avancer sans quantité achetée.
    await expectLater(
      flux.avancer(p, acteur: resp),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.achatObligatoire)),
    );
    await flux.confirmerAchat(p, quantite: 12.5, fournisseur: 'Métal Blida', acteur: resp);
    expect(await etape(p), 'fabrication');

    // Affectation
    final aAffecter = await atelier.surveillerAAffecter().first;
    expect(aAffecter.single.piece.id, p);
    expect(aAffecter.single.operation, 'Tournage');
    final af = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    expect(await atelier.surveillerAAffecter().first, isEmpty);
    final files = await atelier.surveillerFiles().first;
    expect(files.single.travaux.single.numero, 'CMD-2026-00001-01');

    // Téléphone : Début, Pause (motif), Reprise, Fin
    final travaux = await atelier.surveillerTravauxOuvrier(karim).first;
    expect(travaux.single.affectation.id, af);
    await atelier.debut(af, acteur: ouvrier);
    await expectLater(atelier.debut(af, acteur: ouvrier), throwsA(isA<FluxException>()));
    c.horloge.avancer(const Duration(minutes: 30));
    final panne = (await ListesRepository(c.db, c.historique).motifs(TypeMotif.pause)).first;
    await atelier.pause(af, motifId: panne.id, acteur: ouvrier);
    expect((await atelier.surveillerTravauxOuvrier(karim).first).single.enPause, isTrue);
    c.horloge.avancer(const Duration(minutes: 10));
    await atelier.debut(af, acteur: ouvrier); // reprise
    c.horloge.avancer(const Duration(minutes: 20));
    await atelier.fin(af, quantite: 10, acteur: ouvrier);
    expect(await etape(p), 'controle');
    expect((await flux.piece(p)).quantiteFaite, 10);
    expect(await flux.tempsReelMinutes(p), 50, reason: '30 + 20 min, la pause ne compte pas');
    expect(await atelier.surveillerTravauxOuvrier(karim).first, isEmpty);

    // Contrôle : rejet sans motif refusé ; rejet de 2 → retour en Fabrication.
    await expectLater(
      flux.enregistrerControle(p, quantiteControlee: 10, quantiteRejetee: 2, acteur: resp),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.motifObligatoire)),
    );
    final rejet = (await ListesRepository(c.db, c.historique).motifs(TypeMotif.rejet)).first;
    await flux.enregistrerControle(p, quantiteControlee: 10, quantiteRejetee: 2, motifId: rejet.id, acteur: resp);
    expect(await etape(p), 'fabrication');
    expect((await flux.piece(p)).quantiteAcceptee, 8);
    final rejetee = (await atelier.surveillerAAffecter().first).single;
    expect(rejetee.rejetee, isTrue);

    // Retouche des 2 pièces, puis contrôle conforme.
    final af2 = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    final aff2 = await (c.db.select(c.db.affectations)..where((x) => x.id.equals(af2))).getSingle();
    expect(aff2.retouche, isTrue);
    expect(aff2.quantite, 2);
    await atelier.debut(af2, acteur: ouvrier);
    await atelier.fin(af2, quantite: 2, acteur: ouvrier);
    expect(await etape(p), 'controle');
    await flux.enregistrerControle(p, quantiteControlee: 2, acteur: resp);
    expect(await etape(p), 'tarification');

    // Tarification : prix obligatoire
    await expectLater(flux.avancer(p, acteur: resp), throwsA(isA<FluxException>()));
    await flux.fixerPrix(p, prixUnitaire: 1800, acteur: resp);
    expect(await etape(p), 'livraison');

    // Livraison partielle (6), puis le reste (4).
    expect((await livraisons.surveillerALivrer().first).single.disponible, 10);
    final bl1 = await livraisons.creerBl(clientId: clientId, quantites: {p: 6}, surServeur: true, acteur: resp);
    expect(bl1, 'BL-2026-00001');
    expect(await etape(p), 'livraison');
    await expectLater(
      livraisons.creerBl(clientId: clientId, quantites: {p: 5}, surServeur: true, acteur: resp),
      throwsA(isA<FluxException>()),
    );
    await livraisons.creerBl(clientId: clientId, quantites: {p: 4}, surServeur: true, acteur: resp);
    expect(await etape(p), 'paiement');
    final bons = await livraisons.surveillerBons().first;
    expect(bons.map((b) => b.livraison.numeroBl), containsAll(['BL-2026-00001', 'BL-2026-00002']));
    expect(bons.firstWhere((b) => b.livraison.numeroBl == bl1).montant, 6 * 1800);

    // Carte glissée vers l'archive sans paiement : refusé. Soldée : archivée.
    await expectLater(flux.avancer(p, acteur: resp), throwsA(isA<FluxException>()));
    await flux.avancer(p, acteur: resp, details: {'solde': true});
    final fin = await flux.piece(p);
    expect(fin.etapeActuelle, 'archive');
    expect(fin.statut, 'archivee');

    // Toute l'histoire est lisible.
    final evts = await SuiviRepository(c.db).surveillerHistorique(p).first;
    expect(evts.length, greaterThan(10));
  });

  test('matière fournie par le client : Achats sauté', () async {
    final p = await nouvelleCommande(matiereClient: true);
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    expect(await etape(p), 'fabrication');
  });

  test('retour arrière : motif obligatoire, achat annulé (jamais supprimé)', () async {
    final p = await nouvelleCommande();
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    await flux.confirmerAchat(p, quantite: 3, acteur: resp);
    await expectLater(
      flux.reculer(p, acteur: resp),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.motifObligatoire)),
    );
    await flux.reculer(p, motifTexte: 'Acheté par erreur', acteur: resp);
    expect(await etape(p), 'achats');
    final achats = await c.db.select(c.db.achats).get();
    expect(achats.single.statut, 'annule');
    await expectLater(flux.avancer(p, acteur: resp), throwsA(isA<FluxException>()));
  });

  test('« Passer sans temps » : la pièce sort de Fabrication marquée temps non saisi', () async {
    final p = await nouvelleCommande(matiereClient: true);
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    await expectLater(flux.avancer(p, acteur: resp), throwsA(isA<FluxException>()));
    await flux.avancer(p, acteur: resp, sansTemps: true);
    final piece = await flux.piece(p);
    expect(piece.etapeActuelle, 'controle');
    expect(piece.tempsNonSaisi, isTrue);
  });

  test('étape non utilisée sautée (Tarification masquée)', () async {
    final listes = ListesRepository(c.db, c.historique);
    final t = (await listes.etapes()).firstWhere((e) => e.code == 'tarification');
    await listes.definirVisible(t.id, false, acteur: resp);
    final p = await nouvelleCommande(matiereClient: true);
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp, sansTemps: true);
    await flux.enregistrerControle(p, quantiteControlee: 10, acteur: resp);
    expect(await etape(p), 'livraison');
  });

  test('affectation : ouvrier non habilité ou machine en panne refusés ; « en premier »', () async {
    final p = await nouvelleCommande(matiereClient: true);
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    final yacine = await c.creerOuvrier('Yacine', pin: '2222');
    await expectLater(
      atelier.affecter(pieceId: p, machineId: tour, ouvrierId: yacine, acteur: resp),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.ouvrierNonHabilite)),
    );
    final machines = MachinesRepository(c.db, c.historique);
    await machines.definirEnPanne(tour, true, acteur: resp);
    await expectLater(
      atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.machineEnPanne)),
    );
    await machines.definirEnPanne(tour, false, acteur: resp);

    final a1 = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    final p2 = await nouvelleCommande(matiereClient: true);
    await flux.avancer(p2, acteur: resp);
    await flux.avancer(p2, acteur: resp);
    final a2 = await atelier.affecter(pieceId: p2, machineId: tour, ouvrierId: karim, acteur: resp, enPremier: true);
    final file = (await atelier.surveillerFiles().first).single.travaux;
    expect(file.map((t) => t.affectation.id), [a2, a1]);
    await atelier.retirer(a2, acteur: resp);
    expect((await atelier.surveillerAAffecter().first).single.piece.id, p2);
  });

  test('temps réel : calcul pur', () {
    final t0 = DateTime.utc(2026, 12, 12, 8);
    expect(
      FluxRepository.calculerMinutes([
        ('a', 'debut', t0),
        ('a', 'pause', t0.add(const Duration(minutes: 15))),
        ('a', 'reprise', t0.add(const Duration(minutes: 45))),
        ('a', 'fin', t0.add(const Duration(minutes: 60))),
        ('b', 'debut', t0),
        ('b', 'fin', t0.add(const Duration(minutes: 5))),
      ]),
      35,
    );
  });

  test('fiche papier : temps compté pour l’ouvrier de la fiche, heures vérifiées', () async {
    final p = await nouvelleCommande(quantite: 4);
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    await flux.confirmerAchat(p, quantite: 2, acteur: resp);
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    final d = DateTime.utc(2026, 12, 10, 8);
    await expectLater(
      atelier.saisirFiche(a, debut: d, fin: d, quantite: 4, acteur: resp),
      throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.heuresInvalides)),
    );
    await atelier.saisirFiche(a, debut: d, fin: d.add(const Duration(minutes: 95)), quantite: 4, acteur: resp);
    expect(await etape(p), 'controle');
    expect(await flux.tempsReelMinutes(p), 95);
    final pts = await c.db.select(c.db.pointages).get();
    expect(pts.map((x) => x.ouvrierId).toSet(), {karim}, reason: 'saisi par le responsable, mais temps de Karim');
  });

  test('numérotation : reprise d’un carnet existant, jamais vers le bas', () async {
    final seq = SequencesRepository(c.db, horloge: c.horloge);
    expect(await seq.definirDernier('CMD', annee: 2026, valeur: 154), isTrue);
    expect(await seq.definirDernier('CMD', annee: 2026, valeur: 100), isFalse);
    final p = await nouvelleCommande();
    expect((await flux.piece(p)).numero, 'CMD-2026-00155-01');
  });

  test('matières : nom obligatoire et unique, désactivation sans suppression', () async {
    final m = MatieresRepository(c.db, c.historique, horloge: c.horloge);
    final id = await m.enregistrer(nom: '42CrMo4', forme: 'rond', prixUnitaire: 420, acteur: resp);
    await expectLater(
      m.enregistrer(nom: ' 42crmo4 ', acteur: resp),
      throwsA(isA<MatiereException>().having((e) => e.erreur, 'e', ErreurMatiere.nomPris)),
    );
    await expectLater(m.enregistrer(nom: '  ', acteur: resp), throwsA(isA<MatiereException>()));
    await m.definirActive(id, false, acteur: resp);
    expect(await m.surveiller().first, isEmpty);
    expect((await m.surveiller(inclureInactives: true).first).single.prixUnitaire, 420);
  });

  test('tarification : calcul pur documenté (DA, minutes, DA/h, %)', () {
    final p = PropositionPrix.calculer(
      methode: const MethodeTarif(margePct: 20),
      temps: const [TempsMachine('Tour CN 1', 90, 1500), TempsMachine('Fraiseuse', 30, null)],
      prixAchats: const [3000, null],
      coutsExterieurs: const [500],
      quantite: 10,
    );
    // 90 / 60 × 1500 = 2250 ; matière 3000 ; ext 500 → 5750 × 1,20 = 6900 → 690 / pièce.
    expect(p.coutTemps, 2250);
    expect(p.cout, 5750);
    expect(p.total, closeTo(6900, 1e-9));
    expect(p.unitaire, closeTo(690, 1e-9));
    expect(p.manques, {ManqueTarif.tauxMachine, ManqueTarif.prixMatiere});
    final client = PropositionPrix.calculer(
      methode: const MethodeTarif(margePct: 20, matiere: false),
      temps: const [],
      prixAchats: const [100],
      coutsExterieurs: const [],
      quantite: 1,
      margeClientPct: 5,
    );
    expect(client.margePct, 5, reason: 'la marge du client remplace celle de la méthode');
    expect(client.coutMatiere, 0);
  });

  test('tarification : proposition depuis les pointages, versionnée, gardée avec le prix', () async {
    final tarif = TarificationRepository(c.db, c.historique, horloge: c.horloge);
    final p = await nouvelleCommande(quantite: 2);
    expect(await tarif.proposer(p), isNull, reason: 'sans méthode : prix manuel');
    expect(await tarif.enregistrerMethode(const MethodeTarif(margePct: 10), acteur: resp), 1);
    expect(await tarif.enregistrerMethode(const MethodeTarif(margePct: 25), acteur: resp), 2);
    await (c.db.update(c.db.machines)..where((m) => m.id.equals(tour))).write(const MachinesCompanion(tauxHoraire: Value(1200)));
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    await flux.confirmerAchat(p, quantite: 2, prix: 800, acteur: resp);
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 60));
    await atelier.fin(a, quantite: 2, acteur: ouvrier);
    await flux.enregistrerControle(p, quantiteControlee: 2, acteur: resp);
    final prop = (await tarif.proposer(p))!;
    // (60/60 × 1200 + 800) × 1,25 / 2 = 1250
    expect(prop.unitaire, closeTo(1250, 1e-9));
    final m = (await tarif.methodeActive())!;
    await flux.fixerPrix(
      p,
      prixUnitaire: 1300,
      prixPropose: prop.unitaire,
      methodeId: m.id,
      methodeVersion: m.version,
      detail: prop.toJson(),
      acteur: resp,
    );
    final t = await c.db.select(c.db.tarifications).getSingle();
    expect(t.methodeVersion, 2);
    expect(t.prixPropose, closeTo(1250, 1e-9));
    expect(t.prixFinal, 1300);
  });

  Future<String> affectee() async {
    final p = await nouvelleCommande();
    await flux.avancer(p, acteur: resp);
    await flux.definirPreparation(p, operations: const [(description: 'Tournage', typeMachine: 'Tour CN')], acteur: resp);
    await flux.avancer(p, acteur: resp);
    await flux.confirmerAchat(p, quantite: 1, acteur: resp);
    return atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
  }

  test('journée : début, fin refusée pendant un travail, fin, présence du jour', () async {
    final j = JourneeRepository(c.db, c.historique, horloge: c.horloge);
    final debut = c.horloge.maintenant();
    await j.commencerJournee(karim, acteur: ouvrier);
    await expectLater(
      j.commencerJournee(karim, acteur: ouvrier),
      throwsA(isA<JourneeException>().having((e) => e.erreur, 'e', ErreurJournee.dejaCommencee)),
    );
    final af = await affectee();
    await atelier.debut(af, acteur: ouvrier);
    await expectLater(
      j.terminerJournee(karim, acteur: ouvrier),
      throwsA(isA<JourneeException>().having((e) => e.erreur, 'e', ErreurJournee.travailEnCours)),
    );
    c.horloge.avancer(const Duration(hours: 2));
    await atelier.fin(af, quantite: 10, acteur: ouvrier);
    await j.terminerJournee(karim, acteur: ouvrier);
    expect(await j.journeeOuverte(karim), isNull);
    final pr = (await j.presencesDuJour(debut)).single;
    expect(pr.nom, 'Karim');
    expect(pr.present, isFalse);
    expect(pr.duree, const Duration(hours: 2));
    await expectLater(
      j.terminerJournee(karim, acteur: ouvrier),
      throwsA(isA<JourneeException>().having((e) => e.erreur, 'e', ErreurJournee.pasCommencee)),
    );
  });

  test('journée ouverte automatiquement au premier DÉBUT ; arrêts du jour par motif', () async {
    final j = JourneeRepository(c.db, c.historique, horloge: c.horloge);
    final jour = c.horloge.maintenant();
    final af = await affectee();
    await atelier.debut(af, acteur: ouvrier);
    final ouverte = await j.journeeOuverte(karim);
    expect(ouverte?.source, 'automatique');
    final motifs = await ListesRepository(c.db, c.historique).motifs(TypeMotif.pause);
    c.horloge.avancer(const Duration(minutes: 30));
    await atelier.pause(af, motifId: motifs[0].id, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 15));
    await atelier.debut(af, acteur: ouvrier); // reprise
    c.horloge.avancer(const Duration(minutes: 30));
    await atelier.pause(af, motifId: motifs[1].id, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 5));
    await atelier.debut(af, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 10));
    await atelier.pause(af, motifId: motifs[0].id, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 20)); // arrêt encore en cours
    final a = await j.arretsDuJour(jour);
    expect(a.arrets, hasLength(3));
    expect(a.arrets.last.enCours, isTrue);
    expect(a.total, const Duration(minutes: 40));
    expect(a.parMotif.first.motif?.id, motifs[0].id);
    expect(a.parMotif.first.duree, const Duration(minutes: 35));
    expect(a.parMotif.first.nombre, 2);
    expect(a.parOuvrier.single.libelleBrut, 'Karim');
    expect(a.parMachine.single.libelleBrut, 'Tour CN 1');
    expect(a.arrets.first.pieceNumero, 'CMD-2026-00001-01');
    // Jour sans arrêt
    expect((await j.arretsDuJour(jour.subtract(const Duration(days: 1)))).arrets, isEmpty);
  });

  test('alertes de délai : rien, puis « bientôt », puis en retard ; archivée → plus d’alerte', () async {
    final suivi = SuiviRepository(c.db, horloge: c.horloge);
    final p = await nouvelleCommande(); // délai 20/12
    expect(await suivi.surveillerAlertesDelai(joursAvant: 2).first, isEmpty);
    c.horloge.valeur = DateTime.utc(2026, 12, 19, 8);
    final bientot = await suivi.surveillerAlertesDelai(joursAvant: 2).first;
    expect(bientot.single.piece.id, p);
    expect(bientot.single.delai.isAfter(c.horloge.maintenant()), isTrue);
    expect(await suivi.surveillerAlertesDelai(joursAvant: 0).first, isEmpty);
    c.horloge.valeur = DateTime.utc(2026, 12, 21, 8);
    expect((await suivi.surveillerAlertesDelai(joursAvant: 0).first).single.piece.id, p);
    await (c.db.update(c.db.pieces)..where((x) => x.id.equals(p))).write(const PiecesCompanion(etapeActuelle: Value('livraison')));
    expect(await suivi.surveillerAlertesDelai(joursAvant: 2).first, isEmpty);
  });

  test('estimé vs réel et TRS : formules vérifiées à la main', () async {
    final perf = PerformanceRepository(c.db, horloge: c.horloge);
    final debutJour = c.horloge.maintenant();
    final p = await nouvelleCommande(quantite: 10);
    await flux.avancer(p, acteur: resp);
    // 6 min estimées par pièce → 60 min pour 10 pièces.
    await flux.definirPreparation(
      p,
      operations: const [(description: 'Tournage', typeMachine: 'Tour CN')],
      minutesEstimees: const [6],
      acteur: resp,
    );
    await flux.avancer(p, acteur: resp);
    await flux.confirmerAchat(p, quantite: 1, acteur: resp);
    final af = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    final motif = (await ListesRepository(c.db, c.historique).motifs(TypeMotif.pause)).first;
    await atelier.debut(af, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 40));
    await atelier.pause(af, motifId: motif.id, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 20));
    await atelier.debut(af, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 35));
    await atelier.fin(af, quantite: 10, acteur: ouvrier);
    await flux.enregistrerControle(p, quantiteControlee: 10, quantiteRejetee: 1, motifTexte: 'cote', acteur: resp);

    final er = await perf.estimeReel(p);
    expect(er.minutesEstimees, 60);
    expect(er.minutesReelles, 75);
    expect(er.ecartPct, closeTo(25, 1e-9));

    final t = (await perf.trs(debutJour, debutJour.add(const Duration(days: 1)))).single;
    expect(t.marche, const Duration(minutes: 75));
    expect(t.arret, const Duration(minutes: 20));
    expect(t.disponibilite, closeTo(75 / 95, 1e-9));
    expect(t.performance, closeTo(60 / 75, 1e-9));
    expect(t.qualite, closeTo(0.9, 1e-9));
    expect(t.trs, closeTo(75 / 95 * 60 / 75 * 0.9, 1e-9));
  });

  test('devis depuis les temps réels : base, prix, numéro DEV, conversion en commande', () async {
    // Taux horaire du tour : 1 200 DA/h ; marge client 25 %.
    await (c.db.update(c.db.machines)..where((m) => m.id.equals(tour))).write(const MachinesCompanion(tauxHoraire: Value(1200)));
    await (c.db.update(c.db.clients)..where((x) => x.id.equals(clientId))).write(const ClientsCompanion(margePct: Value(25)));
    final p = await nouvelleCommande(quantite: 10); // « Axe Ø40 »
    await flux.avancer(p, acteur: resp);
    await flux.definirPreparation(p, operations: const [(description: 'Tournage', typeMachine: 'Tour CN')], acteur: resp);
    await flux.avancer(p, acteur: resp);
    await flux.confirmerAchat(p, quantite: 5, prix: 3000, acteur: resp);
    final af = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(af, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 50));
    await atelier.fin(af, quantite: 10, acteur: ouvrier);

    final devis = DevisRepository(c.db, c.historique, horloge: c.horloge);
    final s = await devis.suggerer('  axe ø40 ', clientId: clientId);
    expect(s.references, hasLength(1));
    expect(s.minutesParPiece, 5); // 50 min / 10
    expect(s.coutTempsParPiece, 100); // 50 / 60 × 1200 / 10
    expect(s.matiereParPiece, 300); // 3000 / 10
    expect(s.margePct, 25);
    expect(s.prixUnitaire, closeTo((100 + 300) * 1.25, 1e-9));
    expect((await devis.suggerer('Inconnue', clientId: clientId)).prixUnitaire, isNull);
    // Une trempe payée dehors entre dans le prix proposé (1000 DA / 10 pièces) ; annulée, elle n'y est pas.
    for (final (statut, cout) in [('recu', 1000.0), ('annule', 9000.0)]) {
      await c.db
          .into(c.db.sousTraitances)
          .insert(
            SousTraitancesCompanion.insert(
              pieceId: s.references.single.pieceId,
              fournisseur: 'Trempe',
              dateSortie: c.horloge.maintenant(),
              cout: Value(cout),
              statut: Value(statut),
            ),
          );
    }
    final avec = await devis.suggerer('Axe Ø40', clientId: clientId);
    expect(avec.exterieurParPiece, 100);
    expect(avec.prixUnitaire, closeTo((100 + 300 + 100) * 1.25, 1e-9));

    final id = await devis.creer(
      clientId: clientId,
      lignes: [SaisieLigneDevis(designation: 'Axe Ø40', quantite: 20, prixUnitaire: s.prixUnitaire!)],
      surServeur: true,
      acteur: resp,
    );
    final d = await devis.detail(id);
    expect(d.devis.numero, 'DEV-2026-00001');
    expect(d.totalHt, closeTo(500 * 20, 1e-9));
    await expectLater(devis.creer(clientId: clientId, lignes: const [], surServeur: true, acteur: resp), throwsA(isA<DevisException>()));

    final cmd = await devis.convertirEnCommande(id, delai: DateTime.utc(2026, 12, 30), surServeur: true, acteur: resp);
    expect((await commandes.pieces(cmd)).single.quantite, 20);
    expect((await devis.detail(id)).devis.statut, 'accepte');
    await expectLater(
      devis.convertirEnCommande(id, delai: DateTime.utc(2026, 12, 30), surServeur: true, acteur: resp),
      throwsA(isA<DevisException>()),
    );
  });

  // ------------------------------------------------------------------ Partage sur plusieurs machines
  group('partage d’une opération sur plusieurs machines', () {
    late String yacine;
    late String tour2;
    late Acteur ouvrier2;

    setUp(() async {
      yacine = await c.creerOuvrier('Yacine', pin: '2222');
      ouvrier2 = Acteur(utilisateurId: yacine, appareilId: 'tel2');
      tour2 = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
        SaisieMachine(nom: 'Tour CN 2', type: 'Tour CN', ouvrierIds: {yacine}),
        acteur: resp,
      );
    });

    Future<String> enFabrication({int quantite = 10}) async {
      final p = await nouvelleCommande(matiereClient: true, quantite: quantite);
      await flux.definirPreparation(p, operations: const [(description: 'Tournage', typeMachine: 'Tour CN')], acteur: resp);
      await flux.avancer(p, acteur: resp);
      await flux.avancer(p, acteur: resp);
      expect(await etape(p), 'fabrication');
      return p;
    }

    test('calculs purs : partage égal et reste', () {
      expect(AtelierRepository.partagerEgal(500, 2), [250, 250]);
      expect(AtelierRepository.partagerEgal(500, 3), [167, 167, 166]);
      expect(AtelierRepository.partagerEgal(0, 3), isEmpty);
      expect(
        AtelierRepository.calculerReste(quantitePiece: 500, quantiteAcceptee: 0, retouche: false, engageNormal: 250, engageRetouche: 0),
        250,
      );
      expect(
        AtelierRepository.calculerReste(quantitePiece: 10, quantiteAcceptee: 6, retouche: true, engageNormal: 10, engageRetouche: 1),
        3,
      );
      expect(
        AtelierRepository.calculerReste(quantitePiece: 10, quantiteAcceptee: 0, retouche: false, engageNormal: 12, engageRetouche: 0),
        0,
      );
    });

    test('6 + 4 en même temps : deux files, l’opération finit avec la dernière machine', () async {
      final p = await enFabrication();
      final ids = await atelier.affecterPlusieurs(
        pieceId: p,
        lignes: [
          LigneAffectation(machineId: tour, ouvrierId: karim, quantite: 6),
          LigneAffectation(machineId: tour2, ouvrierId: yacine, quantite: 4),
        ],
        acteur: resp,
      );
      expect(ids, hasLength(2));
      expect(await atelier.surveillerAAffecter().first, isEmpty, reason: 'toute la quantité a une machine');
      final files = {for (final f in await atelier.surveillerFiles().first) f.machine.id: f.travaux};
      expect(files[tour]!.single.affectation.quantite, 6);
      expect(files[tour2]!.single.affectation.quantite, 4);

      // Les deux travaillent en même temps.
      await atelier.debut(ids[0], acteur: ouvrier);
      await atelier.debut(ids[1], acteur: ouvrier2);
      c.horloge.avancer(const Duration(minutes: 40));
      await atelier.fin(ids[1], quantite: 4, acteur: ouvrier2);
      expect(await etape(p), 'fabrication', reason: 'Tour CN 1 travaille encore');
      expect(await atelier.surveillerAAffecter().first, isEmpty, reason: 'rien à réaffecter');
      c.horloge.avancer(const Duration(minutes: 20));
      await atelier.fin(ids[0], quantite: 6, acteur: ouvrier);
      expect(await etape(p), 'controle');
      expect((await flux.piece(p)).quantiteFaite, 10);
      expect(await flux.tempsReelMinutes(p), 100, reason: '40 min (Tour 2) + 60 min (Tour 1) : temps machine additionnés');
    });

    test('affectation partielle : le reste attend dans « À affecter », jamais plus que le reste', () async {
      final p = await enFabrication();
      await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, quantite: 6, acteur: resp);
      final reste = (await atelier.surveillerAAffecter().first).single;
      expect(reste.reste, 4);
      expect(reste.partielle, isTrue);
      expect(reste.affectationsActives, 1);
      await expectLater(
        atelier.affecter(pieceId: p, machineId: tour2, ouvrierId: yacine, quantite: 5, acteur: resp),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.depasseReste)),
      );
      final a2 = await atelier.affecter(pieceId: p, machineId: tour2, ouvrierId: yacine, acteur: resp);
      expect(
        (await (c.db.select(c.db.affectations)..where((x) => x.id.equals(a2))).getSingle()).quantite,
        4,
        reason: 'par défaut : le reste',
      );
      expect(await atelier.surveillerAAffecter().first, isEmpty);
      await expectLater(
        atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.dejaAffectee)),
      );
    });

    test('partage refusé en entier : même machine deux fois, total trop grand', () async {
      final p = await enFabrication();
      await expectLater(
        atelier.affecterPlusieurs(
          pieceId: p,
          lignes: [
            LigneAffectation(machineId: tour, ouvrierId: karim, quantite: 5),
            LigneAffectation(machineId: tour, ouvrierId: karim, quantite: 5),
          ],
          acteur: resp,
        ),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.machineEnDouble)),
      );
      await expectLater(
        atelier.affecterPlusieurs(
          pieceId: p,
          lignes: [
            LigneAffectation(machineId: tour, ouvrierId: karim, quantite: 6),
            LigneAffectation(machineId: tour2, ouvrierId: yacine, quantite: 6),
          ],
          acteur: resp,
        ),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.depasseReste)),
      );
      // Ouvrier non habilité sur la 2e machine : la 1re ligne n'est pas créée non plus.
      await expectLater(
        atelier.affecterPlusieurs(
          pieceId: p,
          lignes: [
            LigneAffectation(machineId: tour, ouvrierId: karim, quantite: 5),
            LigneAffectation(machineId: tour2, ouvrierId: karim, quantite: 5),
          ],
          acteur: resp,
        ),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.ouvrierNonHabilite)),
      );
      expect(await c.db.select(c.db.affectations).get(), isEmpty);
    });

    test('une machine fait moins que prévu : la différence revient dans « À affecter »', () async {
      final p = await enFabrication();
      final ids = await atelier.affecterPlusieurs(
        pieceId: p,
        lignes: [
          LigneAffectation(machineId: tour, ouvrierId: karim, quantite: 5),
          LigneAffectation(machineId: tour2, ouvrierId: yacine, quantite: 5),
        ],
        acteur: resp,
      );
      for (final id in ids) {
        await atelier.debut(id, acteur: resp);
      }
      await atelier.fin(ids[0], quantite: 5, acteur: resp);
      await atelier.fin(ids[1], quantite: 3, acteur: resp);
      expect(await etape(p), 'fabrication');
      final reste = (await atelier.surveillerAAffecter().first).single;
      expect(reste.reste, 2);
      final a3 = await atelier.affecter(pieceId: p, machineId: tour2, ouvrierId: yacine, acteur: resp);
      await atelier.debut(a3, acteur: resp);
      await atelier.fin(a3, quantite: 2, acteur: resp);
      expect(await etape(p), 'controle');
      expect((await flux.piece(p)).quantiteFaite, 10);
    });

    test('retouche partagée : 4 rejetées → 2 + 2, retour au contrôle quand les deux ont fini', () async {
      final p = await enFabrication();
      final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
      await atelier.debut(a, acteur: resp);
      await atelier.fin(a, quantite: 10, acteur: resp);
      final rejet = (await ListesRepository(c.db, c.historique).motifs(TypeMotif.rejet)).first;
      c.horloge.avancer(const Duration(minutes: 5));
      await flux.enregistrerControle(p, quantiteControlee: 10, quantiteRejetee: 4, motifId: rejet.id, acteur: resp);
      expect(await etape(p), 'fabrication');
      expect((await atelier.surveillerAAffecter().first).single.reste, 4);
      final ids = await atelier.affecterPlusieurs(
        pieceId: p,
        lignes: [
          LigneAffectation(machineId: tour, ouvrierId: karim, quantite: 2),
          LigneAffectation(machineId: tour2, ouvrierId: yacine, quantite: 2),
        ],
        acteur: resp,
      );
      final lignes = await (c.db.select(c.db.affectations)..where((x) => x.id.isIn(ids))).get();
      expect(lignes.every((x) => x.retouche), isTrue);
      for (final id in ids) {
        await atelier.debut(id, acteur: resp);
      }
      await atelier.fin(ids[0], quantite: 2, acteur: resp);
      expect(await etape(p), 'fabrication');
      await atelier.fin(ids[1], quantite: 2, acteur: resp);
      expect(await etape(p), 'controle');
    });
  });

  // ------------------------------------------------------------------ Matière : stock et/ou achat
  group('matière du stock et/ou achetée', () {
    Future<String> auxAchats() async {
      final p = await nouvelleCommande();
      await flux.avancer(p, acteur: resp);
      await flux.avancer(p, acteur: resp);
      expect(await etape(p), 'achats');
      return p;
    }

    test('tout du stock : une ligne « stock », la pièce passe en Fabrication', () async {
      final p = await auxAchats();
      await flux.confirmerAchat(p, quantiteStock: 1.2, unite: 'm', prixStock: 900, acteur: resp);
      expect(await etape(p), 'fabrication');
      final a = (await c.db.select(c.db.achats).get()).single;
      expect(a.origine, 'stock');
      expect(a.quantite, 1.2);
      expect(a.fournisseur, isNull);
      expect(a.prix, 900);
      expect((await SuiviRepository(c.db).surveillerMatierePiece(p).first).single.id, a.id);
    });

    test('stock + achat : deux lignes, les deux valeurs comptent dans le coût matière', () async {
      final p = await auxAchats();
      await flux.confirmerAchat(
        p,
        quantiteStock: 2,
        quantite: 1,
        unite: 'm',
        fournisseur: ' Métal Blida ',
        prix: 1500,
        prixStock: 2800,
        acteur: resp,
      );
      final lignes = await (c.db.select(c.db.achats)..orderBy([(x) => OrderingTerm.asc(x.origine)])).get();
      expect(lignes.map((x) => (x.origine, x.quantite, x.fournisseur, x.prix)), [
        ('achat', 1.0, 'Métal Blida', 1500.0),
        ('stock', 2.0, null, 2800.0),
      ]);
      expect(lignes.fold<double>(0, (t, x) => t + (x.prix ?? 0)), 4300);
    });

    test('rien de saisi ou négatif : refusé ; retour arrière annule stock et achat', () async {
      final p = await auxAchats();
      await expectLater(
        flux.confirmerAchat(p, acteur: resp),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.provenanceInvalide)),
      );
      await expectLater(
        flux.confirmerAchat(p, quantite: -1, quantiteStock: 2, acteur: resp),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.quantiteInvalide)),
      );
      await flux.confirmerAchat(p, quantiteStock: 2, quantite: 1, acteur: resp);
      await flux.reculer(p, motifTexte: 'Erreur de saisie', acteur: resp);
      expect((await c.db.select(c.db.achats).get()).map((x) => x.statut), everyElement('annule'));
      expect(await SuiviRepository(c.db).surveillerMatierePiece(p).first, isEmpty);
    });
  });

  // ------------------------------------------------------------------ Magasin (stock)
  group('magasin : articles, entrées, sorties, inventaire', () {
    late StockRepository stock;
    setUp(() => stock = StockRepository(c.db, c.historique, horloge: c.horloge));

    test('article : dimension obligatoire, pas de doublon ; disponible = Σ mouvements', () async {
      await expectLater(
        stock.enregistrer(dimension: '  ', acteur: resp),
        throwsA(isA<StockException>().having((e) => e.erreur, 'e', ErreurStock.dimensionVide)),
      );
      final id = await stock.enregistrer(dimension: 'Ø50', unite: 'm', emplacement: 'Rack A', acteur: resp);
      await expectLater(
        stock.enregistrer(dimension: 'ø50 ', unite: 'm', acteur: resp),
        throwsA(isA<StockException>().having((e) => e.erreur, 'e', ErreurStock.doublon)),
      );
      expect(
        await stock.enregistrer(dimension: 'Ø50', unite: 'kg', acteur: resp),
        isNot(id),
        reason: 'autre unité = autre article',
      );
      await stock.entree(id, quantite: 0.1, origine: 'initial', acteur: resp);
      await stock.entree(id, quantite: 0.2, origine: 'reste', acteur: resp);
      expect(await stock.disponible(id), 0.3, reason: 'arrondi au millième');
      await expectLater(
        stock.sortie(id, quantite: 0.5, acteur: resp),
        throwsA(isA<StockException>().having((e) => e.erreur, 'e', ErreurStock.insuffisant)),
      );
      await stock.sortie(id, quantite: 0.3, acteur: resp);
      expect(await stock.disponible(id), 0);
      await expectLater(stock.entree(id, quantite: 0, acteur: resp), throwsA(isA<StockException>()));
    });

    test('inventaire : l’écart est écrit, jamais un écrasement', () async {
      final id = await stock.enregistrer(dimension: 'Plat 40×10', acteur: resp);
      await stock.entree(id, quantite: 6, origine: 'initial', acteur: resp);
      expect(await stock.inventaire(id, quantiteComptee: 4.5, acteur: resp), -1.5);
      expect(await stock.disponible(id), 4.5);
      expect(await stock.inventaire(id, quantiteComptee: 4.5, acteur: resp), 0);
      final mvts = await stock.surveillerMouvements(id).first;
      expect(mvts.map((m) => m.mouvement.origine), ['inventaire', 'initial']);
    });

    test('Achats « Du stock » : la matière sort du magasin ; insuffisant → rien n’est écrit ; retour arrière → elle revient', () async {
      final id = await stock.enregistrer(dimension: 'Ø45', unite: 'm', acteur: resp);
      await stock.entree(id, quantite: 3, origine: 'reste', note: 'Reste CMD-2026-00012', acteur: resp);
      final p = await nouvelleCommande();
      await flux.avancer(p, acteur: resp);
      await flux.avancer(p, acteur: resp);
      await expectLater(
        flux.confirmerAchat(p, quantiteStock: 5, articleStockId: id, acteur: resp),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.stockInsuffisant)),
      );
      expect(await c.db.select(c.db.achats).get(), isEmpty, reason: 'tout ou rien');
      expect(await etape(p), 'achats');

      await flux.confirmerAchat(
        p,
        quantiteStock: 1.3,
        quantite: 1,
        unite: 'm',
        articleStockId: id,
        fournisseur: 'Métal Blida',
        acteur: resp,
      );
      expect(await etape(p), 'fabrication');
      expect(await stock.disponible(id), 1.7);
      final sortie = (await stock.surveillerMouvements(id).first).first;
      expect(sortie.mouvement.origine, 'piece');
      expect(sortie.pieceNumero, 'CMD-2026-00001-01');
      final ligneStock = (await c.db.select(c.db.achats).get()).firstWhere((a) => a.origine == 'stock');
      expect(sortie.mouvement.achatId, ligneStock.id);

      await flux.reculer(p, motifTexte: 'Mauvaise barre', acteur: resp);
      expect(await stock.disponible(id), 3, reason: 'la matière revient au magasin');
    });

    test('reste d’une pièce mis en stock : entrée « reste » liée à la pièce', () async {
      final id = await stock.enregistrer(dimension: 'Ø60', unite: 'piece', acteur: resp);
      final p = await nouvelleCommande();
      await stock.entree(id, quantite: 2, origine: 'reste', pieceId: p, note: '2 chutes de 350 mm', acteur: resp);
      final m = (await stock.surveillerMouvements(id).first).single;
      expect((m.mouvement.origine, m.pieceNumero, m.mouvement.note), ('reste', 'CMD-2026-00001-01', '2 chutes de 350 mm'));
      expect((await stock.surveiller().first).single.disponible, 2);
    });
  });

  // ------------------------------------------------------------------ Travail en flux A → B
  group('travail en flux : Op.10 sur la machine A, Op.20 sur la machine B en même temps', () {
    late String yacine;
    late String fraiseuse;
    late Acteur ouvrier2;

    setUp(() async {
      yacine = await c.creerOuvrier('Yacine', pin: '2222');
      ouvrier2 = Acteur(utilisateurId: yacine, appareilId: 'tel2');
      fraiseuse = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
        SaisieMachine(nom: 'Fraiseuse 1', type: 'Fraiseuse', ouvrierIds: {yacine}),
        acteur: resp,
      );
    });

    Future<String> deuxOperations() async {
      final p = await nouvelleCommande(matiereClient: true);
      await flux.definirPreparation(
        p,
        operations: const [(description: 'Tournage', typeMachine: 'Tour CN'), (description: 'Fraisage', typeMachine: 'Fraiseuse')],
        acteur: resp,
      );
      await flux.avancer(p, acteur: resp);
      await flux.avancer(p, acteur: resp);
      return p;
    }

    test('Op.20 affectable dès que Op.10 a toute sa quantité ; « prêtes » visibles ; fin en cascade', () async {
      final p = await deuxOperations();
      final ops = await flux.operations(p);
      var liste = await atelier.surveillerAAffecter().first;
      expect(liste.map((x) => x.operation), ['Tournage'], reason: 'Op.20 attend que Op.10 soit sur des machines');
      await expectLater(
        atelier.affecter(pieceId: p, machineId: fraiseuse, ouvrierId: yacine, operationId: ops[1].id, acteur: resp),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.operationPrecedenteNonAffectee)),
      );

      final a1 = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
      liste = await atelier.surveillerAAffecter().first;
      final op20 = liste.single;
      expect(
        (op20.operation, op20.rang, op20.enFlux, op20.pretesPrecedente, op20.operationPrecedente),
        ('Fraisage', 2, true, 0, 'Tournage'),
      );
      final a2 = await atelier.affecter(pieceId: p, machineId: fraiseuse, ouvrierId: yacine, operationId: op20.operationId, acteur: resp);
      expect(await atelier.surveillerAAffecter().first, isEmpty);

      // A tourne et passe 4 pièces ; B les voit et commence.
      await expectLater(
        atelier.signalerPretes(a1, quantite: 4, acteur: ouvrier),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.pasEnCours)),
      );
      await atelier.debut(a1, acteur: ouvrier);
      await expectLater(
        atelier.signalerPretes(a1, quantite: 11, acteur: ouvrier),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'e', ErreurFlux.quantiteInvalide)),
      );
      await atelier.signalerPretes(a1, quantite: 4, acteur: ouvrier);
      final chezA = (await atelier.surveillerTravauxOuvrier(karim).first).single;
      expect((chezA.aSuivante, chezA.pretesSignalees, chezA.rang, chezA.nbOperations), (true, 4, 1, 2));
      var chezB = (await atelier.surveillerTravauxOuvrier(yacine).first).single;
      expect((chezB.pretesPrecedente, chezB.operationPrecedente, chezB.aSuivante), (4, 'Tournage', false));
      c.horloge.avancer(const Duration(minutes: 10));
      await atelier.debut(a2, acteur: ouvrier2);
      c.horloge.avancer(const Duration(minutes: 10));
      await atelier.signalerPretes(a1, quantite: 7, acteur: ouvrier);
      chezB = (await atelier.surveillerTravauxOuvrier(yacine).first).single;
      expect(chezB.pretesPrecedente, 7, reason: 'le dernier total signalé fait foi');

      // A finit ses 10 ; B finit ensuite : la pièce part au contrôle.
      await atelier.fin(a1, quantite: 10, acteur: ouvrier);
      expect((await flux.operations(p)).map((o) => o.statut), ['terminee', 'en_cours']);
      expect((await atelier.surveillerTravauxOuvrier(yacine).first).single.pretesPrecedente, isNull, reason: 'Op.10 finie : tout est prêt');
      c.horloge.avancer(const Duration(minutes: 15));
      await atelier.fin(a2, quantite: 10, acteur: ouvrier2);
      expect(await etape(p), 'controle');
      expect((await flux.piece(p)).quantiteFaite, 10);
    });

    test('B finit avant que A ait pointé sa FIN : Op.20 se termine avec Op.10', () async {
      final p = await deuxOperations();
      final a1 = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
      final op20 = (await atelier.surveillerAAffecter().first).single;
      final a2 = await atelier.affecter(pieceId: p, machineId: fraiseuse, ouvrierId: yacine, operationId: op20.operationId, acteur: resp);
      await atelier.debut(a1, acteur: ouvrier);
      await atelier.debut(a2, acteur: ouvrier2);
      await atelier.fin(a2, quantite: 10, acteur: ouvrier2);
      expect((await flux.operations(p)).map((o) => o.statut), ['en_cours', 'en_cours'], reason: 'Op.20 attend Op.10');
      expect(await etape(p), 'fabrication');
      await atelier.fin(a1, quantite: 10, acteur: ouvrier);
      expect((await flux.operations(p)).map((o) => o.statut), ['terminee', 'terminee']);
      expect(await etape(p), 'controle');
    });

    test('calcul pur : opérations affectables d’une gamme', () {
      PieceAAffecter ligne(String piece, String op, int reste) => PieceAAffecter(
        clientId: 'c1',
        piece: Piece(
          id: piece,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          rev: 0,
          supprime: false,
          commandeId: 'c',
          ligne: 1,
          designation: 'X',
          quantite: 10,
          etapeActuelle: 'fabrication',
          matiereDisponible: false,
          reparation: false,
          quantiteSansFacture: 0,
          priorite: 'normale',
          quantiteARefaire: 0,
          modeControle: '100',
          tempsNonSaisi: false,
          quantiteFaite: 0,
          quantiteAcceptee: 0,
          quantiteLivree: 0,
          statut: 'active',
        ),
        societe: 'S',
        delai: DateTime.utc(2026),
        rejetee: false,
        operationId: op,
        operation: op,
        reste: reste,
      );
      String vue(List<PieceAAffecter> l) => l.map((x) => '${x.piece.id}:${x.operationId}${x.premiere ? '*' : ''}').join(' ');
      expect(vue(AtelierRepository.affectables([ligne('p1', '10', 4), ligne('p1', '20', 10)])), 'p1:10*', reason: 'Op.10 attend encore 4');
      expect(
        vue(AtelierRepository.affectables([ligne('p1', '10', 0), ligne('p1', '20', 10), ligne('p1', '30', 10)])),
        'p1:10* p1:20',
        reason: 'Op.30 attend que Op.20 soit sur des machines',
      );
      expect(
        vue(AtelierRepository.affectables([ligne('p1', '10', 0), ligne('p1', '20', 0), ligne('p1', '30', 10), ligne('p2', '10', 5)])),
        'p1:10* p1:20 p1:30 p2:10*',
      );
    });
  });
}
