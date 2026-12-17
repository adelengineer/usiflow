// Mesh (2026-12-17) — bugs trouvés par la mise à l'épreuve aléatoire (fuzz_atelier_test).
import 'package:flutter_test/flutter_test.dart';

import 'atelier_simule_test.dart' show Atelier, ouv;

void main() {
  late Atelier w;
  setUp(() async {
    w = Atelier();
    await w.demarrer();
  });
  tearDown(() => w.arreter());

  test('F1 reculer Contrôle → Fabrication : la pièce repart en retouche et se réaffecte', () async {
    final p = await w.pieceEnFabrication(quantite: 4);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final t = await w.appareil('tel-karim', 'telephone');
    await t.atelier.debut(a, acteur: ouv(w, 'Karim', t));
    await t.atelier.fin(a, quantite: 4, acteur: ouv(w, 'Karim', t));
    await t.synchro();
    expect((await w.flux.piece(p)).etapeActuelle, 'controle');
    await w.flux.reculer(p, acteur: w.resp, motifTexte: 'à reprendre');
    expect((await w.flux.piece(p)).etapeActuelle, 'fabrication');
    final reste = await w.atelier.aAffecter(p);
    expect(reste, isNotNull, reason: 'la pièce doit être réaffectable');
    expect(reste!.rejetee, isTrue);
    final a2 = await w.atelier.affecter(pieceId: p, machineId: w.machines['T2']!, ouvrierId: w.ouvriers['Yacine']!, acteur: w.resp);
    final n = w.s.horloge.maintenant();
    await w.atelier.saisirFiche(a2, debut: n.subtract(const Duration(minutes: 30)), fin: n, quantite: 4, acteur: w.resp);
    expect((await w.flux.piece(p)).etapeActuelle, 'controle', reason: 'retouche faite → retour au Contrôle');
  });

  test('F2 FIN annulée hors ligne + reste réaffecté : jamais plus que la quantité commandée', () async {
    final p = await w.pieceEnFabrication(quantite: 10);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final t = await w.appareil('tel-karim', 'telephone');
    await t.atelier.debut(a, acteur: ouv(w, 'Karim', t));
    await t.atelier.fin(a, quantite: 9, acteur: ouv(w, 'Karim', t));
    await t.synchro();
    // Le bureau réaffecte la pièce qui manque ; Amine la fait (fiche papier).
    final b = await w.atelier.affecter(pieceId: p, machineId: w.machines['T2']!, ouvrierId: w.ouvriers['Amine']!, acteur: w.resp);
    final n = w.s.horloge.maintenant();
    await w.atelier.saisirFiche(b, debut: n.subtract(const Duration(minutes: 20)), fin: n, quantite: 1, acteur: w.resp);
    // Pendant ce temps (hors ligne), Karim corrige sa FIN : « en fait j'en ai fait 10 ».
    await t.atelier.annulerFin(a, acteur: ouv(w, 'Karim', t));
    await t.atelier.fin(a, quantite: 10, acteur: ouv(w, 'Karim', t));
    await w.toutSynchroniser();
    final pc = await w.flux.piece(p);
    final dbg = await w.s.db.customSelect("SELECT a.statut, p.type, p.quantite_faite, p.supprime, p.a_verifier FROM pointage p JOIN affectation a ON a.id = p.affectation_id ORDER BY p.horodatage").get();
    printOnFailure('faite=${pc.quantiteFaite} etape=${pc.etapeActuelle} ${dbg.map((r) => r.data)} notes=${(await w.s.db.select(w.s.db.notificationsAtelier).get()).map((x) => x.texte)}');
    expect(pc.quantiteFaite, lessThanOrEqualTo(10));
    final notes = await w.s.db.select(w.s.db.notificationsAtelier).get();
    expect(notes.map((x) => x.texte).any((x) => x != null && x.startsWith('surplus:')), isTrue, reason: 'le bureau est prévenu');
    final aVerifier = await w.s.db.customSelect("SELECT COUNT(*) n FROM pointage WHERE type = 'fin' AND supprime = 0 AND a_verifier = 1").getSingle();
    expect(aVerifier.read<int>('n'), greaterThan(0));
  });

  test('F3 la pièce part au Contrôle : le reste en file est retiré de la machine', () async {
    final p = await w.pieceEnFabrication(quantite: 5);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, quantite: 4, acteur: w.resp);
    final b = await w.atelier.affecter(pieceId: p, machineId: w.machines['T2']!, ouvrierId: w.ouvriers['Yacine']!, quantite: 1, acteur: w.resp);
    final n = w.s.horloge.maintenant();
    await w.atelier.saisirFiche(a, debut: n.subtract(const Duration(hours: 1)), fin: n, quantite: 4, acteur: w.resp);
    // Karim en a fait 5 en réalité : le bureau corrige et passe la pièce au Contrôle.
    await w.flux.avancer(p, acteur: w.resp, sansTemps: true);
    final bb = await (w.s.db.select(w.s.db.affectations)..where((x) => x.id.equals(b))).getSingle();
    expect((await w.flux.piece(p)).etapeActuelle, 'controle');
    expect(bb.statut, 'retiree');
  });

  test('F4 retirer le dernier travail alors que tout est fait → la pièce passe au Contrôle', () async {
    final p = await w.pieceEnFabrication(quantite: 3);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final t = await w.appareil('tel-karim', 'telephone');
    await t.atelier.debut(a, acteur: ouv(w, 'Karim', t));
    await t.atelier.fin(a, quantite: 2, acteur: ouv(w, 'Karim', t));
    await t.synchro();
    final b = await w.atelier.affecter(pieceId: p, machineId: w.machines['T2']!, ouvrierId: w.ouvriers['Yacine']!, acteur: w.resp);
    // Karim corrige au bureau : il en avait fait 3. Le reste (b) n'a plus lieu d'être.
    final fin = (await w.s.db.customSelect("SELECT id FROM pointage WHERE affectation_id = '$a' AND type = 'fin' AND supprime = 0").getSingle()).read<String>('id');
    await w.s.db.customStatement("UPDATE pointage SET quantite_faite = 3 WHERE id = '$fin'");
    await w.atelier.retirer(b, acteur: w.resp);
    expect((await w.flux.piece(p)).etapeActuelle, 'controle');
  });
}
