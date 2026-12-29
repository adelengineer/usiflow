// Temps saisi au bureau (PC) à la place de l'ouvrier, et téléphone qui revient ensuite
// avec ses propres pointages : ni temps ni quantité comptés deux fois.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart' hide Appareil;
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';

import 'atelier_simule_test.dart' show Appareil, Atelier, ouv;

void main() {
  late Atelier w;
  late Appareil tel;
  setUp(() async {
    w = Atelier();
    await w.demarrer();
    tel = await w.appareil('tel-k', 'telephone');
  });
  tearDown(() => w.arreter());

  Future<(String, String)> affectee({int quantite = 5}) async {
    final p = await w.pieceEnFabrication(quantite: quantite);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    await tel.synchro();
    return (p, a);
  }

  DateTime la() => w.s.horloge.maintenant();
  Future<List<Pointage>> valides(AppDatabase db, String a) =>
      (db.select(db.pointages)
            ..where((x) => x.affectationId.equals(a) & x.supprime.equals(false))
            ..orderBy([(x) => OrderingTerm.asc(x.horodatage)]))
          .get();

  test('sans téléphone : début, pause, reprise, fin au PC ; la pièce passe au Contrôle', () async {
    final (p, a) = await affectee();
    final motif = (await w.s.db.select(w.s.db.motifs).get()).firstWhere((m) => m.type == 'pause').id;
    final h0 = la();
    w.avancer(const Duration(hours: 4));
    await w.atelier.demarrerBureau(a, heure: h0, acteur: w.resp);
    await w.atelier.pauseBureau(a, heure: h0.add(const Duration(hours: 1)), motifId: motif, acteur: w.resp);
    await w.atelier.demarrerBureau(a, heure: h0.add(const Duration(hours: 2)), acteur: w.resp);
    await w.atelier.terminerBureau(a, heure: h0.add(const Duration(hours: 3)), quantite: 5, acteur: w.resp);
    final piece = await w.flux.piece(p);
    expect(piece.etapeActuelle, 'controle');
    expect(piece.quantiteFaite, 5);
    expect(await w.flux.tempsReelMinutes(p), 120);
    final pts = await valides(w.s.db, a);
    expect([for (final x in pts) x.type], ['debut', 'pause', 'reprise', 'fin']);
    expect(pts.every((x) => x.ouvrierId == w.ouvriers['Karim']), isTrue, reason: 'le temps appartient à l’ouvrier');
    expect(pts.any((x) => x.aVerifier), isFalse);
  });

  test('heure dans le futur ou avant le dernier pointage : refusée', () async {
    final (_, a) = await affectee();
    await w.atelier.demarrerBureau(a, heure: la(), acteur: w.resp);
    final h = la();
    w.avancer(const Duration(hours: 1));
    for (final mauvaise in [la().add(const Duration(minutes: 5)), h.subtract(const Duration(minutes: 5))]) {
      await expectLater(
        w.atelier.terminerBureau(a, heure: mauvaise, quantite: 5, acteur: w.resp),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'erreur', ErreurFlux.horodatageInvalide)),
      );
    }
  });

  test('téléphone éteint après DÉBUT, le bureau termine ; le téléphone revient avec PAUSE, REPRISE et FIN', () async {
    final (p, a) = await affectee();
    final k = ouv(w, 'Karim', tel);
    await tel.atelier.debut(a, acteur: k);
    await tel.synchro();
    // Hors ligne : le téléphone continue de pointer.
    w.avancer(const Duration(hours: 1));
    final motif = (await tel.db.select(tel.db.motifs).get()).firstWhere((m) => m.type == 'pause').id;
    await tel.atelier.pause(a, motifId: motif, acteur: k);
    w.avancer(const Duration(minutes: 30));
    await tel.atelier.debut(a, acteur: k);
    w.avancer(const Duration(minutes: 30));
    await w.atelier.terminerBureau(a, heure: la(), quantite: 5, acteur: w.resp);
    expect((await w.flux.piece(p)).etapeActuelle, 'controle');
    w.avancer(const Duration(hours: 1));
    await tel.atelier.fin(a, quantite: 5, acteur: k);
    await w.toutSynchroniser();
    final piece = await w.flux.piece(p);
    expect(piece.quantiteFaite, 5, reason: 'quantité comptée une seule fois');
    expect(piece.etapeActuelle, 'controle');
    final pts = await valides(w.s.db, a);
    expect(pts.where((x) => x.type == 'fin'), hasLength(1));
    expect(pts.last.source, 'pc');
    expect(await w.flux.tempsReelMinutes(p), 90, reason: '9 h → 10 h, 10 h 30 → 11 h');
    // Le téléphone voit la même chose et ne propose plus ce travail.
    final surTel = await valides(tel.db, a);
    expect([for (final x in surTel) x.id], [for (final x in pts) x.id]);
    expect((await (tel.db.select(tel.db.affectations)..where((x) => x.id.equals(a))).getSingle()).statut, 'terminee');
  });

  test('DÉBUT du téléphone jamais envoyé : le bureau saisit tout, un seul temps gardé', () async {
    final (p, a) = await affectee();
    final k = ouv(w, 'Karim', tel);
    await tel.atelier.debut(a, acteur: k); // hors ligne
    final h = la();
    w.avancer(const Duration(hours: 2));
    await w.atelier.demarrerBureau(a, heure: h.add(const Duration(minutes: 5)), acteur: w.resp);
    await w.atelier.terminerBureau(a, heure: h.add(const Duration(minutes: 65)), quantite: 5, acteur: w.resp);
    await w.toutSynchroniser();
    final pts = await valides(w.s.db, a);
    expect(pts.where((x) => x.type == 'debut'), hasLength(1));
    expect(pts.where((x) => x.type == 'fin'), hasLength(1));
    expect((await w.flux.piece(p)).quantiteFaite, 5);
    expect((await w.flux.piece(p)).etapeActuelle, 'controle');
    expect(await w.flux.tempsReelMinutes(p), inInclusiveRange(60, 65));
  });

  test('le bureau met en pause, le téléphone allumé reçoit l’état et peut reprendre', () async {
    final (_, a) = await affectee();
    final k = ouv(w, 'Karim', tel);
    await tel.atelier.debut(a, acteur: k);
    await tel.synchro();
    w.avancer(const Duration(hours: 1));
    final motif = (await w.s.db.select(w.s.db.motifs).get()).firstWhere((m) => m.type == 'pause').id;
    await w.atelier.pauseBureau(a, heure: la(), motifId: motif, acteur: w.resp);
    await tel.synchro();
    w.avancer(const Duration(minutes: 10));
    await tel.atelier.debut(a, acteur: k);
    w.avancer(const Duration(minutes: 20));
    await tel.atelier.fin(a, quantite: 5, acteur: k);
    await w.toutSynchroniser();
    expect([for (final x in await valides(w.s.db, a)) x.type], ['debut', 'pause', 'reprise', 'fin']);
    final n = await w.s.db.select(w.s.db.notificationsAtelier).get();
    expect(n.where((x) => x.type == 'bureau_pause' && x.destinataireId == w.ouvriers['Karim']), hasLength(1));
  });
}
