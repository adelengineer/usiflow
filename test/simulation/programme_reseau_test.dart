import 'package:flutter_test/flutter_test.dart';

import 'atelier_simule_test.dart' show Atelier, ouv;

/// Programme d'essai de 6 jours : les deux matinées sans réseau (jour 3 : Wi-Fi du téléphone
/// coupé ; jour 5 : PC éteint, deux ouvriers sur le même téléphone).
void main() {
  test('jours 3 et 5 : les heures du téléphone sont gardées, rien en double', () async {
    final w = Atelier();
    await w.demarrer();
    final debut = w.s.horloge.maintenant();
    final arbre = await w.pieceEnFabrication(quantite: 4, designation: 'Arbre Ø40×300');
    final poulie = await w.pieceEnFabrication(quantite: 2, designation: 'Poulie Ø150');
    final a1 = await w.atelier.affecter(pieceId: arbre, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final a2 = await w.atelier.affecter(pieceId: poulie, machineId: w.machines['F1']!, ouvrierId: w.ouvriers['Yacine']!, acteur: w.resp);
    final tel = await w.appareil('tel-1', 'telephone');

    // Jour 3 : DÉBUT 08:30 avec réseau, coupure, FIN 09:25, réseau de retour à 09:45.
    await tel.atelier.debut(a1, acteur: ouv(w, 'Karim', tel));
    await tel.synchro();
    w.avancer(const Duration(minutes: 55));
    await tel.atelier.fin(a1, quantite: 4, acteur: ouv(w, 'Karim', tel));
    expect(await tel.enAttente(), greaterThan(0), reason: 'bandeau rouge : non envoyé');
    w.avancer(const Duration(minutes: 20));
    await w.toutSynchroniser();
    expect(await tel.enAttente(), 0);
    expect((await w.flux.piece(arbre)).etapeActuelle, 'controle');
    expect(await w.flux.tempsReelMinutes(arbre), closeTo(55, 0.1), reason: 'FIN à 09:25, pas 09:45');

    // Jour 5 : PC éteint ; l'autre ouvrier prend le même téléphone.
    w.avancer(const Duration(days: 2));
    await tel.atelier.debut(a2, acteur: ouv(w, 'Yacine', tel));
    w.avancer(const Duration(minutes: 25));
    await tel.atelier.fin(a2, quantite: 2, acteur: ouv(w, 'Yacine', tel));
    w.avancer(const Duration(minutes: 25));
    await w.toutSynchroniser();
    await w.toutSynchroniser();
    expect((await w.flux.piece(poulie)).quantiteFaite, 2);
    expect(await w.flux.tempsReelMinutes(poulie), closeTo(25, 0.1));
    final pointages = await w.s.db.select(w.s.db.pointages).get();
    expect(pointages.length, 4, reason: '2 DÉBUT et 2 FIN, sans doublon');
    expect(pointages.every((p) => p.horodatage.isAfter(debut.subtract(const Duration(seconds: 1)))), isTrue);
    await w.arreter();
  });
}
