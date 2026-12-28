import 'dart:convert';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/devis_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/tableau_de_bord_repository.dart';
import 'package:usiflow/domain/services/demo_service.dart';

import '../helpers.dart';

/// Corrections v0.3.36, vues en nettoyant la base d'essai d'Adel (v0.3.35).
void main() {
  late Contexte c;
  late DemoService demo;
  setUp(() async {
    c = await Contexte.creer();
    demo = DemoService(c.db, hachage: const Hachage.rapide(), horloge: c.horloge);
    await demo.charger();
  });
  tearDown(() => c.db.close());

  /// Écriture SQL qui prévient les écrans (flux drift), comme les vrais dépôts.
  Future<void> ecrire(String sql, List<Object?> args) => c.db.customUpdate(
    sql,
    variables: [for (final a in args) a is int ? Variable.withInt(a) : Variable.withString(a as String)],
    updates: c.db.allTables.toSet(),
  );

  Future<int> nb(String sql) async => (await c.db.customSelect(sql).getSingle()).read<int>('n');

  /// Copie d'une ligne sous un nouvel id, « saisie sur un vrai appareil » (hors liste de la démo).
  Future<String> dupliquer(String table, String id) async {
    final cols = [for (final r in await c.db.customSelect('PRAGMA table_info("$table")').get()) r.read<String>('name')];
    final autres = cols.where((x) => x != 'id' && x != 'appareil_origine').map((x) => '"$x"').join(', ');
    final nouvel = 'vrai-$table-$id';
    await c.db.customStatement(
      'INSERT INTO "$table" (id, appareil_origine, $autres) SELECT ?, \'pc-reel\', $autres FROM "$table" WHERE id = ?',
      [nouvel, id],
    );
    return nouvel;
  }

  test('retirer la démo retire aussi le travail fait sur la démo depuis un vrai appareil', () async {
    final affDemo = (await c.db.customSelect('SELECT id FROM affectation WHERE supprime = 0 LIMIT 1').getSingle()).read<String>('id');
    final affReelle = await dupliquer('affectation', affDemo);
    final acteur = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc-reel');
    final devisRepo = DevisRepository(c.db, c.historique, horloge: c.horloge);
    final clientDemo = (await c.db.customSelect('SELECT id FROM client WHERE supprime = 0 LIMIT 1').getSingle()).read<String>('id');
    // Devis de démo (la petite démo n'en a pas) : ajouté à la liste de la démo.
    final devisDemo = await devisRepo.creer(
      clientId: clientDemo,
      lignes: const [SaisieLigneDevis(designation: 'Démo', quantite: 1, prixUnitaire: 10)],
      surServeur: true,
      acteur: const Acteur(utilisateurId: null, appareilId: DemoService.appareil),
    );
    final liste = jsonDecode(
      (await c.db.customSelect("SELECT valeur FROM parametre WHERE cle = '${DemoService.cle}'").getSingle()).read<String>('valeur'),
    ) as Map<String, dynamic>;
    final lignesDevis = [
      for (final r in await c.db.customSelect("SELECT id FROM devis_ligne WHERE devis_id = '$devisDemo'").get()) r.read<String>('id'),
    ];
    liste['devis'] = [devisDemo];
    liste['devis_ligne'] = lignesDevis;
    await ecrire("UPDATE parametre SET valeur = ? WHERE cle = '${DemoService.cle}'", [jsonEncode(liste)]);
    final v2 = await devisRepo.nouvelleVersion(devisDemo, acteur: acteur);

    await demo.retirer();
    expect(await nb("SELECT COUNT(*) AS n FROM affectation WHERE supprime = 0 AND id = '$affReelle'"), 0);
    expect(await nb("SELECT COUNT(*) AS n FROM devis WHERE supprime = 0 AND id = '$v2'"), 0);
    expect(await nb('SELECT COUNT(*) AS n FROM devis_ligne WHERE supprime = 0'), 0);
    expect(await nb('SELECT COUNT(*) AS n FROM affectation WHERE supprime = 0'), 0);
    expect(await nb('SELECT COUNT(*) AS n FROM machine WHERE supprime = 0'), 0);
  });

  test('un devis en brouillon se supprime ; la version précédente redevient brouillon', () async {
    final repo = DevisRepository(c.db, c.historique, horloge: c.horloge);
    final acteur = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    final client = (await c.db.customSelect('SELECT id FROM client WHERE supprime = 0 LIMIT 1').getSingle()).read<String>('id');
    final v1 = await repo.creer(
      clientId: client,
      lignes: const [SaisieLigneDevis(designation: 'Axe', quantite: 2, prixUnitaire: 1000)],
      surServeur: true,
      acteur: acteur,
    );
    await repo.changerStatut(v1, 'envoye', acteur: acteur);
    final v2 = await repo.nouvelleVersion(v1, acteur: acteur);
    await expectLater(repo.supprimerBrouillon(v1, acteur: acteur), throwsA(isA<DevisException>()), reason: 'remplacé : pas un brouillon');
    await repo.supprimerBrouillon(v2, acteur: acteur);
    expect(await nb("SELECT COUNT(*) AS n FROM devis WHERE supprime = 0 AND id = '$v2'"), 0);
    expect((await c.db.customSelect("SELECT statut FROM devis WHERE id = '$v1'").getSingle()).read<String>('statut'), 'brouillon');
    await repo.changerStatut(v1, 'envoye', acteur: acteur);
    await expectLater(repo.supprimerBrouillon(v1, acteur: acteur), throwsA(isA<DevisException>()), reason: 'envoyé : gardé');
  });

  test('files des machines : une machine archivée disparaît sans redémarrer', () async {
    final h = HistoriqueRepository(c.db, horloge: c.horloge);
    final atelier = AtelierRepository(c.db, h, FluxRepository(c.db, h), horloge: c.horloge);
    final recues = <List<FileMachine>>[];
    final abo = atelier.surveillerFiles().listen(recues.add);
    addTearDown(abo.cancel);
    await pumpEventQueue();
    final avant = recues.last.length;
    expect(avant, greaterThan(1));
    final m = recues.last.first.machine.id;
    await ecrire('UPDATE machine SET actif = 0 WHERE id = ?', [m]);
    await pumpEventQueue();
    expect(recues.last.length, avant - 1);
    expect(recues.last.any((f) => f.machine.id == m), isFalse);
  });

  test('« Fiches non rendues » ne compte que ce que l’écran Saisie montre', () async {
    final t = TableauDeBordRepository(c.db, horloge: c.horloge);
    final aff = (await c.db
        .customSelect(
          "SELECT a.id, o.piece_id FROM affectation a JOIN operation o ON o.id = a.operation_id "
          "WHERE a.supprime = 0 AND a.statut IN ('en_file','en_cours') LIMIT 1",
        )
        .getSingle());
    final now = c.horloge.maintenant().toUtc().toIso8601String();
    Future<void> fiche(String id, String affectation, String piece) => ecrire(
      "INSERT INTO fiche_imprimee (id, piece_id, affectation_id, date_impression, statut, created_at, updated_at) VALUES (?, ?, ?, ?, 'en_attente', ?, ?)",
      [id, piece, affectation, now, now, now],
    );
    final base = (await t.surveillerCompteurs().first).fichesNonRendues;
    await fiche('f1', aff.read<String>('id'), aff.read<String>('piece_id'));
    expect((await t.surveillerCompteurs().first).fichesNonRendues, base + 1);
    await ecrire('UPDATE piece SET supprime = 1 WHERE id = ?', [aff.read<String>('piece_id')]);
    expect((await t.surveillerCompteurs().first).fichesNonRendues, lessThanOrEqualTo(base), reason: 'pièce supprimée');
  });
}
