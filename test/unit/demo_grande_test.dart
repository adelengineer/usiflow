import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/performance_repository.dart';
import 'package:usiflow/data/repositories/rapport_repository.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';
import 'package:usiflow/data/repositories/tableau_de_bord_repository.dart';
import 'package:usiflow/domain/services/demo_service.dart';

import '../helpers.dart';

void main() {
  test('grande démo : atelier plein, toutes les étapes, numérotation réelle intacte, retrait propre', () async {
    final db = await baseDeTest();
    addTearDown(db.close);
    final dossier = await Directory.systemTemp.createTemp('usiflow-grande-demo');
    addTearDown(() => dossier.delete(recursive: true));
    // Un mardi à 15 h (heure locale).
    final demo = DemoService(
      db,
      hachage: const Hachage.rapide(),
      horloge: HorlogeFixe(DateTime(2026, 12, 15, 15).toUtc()),
      dossierPlans: dossier,
    );
    final chrono = Stopwatch()..start();
    var dernier = 0;
    await demo.chargerGrande(progression: (f, t) => dernier = f * 100 ~/ t);
    // ignore: avoid_print
    print('Grande démo chargée en ${chrono.elapsed.inSeconds} s');
    expect(dernier, 100);

    Future<int> nb(String sql) async => (await db.customSelect(sql).getSingle()).read<int>('n');
    expect(await nb('SELECT COUNT(*) AS n FROM machine WHERE supprime = 0'), greaterThanOrEqualTo(30));
    expect(await nb("SELECT COUNT(*) AS n FROM utilisateur WHERE supprime = 0 AND fonction LIKE 'Opérateur%'"), 40);
    expect(await nb("SELECT COUNT(*) AS n FROM commande WHERE supprime = 0 AND numero LIKE 'DEMO-%'"), greaterThanOrEqualTo(500));

    final parEtape = {
      for (final r in await db.customSelect('SELECT etape_actuelle AS e, COUNT(*) AS n FROM piece WHERE supprime = 0 GROUP BY e').get())
        r.read<String>('e'): r.read<int>('n'),
    };
    // ignore: avoid_print
    print('Pièces par étape : $parEtape');
    for (final e in ['commande', 'ingenieur', 'achats', 'fabrication', 'controle', 'tarification', 'livraison', 'paiement', 'archive']) {
      expect(parEtape[e] ?? 0, greaterThan(0), reason: e);
    }
    expect(parEtape['archive']!, greaterThan(200));
    // ignore: avoid_print
    print(
      'BL: ${await nb('SELECT COUNT(*) AS n FROM livraison')}, paiements: ${await nb('SELECT COUNT(*) AS n FROM paiement')}, '
      'en cours: ${await nb("SELECT COUNT(*) AS n FROM affectation WHERE statut = 'en_cours'")}, '
      'en file: ${await nb("SELECT COUNT(*) AS n FROM affectation WHERE statut = 'en_file'")}, '
      'pièces en paiement dont tous les BL sont payés: ${await nb("SELECT COUNT(*) AS n FROM piece p WHERE etape_actuelle = 'paiement' AND NOT EXISTS (SELECT 1 FROM livraison_ligne ll JOIN livraison l ON l.id = ll.livraison_id WHERE ll.piece_id = p.id AND (SELECT IFNULL(SUM(montant),0) FROM paiement pa WHERE pa.livraison_id = l.id) = 0)")}',
    );

    // En ce moment : machines en marche, en pause, une en panne ; ouvriers présents.
    expect(await nb("SELECT COUNT(*) AS n FROM affectation WHERE statut = 'en_cours' AND supprime = 0"), greaterThan(10));
    expect(await nb("SELECT COUNT(*) AS n FROM machine WHERE statut = 'en_panne'"), 1);
    expect(await nb('SELECT COUNT(*) AS n FROM presence WHERE fin IS NULL AND supprime = 0'), greaterThan(30));
    expect(await nb("SELECT COUNT(*) AS n FROM affectation WHERE statut = 'en_file' AND supprime = 0"), greaterThan(20));

    // Tout le reste est rempli.
    expect(await nb("SELECT COUNT(*) AS n FROM pointage WHERE type = 'pause'"), greaterThan(300));
    expect(await nb("SELECT COUNT(*) AS n FROM controle WHERE resultat = 'non_conforme'"), greaterThan(10));
    expect(await nb('SELECT COUNT(*) AS n FROM affectation WHERE retouche = 1'), greaterThan(10));
    expect(await nb('SELECT COUNT(*) AS n FROM livraison'), greaterThan(150));
    expect(await nb('SELECT COUNT(*) AS n FROM paiement'), greaterThan(150));
    expect(await nb('SELECT COUNT(*) AS n FROM plan'), greaterThan(300));
    expect(await nb('SELECT COUNT(*) AS n FROM devis'), greaterThan(30));
    expect(await nb('SELECT COUNT(*) AS n FROM achat'), greaterThan(400));
    expect(dossier.listSync(recursive: true).whereType<File>().length, greaterThan(300));

    // Charge : les écrans principaux répondent vite avec ce volume.
    final horloge = HorlogeFixe(DateTime(2026, 12, 15, 15).toUtc());
    final hist = HistoriqueRepository(db, horloge: horloge);
    final atelier = AtelierRepository(db, hist, FluxRepository(db, hist, horloge: horloge), horloge: horloge);
    final suivi = SuiviRepository(db, horloge: horloge);
    Future<void> mesurer(String nom, Future<Object?> Function() f) async {
      final sw = Stopwatch()..start();
      await f();
      // ignore: avoid_print
      print('$nom : ${sw.elapsedMilliseconds} ms');
      expect(sw.elapsedMilliseconds, lessThan(2000), reason: nom);
    }

    await mesurer('Files des machines', () => atelier.surveillerFiles().first);
    await mesurer('À affecter', () => atelier.surveillerAAffecter().first);
    await mesurer('Suivi (Kanban)', () => suivi.surveiller().first);
    await mesurer('Alertes délai', () => suivi.surveillerAlertesDelai(joursAvant: 2).first);
    await mesurer('À faire maintenant', () => TableauDeBordRepository(db, horloge: horloge).surveillerCompteurs().first);
    await mesurer(
      'TRS 30 jours',
      () => PerformanceRepository(db, horloge: horloge).trs(horloge.maintenant().subtract(const Duration(days: 30)), horloge.maintenant()),
    );
    await mesurer('Rapport semaine', () => RapportRepository(db, horloge: horloge).semaine(horloge.maintenant()));

    // Numérotation réelle jamais consommée.
    expect(await nb('SELECT IFNULL(MAX(dernier_numero), 0) AS n FROM sequence'), 0);

    // Retrait d'un clic : plus rien d'actif.
    await demo.retirer();
    expect(await nb('SELECT COUNT(*) AS n FROM piece WHERE supprime = 0'), 0);
    expect(await nb('SELECT COUNT(*) AS n FROM machine WHERE supprime = 0'), 0);
    expect(await nb("SELECT COUNT(*) AS n FROM affectation WHERE supprime = 0"), 0);
    expect(await demo.estChargee(), isFalse);
  }, timeout: const Timeout(Duration(minutes: 10)));

  test('la grande démo remplace la petite démo déjà chargée (pas de blocage silencieux)', () async {
    final db = await baseDeTest();
    addTearDown(db.close);
    final dossier = await Directory.systemTemp.createTemp('usiflow-grande-demo-2');
    addTearDown(() => dossier.delete(recursive: true));
    final demo = DemoService(
      db,
      hachage: const Hachage.rapide(),
      horloge: HorlogeFixe(DateTime(2026, 12, 15, 15).toUtc()),
      dossierPlans: dossier,
    );
    await demo.charger();
    final petite = await demo.nombreCommandes();
    expect(petite, lessThan(DemoService.seuilGrande));
    await demo.chargerGrande();
    expect(await demo.nombreCommandes(), greaterThanOrEqualTo(500));
    expect(await demo.estChargee(), isTrue);
    await demo.retirer();
    expect(await demo.nombreCommandes(), 0);
  });
}
