// Jeu 3 de la simulation (2026-12-17) — cas 1 : l'application du téléphone est supprimée
// (ou ses données effacées) alors qu'il reste du travail non envoyé.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/network/envoi.dart';

import 'atelier_simule_test.dart' show Atelier, ouv;

void main() {
  late Atelier w;
  setUp(() async {
    w = Atelier();
    await w.demarrer();
  });
  tearDown(() => w.arreter());

  test('J3-1a DÉBUT et FIN hors ligne puis application supprimée : que reste-t-il ?', () async {
    final p = await w.pieceEnFabrication(quantite: 10);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final tel = await w.appareil('tel-karim', 'telephone');
    // Wi-Fi coupé : 2 h de travail pointées sur le téléphone, rien n'est envoyé.
    await tel.atelier.debut(a, acteur: ouv(w, 'Karim', tel));
    w.avancer(const Duration(hours: 2));
    await tel.atelier.fin(a, quantite: 10, acteur: ouv(w, 'Karim', tel));
    final perdues = await tel.enAttente();
    // Le téléphone est « nettoyé » : base effacée. Réinstallation, nouvel appairage.
    await tel.sync.arreter();
    final tel2 = await w.appareil('tel-karim-2', 'telephone');
    final aff = await (w.s.db.select(w.s.db.affectations)..where((x) => x.id.equals(a))).getSingle();
    final travaux = await tel2.atelier.surveillerTravauxOuvrier(w.ouvriers['Karim']!).first;
    final appareils = await w.s.db.select(w.s.db.appareils).get();
    final alertes = await w.s.db.select(w.s.db.notificationsAtelier).get();
    // ignore: avoid_print
    print('J3-1a actions perdues=$perdues ; Serveur : affectation=${aff.statut} étape=${(await w.flux.piece(p)).etapeActuelle} ; '
        'nouveau téléphone montre le travail=${travaux.any((t) => t.affectation.id == a)} ; appareils=${appareils.map((x) => '${x.nom}:${x.actif}')} ; alertes=${alertes.length}');
    expect(perdues, greaterThan(0));
    // Rattrapage par le bureau : saisie de la fiche papier (2 h) → la pièce part en Contrôle.
    await w.atelier.saisirFiche(
      a,
      debut: w.s.horloge.maintenant().subtract(const Duration(hours: 2)),
      fin: w.s.horloge.maintenant(),
      quantite: 10,
      acteur: w.resp,
    );
    expect((await w.flux.piece(p)).etapeActuelle, 'controle');
  });

  test('J3-1b DÉBUT envoyé, FIN restée sur le téléphone supprimé : le nouveau téléphone peut-il finir ?', () async {
    final p = await w.pieceEnFabrication(quantite: 4);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final tel = await w.appareil('tel-karim', 'telephone');
    await tel.atelier.debut(a, acteur: ouv(w, 'Karim', tel));
    await tel.synchro();
    w.avancer(const Duration(hours: 1));
    await tel.atelier.fin(a, quantite: 4, acteur: ouv(w, 'Karim', tel));
    await tel.sync.arreter();
    final tel2 = await w.appareil('tel-karim-2', 'telephone');
    final travaux = await tel2.atelier.surveillerTravauxOuvrier(w.ouvriers['Karim']!).first;
    final t = travaux.where((t) => t.affectation.id == a).firstOrNull;
    // ignore: avoid_print
    print('J3-1b nouveau téléphone : travail visible=${t != null} statut=${t?.affectation.statut}');
    expect(t, isNotNull);
    await tel2.atelier.fin(a, quantite: 4, acteur: ouv(w, 'Karim', tel2));
    await w.toutSynchroniser();
    expect((await w.flux.piece(p)).etapeActuelle, 'controle');
    expect(await w.flux.tempsReelMinutes(p), greaterThanOrEqualTo(60));
    expect(await FileEnvoi(tel2.db).taille(), 0);
  });
}
