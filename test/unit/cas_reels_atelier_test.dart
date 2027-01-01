import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/listes_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/notifications_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/domain/horaires.dart';

import '../helpers.dart';

/// Cas réels de l'atelier (v9) : urgence, transfert, relève, réglage, FIN annulée,
/// rebut à la machine, problème signalé, 1ère pièce, contrôle intermédiaire,
/// rebut à refaire, dérogation, horaires.
void main() {
  late Contexte c;
  late FluxRepository flux;
  late CommandesRepository commandes;
  late AtelierRepository atelier;
  late NotificationsRepository notifs;
  late String clientId;
  late String karim;
  late String yacine;
  late String tour;
  late String tour2;
  late String fraiseuse;
  late Acteur resp;
  late Acteur ouvrier;
  late Acteur ouvrier2;

  setUp(() async {
    // Lundi 14/12/2026, 09:00 (dans les horaires par défaut 08:00–17:00, repos vendredi).
    c = Contexte(await baseDeTest(), maintenant: DateTime(2026, 12, 14, 9).toUtc());
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
    notifs = NotificationsRepository(c.db, c.historique, horloge: c.horloge);
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    karim = await c.creerOuvrier('Karim');
    yacine = await c.creerOuvrier('Yacine', pin: '2222');
    ouvrier = Acteur(utilisateurId: karim, appareilId: 'tel');
    ouvrier2 = Acteur(utilisateurId: yacine, appareilId: 'tel2');
    clientId = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: resp);
    final machines = MachinesRepository(c.db, c.historique, horloge: c.horloge);
    tour = await machines.creer(
      SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim, yacine}),
      acteur: resp,
    );
    tour2 = await machines.creer(
      SaisieMachine(nom: 'Tour CN 2', type: 'Tour CN', ouvrierIds: {karim, yacine}),
      acteur: resp,
    );
    fraiseuse = await machines.creer(
      SaisieMachine(nom: 'Fraiseuse 1', type: 'Fraiseuse', ouvrierIds: {yacine}),
      acteur: resp,
    );
  });
  tearDown(() => c.db.close());

  Future<String> piece({
    int quantite = 10,
    List<({String description, String? typeMachine})> ops = const [(description: 'Tournage', typeMachine: 'Tour CN')],
    List<OptionsOperation>? options,
    String priorite = 'normale',
  }) async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        matiereClient: true,
        lignes: [SaisieLigne(designation: 'Axe Ø40', quantite: quantite, priorite: priorite)],
      ),
      acteur: resp,
      surServeur: true,
    );
    final p = (await commandes.pieces(id)).single.id;
    await flux.definirPreparation(p, operations: ops, options: options, acteur: resp);
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
    expect((await flux.piece(p)).etapeActuelle, 'fabrication');
    return p;
  }

  Future<Affectation> aff(String id) => (c.db.select(c.db.affectations)..where((x) => x.id.equals(id))).getSingle();
  Future<String> etape(String p) async => (await flux.piece(p)).etapeActuelle;
  Matcher erreur(ErreurFlux e) => throwsA(isA<FluxException>().having((x) => x.erreur, 'erreur', e));
  Future<String> motifRejet() async => (await ListesRepository(c.db, c.historique).motifs(TypeMotif.rejet)).first.id;

  test('F1 urgence : le travail en cours est interrompu, le reste revient juste après l’urgence', () async {
    final p1 = await piece(quantite: 50);
    final a1 = await atelier.affecter(pieceId: p1, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a1, acteur: ouvrier);
    c.horloge.avancer(const Duration(hours: 1));
    final urgente = await piece(quantite: 5, priorite: 'urgente');
    await atelier.affecter(pieceId: urgente, machineId: tour, ouvrierId: karim, enPremier: true, acteur: resp);
    await expectLater(atelier.interrompre(a1, quantiteFaite: 51, acteur: resp), erreur(ErreurFlux.quantiteInvalide));
    final reste = await atelier.interrompre(a1, quantiteFaite: 20, acteur: resp);
    final file = (await atelier.surveillerFiles().first).firstWhere((f) => f.machine.id == tour).travaux;
    expect(file.map((t) => (t.pieceId, t.affectation.quantite)), [(urgente, 5), (p1, 30)]);
    expect(file[1].affectation.id, reste);
    expect((await aff(a1)).statut, 'terminee');
    expect(await flux.tempsReelMinutes(p1), 60);
    expect((await notifs.surveillerOuvrier(karim).first).map((n) => n.n.type), contains(TypeNotification.interruption));
    expect(await etape(p1), 'fabrication');
  });

  test('F3 transférer : pas commencé → change de file ; commencé → temps fermé, reste chez l’autre', () async {
    final p = await piece(quantite: 10);
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await expectLater(atelier.transferer(a, ouvrierId: yacine, machineId: fraiseuse, acteur: resp), completes);
    expect(((await aff(a)).machineId, (await aff(a)).ouvrierId), (fraiseuse, yacine));
    await expectLater(atelier.transferer(a, ouvrierId: karim, machineId: fraiseuse, acteur: resp), erreur(ErreurFlux.ouvrierNonHabilite));
    await atelier.transferer(a, ouvrierId: karim, machineId: tour, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 40));
    final b = await atelier.transferer(a, ouvrierId: yacine, quantiteFaite: 4, acteur: resp);
    expect((await aff(a)).statut, 'terminee');
    final nb = await aff(b!);
    expect((nb.quantite, nb.ouvrierId, nb.machineId, nb.statut), (6, yacine, tour, 'en_file'));
    expect(await flux.tempsReelMinutes(p), 40);
    final pt = await (c.db.select(c.db.pointages)..where((x) => x.affectationId.equals(a) & x.type.equals('fin'))).getSingle();
    expect(pt.ouvrierId, karim, reason: 'le temps reste à celui qui l’a fait');
    await atelier.debut(b, acteur: ouvrier2);
    await atelier.fin(b, quantite: 6, acteur: ouvrier2);
    expect(await etape(p), 'controle');
  });

  test('F2 déplacer la file d’une machine en panne vers une autre', () async {
    final p1 = await piece();
    final p2 = await piece();
    await atelier.affecter(pieceId: p1, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.affecter(pieceId: p2, machineId: tour, ouvrierId: yacine, acteur: resp);
    await expectLater(atelier.deplacerFile(tour, machineCible: tour, acteur: resp), erreur(ErreurFlux.machineIdentique));
    expect(await atelier.deplacerFile(tour, machineCible: tour2, acteur: resp), 2);
    final files = await atelier.surveillerFiles().first;
    expect(files.firstWhere((f) => f.machine.id == tour).travaux, isEmpty);
    expect(files.firstWhere((f) => f.machine.id == tour2).travaux.map((t) => t.pieceId), [p1, p2]);
  });

  test('F6 relève : la nouvelle équipe prend le travail en cours sur sa machine', () async {
    final p = await piece(quantite: 100);
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    c.horloge.avancer(const Duration(hours: 7));
    final possibles = await atelier.surveillerRelevesPossibles(yacine).first;
    expect(possibles.single.affectation.id, a);
    expect(await atelier.surveillerRelevesPossibles(karim).first, isEmpty, reason: 'pas son propre travail');
    final b = await atelier.prendreReleve(a, quantiteFaitePrecedent: 60, acteur: ouvrier2);
    final chezYacine = (await atelier.surveillerTravauxOuvrier(yacine).first).single;
    expect((chezYacine.affectation.id, chezYacine.affectation.quantite, chezYacine.enCours), (b, 40, true));
    expect(await atelier.surveillerTravauxOuvrier(karim).first, isEmpty);
  });

  test('F8 réglage compté à part, puis la série ; PAUSE possible pendant le réglage', () async {
    final p = await piece();
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.reglage(a, acteur: ouvrier);
    var t = (await atelier.surveillerTravauxOuvrier(karim).first).single;
    expect((t.enReglage, t.enCours), (true, true));
    await expectLater(atelier.reglage(a, acteur: ouvrier), erreur(ErreurFlux.dejaEnCours));
    c.horloge.avancer(const Duration(minutes: 45));
    await atelier.debut(a, acteur: ouvrier);
    t = (await atelier.surveillerTravauxOuvrier(karim).first).single;
    expect((t.enReglage, t.enCours, t.dernierPointage), (false, true, 'debut'));
    c.horloge.avancer(const Duration(minutes: 60));
    await atelier.fin(a, quantite: 10, acteur: ouvrier);
    expect(await flux.tempsReelMinutes(p), 105, reason: 'réglage 45 + série 60');
  });

  test('T3 FIN par erreur : l’ouvrier reprend tant que le contrôle n’a rien décidé', () async {
    final p = await piece();
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    c.horloge.avancer(const Duration(minutes: 30));
    await atelier.fin(a, quantite: 10, acteur: ouvrier);
    expect(await etape(p), 'controle');
    await atelier.annulerFin(a, acteur: ouvrier);
    expect(await etape(p), 'fabrication');
    final t = (await atelier.surveillerTravauxOuvrier(karim).first).single;
    expect((t.affectation.id, t.enCours), (a, true));
    expect((await flux.piece(p)).quantiteFaite, 0);
    c.horloge.avancer(const Duration(minutes: 10));
    await atelier.fin(a, quantite: 10, acteur: ouvrier);
    expect(await flux.tempsReelMinutes(p), 40, reason: '30 + 10, le temps entre la FIN annulée et la reprise ne compte pas');
    await flux.enregistrerControle(p, quantiteControlee: 10, acteur: resp);
    await expectLater(atelier.annulerFin(a, acteur: ouvrier), erreur(ErreurFlux.dejaControlee));
  });

  test('T4 FIN « dont rebut » : les ratées reviennent dans À affecter, le bureau est prévenu', () async {
    final p = await piece(quantite: 10);
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    await atelier.fin(a, quantite: 8, rebut: 2, motifRebut: 'outil cassé', acteur: ouvrier);
    expect(await etape(p), 'fabrication');
    expect((await atelier.surveillerAAffecter().first).single.reste, 2);
    final bureau = await notifs.surveillerBureau().first;
    expect((bureau.single.n.type, bureau.single.n.texte), (TypeNotification.rebutMachine, '2 · outil cassé'));
  });

  test('T5 problème signalé : pause « attente ingénieur », réponse renvoyée à l’ouvrier', () async {
    final p = await piece();
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    await expectLater(atelier.signalerProbleme(a, texte: '  ', acteur: ouvrier), erreur(ErreurFlux.motifObligatoire));
    final id = await atelier.signalerProbleme(a, texte: 'Cote 25 impossible avec ce brut', acteur: ouvrier);
    final t = (await atelier.surveillerTravauxOuvrier(karim).first).single;
    expect(t.enPause, isTrue);
    final motif = await (c.db.select(c.db.motifs)..where((m) => m.id.equals(t.motifPauseId!))).getSingle();
    expect(motif.code, 'attente_ingenieur');
    expect((await notifs.surveillerBureau().first).single.n.id, id);
    await notifs.repondre(id, reponse: 'Prendre le brut Ø50', acteur: resp);
    expect(await notifs.surveillerBureau().first, isEmpty);
    final chezKarim = (await notifs.surveillerOuvrier(karim).first).single;
    expect((chezKarim.n.type, chezKarim.n.texte), (TypeNotification.reponse, 'Prendre le brut Ø50'));
    await notifs.marquerLu(chezKarim.n.id, acteur: ouvrier);
    expect(await notifs.surveillerOuvrier(karim).first, isEmpty);
  });

  test('P4 1ère pièce : série bloquée jusqu’à la validation ; refus → l’ouvrier corrige', () async {
    final p = await piece(options: const [OptionsOperation(controlePremiere: true)]);
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    var t = (await atelier.surveillerTravauxOuvrier(karim).first).single;
    expect(t.premiereAFaire, isTrue);
    await expectLater(atelier.fin(a, quantite: 10, acteur: ouvrier), erreur(ErreurFlux.premiereNonValidee));
    await atelier.premierePrete(a, acteur: ouvrier);
    await expectLater(atelier.debut(a, acteur: ouvrier), erreur(ErreurFlux.premiereEnAttente));
    expect((await atelier.surveillerPremieresEnAttente().first).single.affectation.id, a);
    await expectLater(atelier.validerPremiere(a, conforme: false, acteur: resp), erreur(ErreurFlux.motifObligatoire));
    await atelier.validerPremiere(a, conforme: false, motifTexte: 'Ø trop grand de 0,05', acteur: resp);
    expect((await notifs.surveillerOuvrier(karim).first).single.n.type, TypeNotification.premiereRefusee);
    await atelier.debut(a, acteur: ouvrier);
    await atelier.premierePrete(a, acteur: ouvrier);
    await atelier.validerPremiere(a, conforme: true, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    t = (await atelier.surveillerTravauxOuvrier(karim).first).single;
    expect(t.premiereAFaire, isFalse);
    await atelier.fin(a, quantite: 10, acteur: ouvrier);
    expect(await etape(p), 'controle');
    final ctl = await (c.db.select(c.db.controles)..where((x) => x.pieceId.equals(p))).get();
    expect(ctl.map((x) => (x.type, x.resultat)), [('premiere', 'non_conforme'), ('premiere', 'conforme')]);
  });

  test('Q5 contrôle intermédiaire : Op.20 attend ; retouche sur la même machine ; puis Op.20 s’ouvre', () async {
    final p = await piece(
      ops: const [(description: 'Tournage', typeMachine: 'Tour CN'), (description: 'Fraisage', typeMachine: 'Fraiseuse')],
      options: const [OptionsOperation(controleApres: true), OptionsOperation()],
    );
    final a1 = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    expect(await atelier.surveillerAAffecter().first, isEmpty, reason: 'pas de flux : contrôle après Op.10 demandé');
    await atelier.debut(a1, acteur: ouvrier);
    await atelier.fin(a1, quantite: 10, acteur: ouvrier);
    expect(await atelier.surveillerAAffecter().first, isEmpty, reason: 'Op.10 finie mais pas contrôlée');
    final aFaire = (await flux.surveillerControlesIntermediaires().first).single;
    expect((aFaire.operation.description, aFaire.quantite, aFaire.rang), ('Tournage', 10, 1));
    await flux.enregistrerControleIntermediaire(
      aFaire.operation.id,
      quantiteControlee: 10,
      quantiteRejetee: 2,
      motifId: await motifRejet(),
      acteur: resp,
    );
    expect(await flux.surveillerControlesIntermediaires().first, isEmpty, reason: 'retouche en cours');
    final retouche = (await atelier.surveillerTravauxOuvrier(karim).first).single;
    expect((retouche.affectation.quantite, retouche.affectation.retouche, retouche.affectation.machineId), (2, true, tour));
    expect(await atelier.surveillerAAffecter().first, isEmpty);
    await atelier.debut(retouche.affectation.id, acteur: ouvrier);
    await atelier.fin(retouche.affectation.id, quantite: 2, acteur: ouvrier);
    expect((await flux.surveillerControlesIntermediaires().first).single.operation.id, aFaire.operation.id, reason: 'à recontrôler');
    await flux.enregistrerControleIntermediaire(aFaire.operation.id, quantiteControlee: 2, acteur: resp);
    final suivante = (await atelier.surveillerAAffecter().first).single;
    expect((suivante.operation, suivante.reste), ('Fraisage', 10));
    final a2 = await atelier.affecter(pieceId: p, machineId: fraiseuse, ouvrierId: yacine, acteur: resp);
    await atelier.debut(a2, acteur: ouvrier2);
    await atelier.fin(a2, quantite: 10, acteur: ouvrier2);
    expect(await etape(p), 'controle');
  });

  test('Q5 bis heure du PC reculée entre la FIN et le contrôle : Op.20 s’ouvre quand même', () async {
    final p = await piece(
      ops: const [(description: 'Tournage', typeMachine: 'Tour CN'), (description: 'Fraisage', typeMachine: 'Fraiseuse')],
      options: const [OptionsOperation(controleApres: true), OptionsOperation()],
    );
    final a1 = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a1, acteur: ouvrier);
    c.horloge.avancer(const Duration(hours: 1));
    await atelier.fin(a1, quantite: 10, acteur: ouvrier);
    c.horloge.avancer(const Duration(hours: -2));
    final op = (await flux.surveillerControlesIntermediaires().first).single.operation;
    await flux.enregistrerControleIntermediaire(op.id, quantiteControlee: 10, acteur: resp);
    expect(await flux.surveillerControlesIntermediaires().first, isEmpty);
    expect((await atelier.surveillerAAffecter().first).single.operation, 'Fraisage');
  });

  test('Q2 rebut à refaire : la fabrication repart pour les pièces perdues ; Q3 dérogation acceptée', () async {
    final p = await piece(quantite: 10);
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    await atelier.fin(a, quantite: 10, acteur: ouvrier);
    await flux.enregistrerControle(
      p,
      quantiteControlee: 10,
      quantiteRejetee: 3,
      motifId: await motifRejet(),
      rebut: true,
      refaire: true,
      acteur: resp,
    );
    var pc = await flux.piece(p);
    expect((pc.etapeActuelle, pc.quantiteAcceptee, pc.quantiteARefaire), ('fabrication', 7, 3));
    final aRefaire = (await atelier.surveillerAAffecter().first).single;
    expect((aRefaire.reste, aRefaire.rejetee), (3, false));
    final b = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(b, acteur: ouvrier);
    await atelier.fin(b, quantite: 3, acteur: ouvrier);
    pc = await flux.piece(p);
    expect((pc.etapeActuelle, pc.quantiteFaite), ('controle', 13));
    await expectLater(
      flux.enregistrerControle(
        p,
        quantiteControlee: 3,
        quantiteRejetee: 1,
        motifId: await motifRejet(),
        derogationAccord: ' ',
        acteur: resp,
      ),
      erreur(ErreurFlux.accordObligatoire),
    );
    await flux.enregistrerControle(
      p,
      quantiteControlee: 3,
      quantiteRejetee: 1,
      motifId: await motifRejet(),
      derogationAccord: 'M. Benali',
      acteur: resp,
    );
    pc = await flux.piece(p);
    expect((pc.etapeActuelle, pc.quantiteAcceptee), ('tarification', 10));
    expect(await flux.quantiteRebut(p), 0, reason: 'le rebut refait ne réduit pas la livraison');
  });

  test('Q4 échantillon → 100 %', () async {
    final p = await piece();
    await (c.db.update(c.db.pieces)..where((x) => x.id.equals(p))).write(const PiecesCompanion(modeControle: Value('echantillon')));
    await flux.passerEn100(p, acteur: resp);
    expect((await flux.piece(p)).modeControle, '100');
  });

  group('T1 horaires de travail', () {
    test('calcul pur : hors horaires, autre jour, repos, pause déjeuner traversée', () {
      const h = HorairesTravail(pauseDebutMinutes: 12 * 60, pauseFinMinutes: 13 * 60);
      final lundi = DateTime(2026, 12, 14);
      DateTime a(int hh, [int mm = 0, DateTime? j]) => (j ?? lundi).add(Duration(hours: hh, minutes: mm));
      expect(h.aVerifier(a(8), a(11)), isFalse);
      expect(h.aVerifier(a(7, 40), a(11)), isFalse, reason: 'tolérance 30 min');
      expect(h.aVerifier(a(7), a(11)), isTrue);
      expect(h.aVerifier(a(14), a(19)), isTrue, reason: 'FIN oubliée le soir');
      expect(h.aVerifier(a(16), a(9, 0, lundi.add(const Duration(days: 1)))), isTrue, reason: 'nuit');
      expect(h.aVerifier(a(9, 0, DateTime(2026, 12, 18)), a(10, 0, DateTime(2026, 12, 18))), isTrue, reason: 'vendredi');
      expect(h.aVerifier(a(11), a(14)), isTrue, reason: 'pause déjeuner oubliée');
      expect(h.aVerifier(a(12, 30), a(14)), isFalse);
      expect(h.ouvertTropLongtemps(a(9), a(16)), isFalse);
      expect(h.ouvertTropLongtemps(a(9), a(18)), isTrue);
      final j = HorairesTravail.depuisJson(h.toJson());
      expect((j.debutMinutes, j.finMinutes, j.pauseDebutMinutes), (480, 1020, 720));
      expect(j.joursRepos, {DateTime.friday});
      expect(HorairesTravail.lireHeure('25:00'), isNull);
    });

    test('FIN oubliée → « à vérifier » ; correction de l’heure (ancienne ligne gardée) ; validation', () async {
      await ParametresRepository(c.db, horloge: c.horloge).ecrire(HorairesTravail.cle, HorairesTravail.defaut.toJson());
      final p = await piece();
      final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
      await atelier.debut(a, acteur: ouvrier);
      c.horloge.avancer(const Duration(hours: 11)); // 20:00 : FIN pointée le soir
      await atelier.fin(a, quantite: 10, acteur: ouvrier);
      final liste = await atelier.surveillerAVerifier().first;
      expect(liste.single.pointage.type, 'fin');
      expect(liste.single.precedent, DateTime(2026, 12, 14, 9).toUtc());
      expect(await flux.tempsReelMinutes(p), 660);
      await expectLater(
        atelier.corrigerPointage(liste.single.pointage.id, horodatage: DateTime(2026, 12, 14, 8).toUtc(), acteur: resp),
        erreur(ErreurFlux.horodatageInvalide),
      );
      await atelier.corrigerPointage(liste.single.pointage.id, horodatage: DateTime(2026, 12, 14, 16, 30).toUtc(), acteur: resp);
      expect(await atelier.surveillerAVerifier().first, isEmpty);
      expect(await flux.tempsReelMinutes(p), 450);
      final tous = await (c.db.select(c.db.pointages)..where((x) => x.affectationId.equals(a) & x.type.equals('fin'))).get();
      expect(tous.map((x) => (x.supprime, x.corrigeLigneId != null)), unorderedEquals([(true, false), (false, true)]));
    });

    test('« J’ai commencé à … » : heure déclarée, marquée à vérifier ; heure future refusée', () async {
      final p = await piece();
      final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
      await expectLater(
        atelier.debut(a, acteur: ouvrier, horodatage: c.horloge.maintenant().add(const Duration(minutes: 5)), declare: true),
        erreur(ErreurFlux.horodatageInvalide),
      );
      await atelier.debut(a, acteur: ouvrier, horodatage: c.horloge.maintenant().subtract(const Duration(minutes: 50)), declare: true);
      expect((await atelier.surveillerAVerifier().first).single.pointage.note, 'heure_declaree');
      await atelier.validerPointage((await atelier.surveillerAVerifier().first).single.pointage.id, acteur: resp);
      expect(await atelier.surveillerAVerifier().first, isEmpty);
    });
  });

  test('S1 fiche perdue : saisie de mémoire marquée à vérifier', () async {
    final p = await piece();
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.saisirFiche(
      a,
      debut: DateTime(2026, 12, 14, 8).toUtc(),
      fin: DateTime(2026, 12, 14, 8, 50).toUtc(),
      quantite: 10,
      fichePerdue: true,
      acteur: resp,
    );
    expect((await atelier.surveillerAVerifier().first).length, 2);
    expect(await etape(p), 'controle');
  });
}
