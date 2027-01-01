import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/journee_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/domain/services/auth_service.dart';
import 'package:usiflow/domain/services/demo_service.dart';

import '../helpers.dart';

void main() {
  test('mode démo : atelier complet chargé, numérotation réelle intacte, retiré d’un clic', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    final demo = DemoService(c.db, hachage: const Hachage.rapide(), horloge: c.horloge);
    expect(await demo.estChargee(), isFalse);
    await demo.charger();
    expect(await demo.estChargee(), isTrue);
    await demo.charger(); // deuxième appel sans effet

    Future<int> nb(String sql) async => (await c.db.customSelect(sql).getSingle()).read<int>('n');
    expect(await nb("SELECT COUNT(*) AS n FROM piece WHERE supprime = 0"), 9);
    expect(await nb("SELECT COUNT(*) AS n FROM piece WHERE supprime = 0 AND numero LIKE 'DEMO-%'"), 9);
    expect(await nb("SELECT COUNT(*) AS n FROM machine WHERE supprime = 0"), 3);
    final etapes = (await c.db.customSelect('SELECT DISTINCT etape_actuelle AS e FROM piece').get())
        .map((r) => r.read<String>('e'))
        .toSet();
    expect(etapes, containsAll(['commande', 'ingenieur', 'achats', 'fabrication', 'controle']));

    // Machines en direct : une en marche, une en pause.
    final atelier = AtelierRepository(
      c.db,
      HistoriqueRepository(c.db, horloge: c.horloge),
      FluxRepository(c.db, HistoriqueRepository(c.db)),
      horloge: c.horloge,
    );
    final files = await atelier.surveillerFiles().first;
    expect(files.expand((f) => f.travaux).where((t) => t.enCours), hasLength(1));
    expect(files.expand((f) => f.travaux).where((t) => t.enPause), hasLength(1));
    // Arrêts du jour visibles dans l'écran Journée.
    final arrets = await JourneeRepository(c.db, HistoriqueRepository(c.db), horloge: c.horloge).arretsDuJour(c.horloge.maintenant());
    expect(arrets.arrets, isNotEmpty);

    // Une vraie commande prend toujours CMD-…-00001.
    final admin = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    final client = await ClientsRepository(
      c.db,
      c.historique,
      horloge: c.horloge,
    ).creer(const SaisieClient(societe: 'Vrai client'), acteur: admin);
    final commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    final id = await commandes.creer(
      SaisieCommande(
        clientId: client,
        delai: DateTime.utc(2026, 12, 30),
        lignes: const [SaisieLigne(designation: 'X', quantite: 1)],
      ),
      acteur: admin,
      surServeur: true,
    );
    expect((await commandes.pieces(id)).single.numero, 'CMD-2026-00001-01');

    final retirees = await demo.retirer();
    expect(retirees, greaterThan(20));
    expect(await demo.estChargee(), isFalse);
    expect(await nb("SELECT COUNT(*) AS n FROM piece WHERE supprime = 0"), 1, reason: 'seule la vraie pièce reste');
    expect(await nb("SELECT COUNT(*) AS n FROM machine WHERE supprime = 0"), 0);
    expect(await nb("SELECT COUNT(*) AS n FROM client WHERE supprime = 0"), 1);

    // Recharger après retrait : pas de conflit de numéros.
    await demo.charger();
    expect(await nb("SELECT COUNT(*) AS n FROM piece WHERE supprime = 0"), 10);
  });

  test('retirer la démo garde le client de démo utilisé par une vraie commande', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    final demo = DemoService(c.db, hachage: const Hachage.rapide(), horloge: c.horloge);
    await demo.charger();
    Future<int> nb(String sql) async => (await c.db.customSelect(sql).getSingle()).read<int>('n');
    final admin = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    final clientDemo = (await c.db.customSelect('SELECT id FROM client WHERE supprime = 0 ORDER BY societe LIMIT 1').getSingle())
        .read<String>('id');
    final commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientDemo,
        delai: DateTime.utc(2026, 12, 30),
        lignes: const [SaisieLigne(designation: 'Vraie pièce', quantite: 1)],
      ),
      acteur: admin,
      surServeur: true,
    );
    final clientsAvant = await nb('SELECT COUNT(*) AS n FROM client WHERE supprime = 0');
    expect(clientsAvant, greaterThan(1));
    await demo.retirer();
    expect(
      await nb("SELECT COUNT(*) AS n FROM client WHERE supprime = 0 AND id = '$clientDemo'"),
      1,
      reason: 'utilisé par une vraie commande',
    );
    expect(await nb('SELECT COUNT(*) AS n FROM client WHERE supprime = 0'), 1, reason: 'les autres clients de démo partent');
    expect(await nb("SELECT COUNT(*) AS n FROM commande WHERE supprime = 0 AND id = '$id'"), 1);
    expect(await nb("SELECT COUNT(*) AS n FROM piece WHERE supprime = 0"), 1);

    // Base abîmée par l'ancien retrait (≤ v0.3.35) : réparée à l'ouverture.
    await c.db.customStatement("UPDATE client SET supprime = 1 WHERE id = '$clientDemo'");
    expect(await c.db.reparerClientsCaches(), 1);
    expect(await nb("SELECT COUNT(*) AS n FROM client WHERE supprime = 0 AND id = '$clientDemo'"), 1);
    expect(await c.db.reparerClientsCaches(), 0, reason: 'les autres clients de démo, non utilisés, restent retirés');
  });

  test('essais faits sur la démo : numéros DEMO-…, retirés avec elle, aucun double au rechargement', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    final demo = DemoService(c.db, hachage: const Hachage.rapide(), horloge: c.horloge);
    final admin = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc-1');
    Future<int> nb(String sql) async => (await c.db.customSelect(sql).getSingle()).read<int>('n');
    final flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    final livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
    final encaissements = EncaissementsRepository(c.db, c.historique, flux, horloge: c.horloge);

    /// BL + facture + paiement d'un vrai appareil sur [pieces].
    Future<(String, String)> livrer(List<String> pieces) async {
      for (final p in pieces) {
        await c.db.customStatement(
          "UPDATE piece SET etape_actuelle = 'livraison', quantite_acceptee = quantite, quantite_livree = 0, prix_final = 100 WHERE id = '$p'",
        );
      }
      final client =
          (await c.db
                  .customSelect(
                    "SELECT c.client_id AS id FROM piece p JOIN commande c ON c.id = p.commande_id WHERE p.id = '${pieces.first}'",
                  )
                  .getSingle())
              .read<String>('id');
      final numero = await livraisons.creerBl(clientId: client, quantites: {for (final p in pieces) p: 1}, surServeur: true, acteur: admin);
      final bl = (await (c.db.select(c.db.livraisons)..where((l) => l.numeroBl.equals(numero))).getSingle()).id;
      final f = await encaissements.facturer(bl, surServeur: true, acteur: admin);
      await encaissements.enregistrer(livraisonId: bl, montant: 50, mode: 'especes', acteur: admin);
      return (numero, f.numero);
    }

    Future<List<String>> piecesDemo() async => [
      for (final r in await c.db.customSelect("SELECT id FROM piece WHERE supprime = 0 AND numero LIKE 'DEMO-%' ORDER BY numero").get())
        r.read<String>('id'),
    ];

    await demo.charger();
    final clients = await nb('SELECT COUNT(*) AS n FROM client WHERE supprime = 0');
    final (bl, facture) = await livrer([(await piecesDemo()).first]);
    expect(bl, startsWith('DEMO-BL-'));
    expect(facture, startsWith('DEMO-FAC-'));
    expect(await nb('SELECT IFNULL(MAX(dernier_numero), 0) AS n FROM sequence'), 0, reason: 'aucun vrai numéro pris');
    await demo.retirer();
    for (final t in [
      'client',
      'machine',
      'piece',
      'livraison',
      'livraison_ligne',
      'facture',
      'paiement',
      'article_client',
      'client_contact',
    ]) {
      expect(await nb('SELECT COUNT(*) AS n FROM $t WHERE supprime = 0'), 0, reason: t);
    }

    // État laissé par v0.3.44 : la pièce est partie, son BL (vrai numéro) et le client sont restés.
    await c.db.customStatement("UPDATE livraison SET supprime = 0, numero_bl = 'BL-2026-09999'");
    await c.db.customStatement('UPDATE livraison_ligne SET supprime = 0');
    await c.db.customStatement('UPDATE facture SET supprime = 0');
    await c.db.customStatement('UPDATE paiement SET supprime = 0');
    await c.db.customStatement('UPDATE client SET supprime = 0 WHERE id IN (SELECT client_id FROM livraison)');
    await demo.recharger();
    expect(await nb('SELECT COUNT(*) AS n FROM client WHERE supprime = 0'), clients);
    expect(await nb("SELECT COUNT(*) AS n FROM client WHERE supprime = 0 AND societe LIKE '%(2)%'"), 0);
    expect(await nb("SELECT COUNT(*) AS n FROM livraison WHERE supprime = 0 AND numero_bl = 'BL-2026-09999'"), 0);

    // Un BL avec une vraie pièce est à l'atelier : il garde son vrai numéro et tout ce qu'il touche.
    final clientDemo = (await c.db.customSelect('SELECT id, societe FROM client WHERE supprime = 0 ORDER BY societe LIMIT 1').getSingle());
    final cmd = await CommandesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieCommande(
        clientId: clientDemo.read<String>('id'),
        delai: DateTime.utc(2026, 12, 30),
        lignes: const [SaisieLigne(designation: 'Vraie pièce', quantite: 2)],
      ),
      acteur: admin,
      surServeur: true,
    );
    final vraie = (await (c.db.select(c.db.pieces)..where((p) => p.commandeId.equals(cmd))).getSingle()).id;
    final (blMixte, factureMixte) = await livrer([vraie, (await piecesDemo()).first]);
    expect(blMixte, startsWith('BL-'));
    expect(factureMixte, isNot(startsWith('DEMO')));
    await demo.recharger();
    expect(await nb("SELECT COUNT(*) AS n FROM livraison WHERE supprime = 0 AND numero_bl = '$blMixte'"), 1);
    expect(
      await nb(
        "SELECT COUNT(*) AS n FROM livraison_ligne WHERE supprime = 0 AND livraison_id = (SELECT id FROM livraison WHERE numero_bl = '$blMixte')",
      ),
      2,
    );
    expect(
      await nb(
        "SELECT COUNT(*) AS n FROM paiement WHERE supprime = 0 AND livraison_id = (SELECT id FROM livraison WHERE numero_bl = '$blMixte')",
      ),
      1,
    );
    // Le client gardé est repris, pas doublé.
    expect(await nb('SELECT COUNT(*) AS n FROM client WHERE supprime = 0'), clients);
    expect(await nb("SELECT COUNT(*) AS n FROM client WHERE supprime = 0 AND id = '${clientDemo.read<String>('id')}'"), 1);
  });

  test('démo : un compte par rôle, tous avec demo1234 et 1111, retirés avec elle', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    final demo = DemoService(c.db, hachage: const Hachage.rapide(), horloge: c.horloge);
    expect(await demo.surveillerComptes().first, isEmpty);
    await demo.charger();
    final comptes = await demo.surveillerComptes().first;
    expect(comptes.map((u) => u.identifiant).toSet(), DemoService.comptesBureau.map((x) => x.identifiant).toSet());
    for (final u in comptes) {
      expect(await c.auth.connexionMotDePasse(u.identifiant!, DemoService.motDePasse, appareilId: 'pc'), isA<ConnexionReussie>());
    }
    for (final u in await c.utilisateurs.avecPin()) {
      expect(await c.auth.connexionPin(u.id, DemoService.pinOuvriers, appareilId: 'tel'), isA<ConnexionReussie>());
    }
    await demo.retirer();
    expect(await demo.surveillerComptes().first, isEmpty);
    expect(await c.auth.connexionMotDePasse('demo.chef', DemoService.motDePasse, appareilId: 'pc'), isNot(isA<ConnexionReussie>()));
    await demo.charger(); // rechargée : pas de conflit d'identifiant
    expect(await demo.surveillerComptes().first, hasLength(DemoService.comptesBureau.length));
  });

  test('retirée puis rechargée : mêmes identifiants, connexion possible ; compte modifié toujours proposé', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    await c.creerAdmin();
    final demo = DemoService(c.db, hachage: const Hachage.rapide());
    final attendus = [for (final x in DemoService.comptesBureau) x.identifiant];
    await demo.charger();
    for (var i = 0; i < 2; i++) {
      await demo.recharger();
      final comptes = await demo.surveillerComptes().first;
      expect(comptes.map((u) => u.identifiant), unorderedEquals(attendus));
      expect(DemoService.estAncienne(comptes), isFalse);
      for (final x in attendus) {
        expect(await c.auth.connexionMotDePasse(x, DemoService.motDePasse, appareilId: 'pc'), isA<ConnexionReussie>(), reason: x);
      }
    }
    // Accès modifiés depuis un vrai PC : le compte reste sur l'écran de connexion.
    Future<void> modifier(String sql) => c.db.customUpdate(sql, updates: {c.db.utilisateurs});
    await modifier("UPDATE utilisateur SET appareil_origine = 'pc-1' WHERE identifiant = 'demo.achats'");
    expect(await demo.surveillerComptes().first, hasLength(attendus.length));
    // Démo d'une ancienne version : un chef sans identifiant, aucun compte du bureau.
    await modifier("UPDATE utilisateur SET identifiant = NULL, acces = NULL WHERE identifiant LIKE 'demo.%'");
    expect(DemoService.estAncienne(await demo.surveillerComptes().first), isTrue);
    await demo.recharger();
    expect((await demo.surveillerComptes().first).map((u) => u.identifiant), unorderedEquals(attendus));
    await demo.retirer();
    expect(await demo.surveillerComptes().first, isEmpty);
  });

  test('restes d’une ancienne démo : la grande démo se charge quand même, un seul compte par rôle (PC d’Adel, 2027-01-01)', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    final admin = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc-1');
    final demo = DemoService(c.db, hachage: const Hachage.rapide());
    Future<int> nb(String sql) async => (await c.db.customSelect(sql).getSingle()).read<int>('n');
    const comptes = "SELECT COUNT(*) AS n FROM utilisateur WHERE supprime = 0 AND actif = 1 AND identifiant LIKE 'demo.%'";
    // De vraies lignes portent les noms de la grande démo : elles arrêtaient le chargement.
    final haas = await MachinesRepository(c.db, c.historique).creer(
      const SaisieMachine(nom: 'Centre 1 - Haas VF-2', type: 'Centre', ouvrierIds: {}),
      acteur: admin,
    );
    await ClientsRepository(c.db, c.historique).creer(const SaisieClient(societe: 'SARL Méca Blida (démo)'), acteur: admin);
    await demo.charger();
    // Chaque compte a été ouvert une fois : ses préférences d'écran viennent du vrai PC.
    for (final u in await demo.surveillerComptes().first) {
      await c.db
          .into(c.db.preferencesUtilisateur)
          .insert(
            PreferencesUtilisateurCompanion.insert(utilisateurId: u.id, cle: 'vue', valeur: '1', appareilOrigine: const Value('pc-1')),
          );
    }
    // L'administrateur s'est mis sur une machine de démo.
    final tour = (await c.db.customSelect("SELECT id FROM machine WHERE nom LIKE 'Tour CN 1%'").getSingle()).read<String>('id');
    await c.db
        .into(c.db.utilisateurMachines)
        .insert(
          UtilisateurMachinesCompanion.insert(utilisateurId: admin.utilisateurId!, machineId: tour, appareilOrigine: const Value('pc-1')),
        );
    await demo.chargerGrande();
    expect(await demo.nombreCommandes(), 520);
    expect(await demo.surveillerTravailReel().first, isFalse);
    expect(await demo.estIncomplete(), isFalse);
    expect(await nb(comptes), DemoService.comptesBureau.length + 1);
    expect(await nb("SELECT COUNT(*) AS n FROM machine WHERE supprime = 0 AND id = '$tour'"), 0);
    await demo.retirer();
    expect(await nb(comptes), 0);
    expect(await nb('SELECT COUNT(*) AS n FROM machine WHERE supprime = 0'), 1);
    expect(await nb("SELECT COUNT(*) AS n FROM machine WHERE supprime = 0 AND id = '$haas'"), 1);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('état laissé par v0.3.42 : comptes en double fermés au démarrage, démo vide signalée puis rechargée', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    await c.creerAdmin();
    final demo = DemoService(c.db, hachage: const Hachage.rapide());
    await demo.charger();
    final anciens = await demo.surveillerComptes().first;
    Future<void> sql(String s) => c.db.customUpdate(s, updates: c.db.allTables.toSet());
    await sql(
      "UPDATE utilisateur_role SET supprime = 1 WHERE utilisateur_id IN (SELECT id FROM utilisateur WHERE identifiant LIKE 'demo.%')",
    );
    await sql("UPDATE utilisateur SET identifiant = identifiant || '11', appareil_origine = 'garde' WHERE identifiant LIKE 'demo.%'");
    for (final t in [
      'commande',
      'piece',
      'parametre',
      'affectation',
      'operation',
      'pointage',
      'machine',
      'client',
      'achat',
      'controle',
      'lot',
    ]) {
      await sql("DELETE FROM $t WHERE appareil_origine = 'demo'".replaceAll('DELETE FROM $t', 'UPDATE $t SET supprime = 1'));
    }
    await sql("DELETE FROM parametre WHERE cle = '${DemoService.cle}'");
    await demo.charger();
    await sql("UPDATE utilisateur SET identifiant = identifiant || '12' WHERE identifiant LIKE 'demo.%' AND identifiant NOT LIKE '%1'");
    await sql("UPDATE commande SET supprime = 1 WHERE appareil_origine = 'demo'"); // arrêtée au milieu : aucune commande
    expect(await demo.estIncomplete(), isTrue);
    await demo.reparerComptes();
    expect(await demo.reparerComptes(), 0, reason: 'une seule fois');
    final l = await (c.db.select(c.db.utilisateurs)..where((u) => u.identifiant.isNotNull() & u.actif.equals(true))).get();
    expect(l.map((u) => u.identifiant), unorderedEquals(['admin', for (final x in DemoService.comptesBureau) x.identifiant]));
    expect(
      l.map((u) => u.id).toSet().intersection(anciens.map((u) => u.id).toSet()),
      isEmpty,
      reason: 'les comptes sans droits sont fermés',
    );
    for (final x in DemoService.comptesBureau) {
      expect(await c.auth.connexionMotDePasse(x.identifiant, DemoService.motDePasse, appareilId: 'pc'), isA<ConnexionReussie>());
    }
    await demo.recharger();
    expect(await demo.estIncomplete(), isFalse);
    expect(await demo.surveillerComptes().first, hasLength(DemoService.comptesBureau.length));
    await demo.retirer();
    expect(await demo.reparerComptes(), 0);
  });

  test('chargement interrompu (erreur au milieu) : rien ne reste, l’erreur remonte, on peut recommencer', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    await c.creerAdmin();
    final demo = DemoService(c.db, hachage: const Hachage.rapide());
    await expectLater(demo.chargerGrande(progression: (f, t) => f == 3 ? throw StateError('panne') : null), throwsA(isA<StateError>()));
    expect(demo.occupe, isFalse);
    expect(await demo.estChargee(), isFalse);
    expect(await demo.nombreCommandes(), 0);
    expect(await demo.surveillerComptes().first, isEmpty);
    // Deux clics : un seul chargement.
    await Future.wait([demo.charger(), demo.charger()]);
    expect(await demo.surveillerComptes().first, hasLength(DemoService.comptesBureau.length));
  });
}
