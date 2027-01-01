import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/device/config_appareil.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, stabiliser;
import 'grand_essai_test.dart' show Essai, polices;

/// Le programme d'essai de 6 jours écrit pour Adel (3 clients, 7 commandes, 14 pièces), joué par
/// les écrans à ses heures, avec chaque résultat attendu. Le réseau (Wi-Fi coupé, PC éteint) est
/// joué par les tests de simulation : ici le téléphone et le PC partagent la même base.
void main() {
  setUpAll(polices);

  testWidgets('programme de 6 jours : chaque résultat attendu, 22 000 DA à encaisser à la fin', (t) async {
    final db = (await t.runAsync(() => baseDeTest(serveur: false)))!;
    final e = Essai(t, db);
    late final atelier = AtelierRepository(db, e.histo, e.flux, horloge: e.horloge);
    void a(int jour, int h, [int m = 0]) => e.horloge.valeur = DateTime.utc(2027, 1, 3 + jour, h, m);
    Future<Map<String, Object?>> ligne(String sql) => e.lire(() async => (await db.customSelect(sql).getSingle()).data);
    Future<num> nombre(String sql) async => (await ligne(sql)).values.first! as num;
    Future<double> minutes(String nom) async {
      final id = (await e.piece(nom)).id;
      return e.lire(() async => (await e.flux.tempsReelMinutes(id)).toDouble());
    }

    Future<void> etape(String nom, String attendue) async => expect((await e.piece(nom)).etapeActuelle, attendue, reason: '$nom ${e.erreurTel()}');

    // ---------------------------------------------------------------- gestes du PC
    Future<void> commande(String client, List<(String, int)> lignes, {bool nouveau = false, int? reprise}) async {
      await e.aller('commandes');
      await e.bouton('nouvelle-commande');
      if (nouveau) {
        await e.bouton('cmd-nouveau-client');
        await e.saisir('c-societe', client);
        await e.bouton('c-enregistrer');
      } else {
        await t.tap(e.k('cmd-client'));
        await stabiliser(t);
        await t.enterText(find.descendant(of: e.k('cmd-client'), matching: find.byType(EditableText)), client.substring(0, 4));
        await stabiliser(t);
        await e.toucher(find.widgetWithText(MenuItemButton, client).last);
      }
      await e.bouton('cmd-delai');
      await e.toucher(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
      for (final (i, (nom, q)) in lignes.indexed) {
        if (i > 0) await e.bouton('cmd-ajouter-ligne');
        if (reprise == i) {
          await t.enterText(e.k('cmd-designation-$i'), nom.substring(0, 3));
          await stabiliser(t);
          await e.toucher(find.textContaining(nom).last);
          expect(t.widget<TextFormField>(e.k('cmd-designation-$i')).controller!.text, nom, reason: 'pièce proposée puis reprise');
        } else {
          await e.saisir('cmd-designation-$i', nom);
        }
        await e.saisir('cmd-quantite-$i', '$q');
      }
      await e.bouton('cmd-enregistrer');
      expect(e.k('cmd-enregistrer'), findsNothing, reason: e.erreurTel());
      expect(find.textContaining('Valider ${lignes.length} pièce'), findsWidgets, reason: e.erreurTel());
      await e.toucher(e.kd('valider-commande-'));
      for (final (nom, _) in lignes) {
        expect(
          await nombre("SELECT COUNT(*) FROM piece WHERE designation = '$nom' AND etape_actuelle = 'ingenieur'"),
          1,
          reason: '$nom en Préparation',
        );
      }
    }

    // La pièce « Axe Ø30×120 » existe deux fois (commandes A et D) : la plus récente.
    Future<String> id(String nom) async =>
        (await ligne("SELECT id FROM piece WHERE designation = '$nom' AND supprime = 0 ORDER BY numero DESC LIMIT 1"))['id']! as String;

    Future<void> preparer(String nom, List<(String, String, String)> ops, {String brut = 'Ø35 × 125'}) async {
      final p = await id(nom);
      await e.aller('preparation');
      await e.bouton('preparer-$p');
      await e.saisir('gamme-brut', brut);
      for (final (i, (op, type, min)) in ops.indexed) {
        if (e.k('gamme-op-$i').evaluate().isEmpty) await e.bouton('gamme-ajouter');
        await e.saisir('gamme-op-$i', op);
        await e.saisir('gamme-min-$i', min);
        await e.toucher(find.byType(DropdownButtonFormField<String?>).at(i + 1));
        await e.texte(type);
      }
      await e.bouton('gamme-enregistrer');
      await e.bouton('avancer-$p');
      expect((await ligne("SELECT etape_actuelle AS x FROM piece WHERE id = '$p'"))['x'], 'achats', reason: nom);
    }

    Future<void> acheter(String nom, {String? achat, String? stock, String? prix}) async {
      final p = await id(nom);
      await e.aller('achats');
      await e.bouton('acheter-$p');
      if (stock != null) await e.toucher(find.descendant(of: e.k('achat-provenance'), matching: find.text(achat == null ? 'Du stock' : 'Stock + achat')));
      await e.toucher(find.descendant(of: find.byType(AlertDialog), matching: find.text('m')).first);
      if (stock != null) await e.saisir('achat-quantite-stock', stock);
      if (achat != null) await e.saisir('achat-quantite', achat);
      if (prix != null) {
        final champ = find.ancestor(of: find.text('Prix total payé'), matching: find.byType(TextFormField));
        await t.ensureVisible(champ);
        await t.enterText(champ, prix);
      }
      await e.bouton('achat-valider');
      expect((await ligne("SELECT etape_actuelle AS x FROM piece WHERE id = '$p'"))['x'], 'fabrication', reason: '$nom ${e.erreurTel()}');
    }

    Future<void> article(String matiere, String diametre, String q) async {
      await e.aller('stock');
      await e.bouton('stock-nouvel-article');
      // Première fois : la matière s'ajoute depuis la même fenêtre, et elle est choisie.
      await e.bouton('article-nouvelle-matiere');
      await e.saisir('matiere-nom', matiere);
      await e.bouton('matiere-enregistrer');
      expect(find.descendant(of: e.k('article-matiere'), matching: find.text(matiere)), findsWidgets);
      await e.saisir('article-cote-0', diametre);
      await e.saisir('article-quantite', q);
      await e.bouton('article-enregistrer');
      expect(e.k('article-enregistrer'), findsNothing, reason: e.erreurTel());
    }

    /// [op] : 1 ou 2.
    Future<void> affecter(String nom, List<(String, String, int?)> lignes, {bool suite = false}) async {
      final p = await id(nom);
      await e.aller('affectation');
      await e.saisir('affectation-recherche', nom);
      await stabiliser(t);
      await e.toucher(suite ? e.kd('affecter-$p-') : e.k('affecter-$p'));
      for (final (i, (machine, ouvrier, q)) in lignes.indexed) {
        final choix = 'choix-machine-${await e.id('machine', 'nom', machine)}';
        // D'un autre type que celui de la gamme : repliée sous « Autres machines ».
        if (e.k(choix).evaluate().isEmpty) await e.toucher(e.kd('affecter-autres-machines-'));
        await e.bouton(choix);
        await e.bouton('choix-ouvrier-${await e.id('utilisateur', 'nom', ouvrier)}');
        if (q != null) await e.saisir('affecter-quantite', '$q');
        await stabiliser(t);
        if (i < lignes.length - 1) await e.bouton('affecter-ajouter-machine');
      }
      await e.bouton('affecter-valider');
      expect(e.k('affecter-valider'), findsNothing, reason: '$nom ${e.erreurTel()}');
      await e.saisir('affectation-recherche', '');
      await stabiliser(t);
    }

    Future<void> controler(String nom, {String? mode, int? quantite, int rejet = 0, String? motif, String? decision}) async {
      await e.aller('controle');
      await e.bouton('controler-${await id(nom)}');
      if (mode != null) await e.texte(mode);
      if (quantite != null) await e.saisir('controle-quantite', '$quantite');
      if (rejet > 0) {
        await e.saisir('controle-rejet', '$rejet');
        await stabiliser(t);
        if (motif != null) {
          // Sans motif, c'est refusé.
          await t.tap(e.k('controle-valider'), warnIfMissed: false);
          await stabiliser(t);
          expect(e.k('controle-valider'), findsOneWidget, reason: 'rejet sans motif impossible');
          await e.texte(motif);
        } else {
          await e.toucher(e.kd('rejet-'));
        }
        if (decision != null) await e.bouton('decision-$decision');
      }
      await e.bouton('controle-valider');
      expect(e.k('controle-valider'), findsNothing, reason: '$nom ${e.erreurTel()}');
    }

    Future<void> prix(String nom, String montant) async {
      final p = await id(nom);
      await e.aller('tarification');
      await e.bouton('prix-$p');
      await e.saisir('prix-saisie', montant);
      await e.bouton('prix-valider');
      expect((await ligne("SELECT etape_actuelle AS x FROM piece WHERE id = '$p'"))['x'], 'livraison', reason: '$nom ${e.erreurTel()}');
    }

    Future<String> livrer(String client, Map<String, int> q) async {
      await e.aller('livraison');
      await e.texte('À livrer');
      final c = await e.id('client', 'societe', client);
      if (e.k('bl-rien-$c').evaluate().isNotEmpty) await e.bouton('bl-rien-$c');
      for (final x in q.entries) {
        await e.saisir('bl-qte-${await id(x.key)}', '${x.value}');
      }
      final avant = await e.nb('livraison');
      await e.bouton('creer-bl-$c');
      expect(await e.nb('livraison'), avant + 1, reason: 'BL créé : $client ${e.erreurTel()}');
      return (await ligne('SELECT id FROM livraison ORDER BY numero_bl DESC LIMIT 1'))['id']! as String;
    }

    Future<double> du() async {
      final tous = await e.lire(e.enc.aEncaisser);
      return tous.fold<double>(0, (s, b) => s + b.reste);
    }

    // ---------------------------------------------------------------- gestes du téléphone
    Future<void> debut(String qui, String nom) async {
      await e.tel(qui);
      await e.ouvrirTravail();
      expect(find.text(nom), findsWidgets, reason: '$qui voit $nom : ${e.erreurTel()}');
      await e.bouton('bouton-debut');
    }

    Future<void> fin(String qui, int q) async {
      await e.tel(qui);
      await e.ouvrirTravail();
      await e.bouton('bouton-fin');
      await e.saisir('fin-quantite', '$q');
      await e.bouton('fin-valider');
      expect(e.k('fin-valider'), findsNothing, reason: e.erreurTel());
    }

    Future<void> heure(String cle, String h, String m) async {
      await e.bouton(cle);
      final champs = find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField));
      await t.enterText(champs.at(0), h);
      await t.enterText(champs.at(1), m);
      await e.toucher(find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextButton)).last);
    }

    // ================================================================ Jour 1
    a(1, 8);
    await e.ouvrir(const ConfigAppareil(appareilId: 'pc-1'), const Size(1456, 819), adminExiste: false);
    await e.bouton('mode-serveur');
    await e.bouton('mode-continuer');
    for (final (c, v) in [('atelier', 'Atelier Essai'), ('nom', 'Adel M.'), ('identifiant', 'adel'), ('mdp', 'atelier2027'), ('mdp2', 'atelier2027')]) {
      await e.saisir('assistant-$c', v);
    }
    await e.bouton('assistant-creer');
    await e.aller('parametres');
    await e.onglet('Machines');
    await e.machine('Tour CN 1', 'Tour CN');
    await e.machine('Tour conventionnel', 'Tour conventionnel');
    await e.machine('Fraiseuse CN', 'Fraiseuse CN');
    await e.onglet('Utilisateurs');
    await e.utilisateur('Karim', 'ouvrier', machines: ['Tour CN 1', 'Tour conventionnel']);
    await e.utilisateur('Youcef', 'ouvrier', machines: ['Fraiseuse CN', 'Tour conventionnel']);
    await e.utilisateur('Nadia', 'achats', identifiant: 'nadia');
    await e.utilisateur('Riad', 'controle', identifiant: 'riad');

    a(1, 9);
    await commande('SARL Hydraulique Blida', [('Axe Ø30×120', 20), ('Bague Ø50', 10)], nouveau: true);
    a(1, 9, 15);
    await preparer('Axe Ø30×120', [('Tournage CN', 'Tour CN', '6')]);
    await preparer('Bague Ø50', [('Tournage CN', 'Tour CN', '8')], brut: 'Ø55 × 45');
    a(1, 9, 30);
    await article('CuSn12', '55', '1');
    await acheter('Axe Ø30×120', achat: '3', prix: '4500');
    await acheter('Bague Ø50', stock: '0,5');
    final cu = await e.lire(() async => (await db.customSelect('SELECT SUM(quantite) AS q FROM mouvement_stock WHERE supprime = 0').getSingle()).read<double>('q'));
    expect(cu, 0.5, reason: 'il reste 0,5 m au Stock');
    a(1, 9, 45);
    await affecter('Axe Ø30×120', [('Tour CN 1', 'Karim', null)]);
    await affecter('Bague Ø50', [('Tour CN 1', 'Karim', null)]);
    a(1, 10);
    await debut('Karim', 'Axe Ø30×120');
    a(1, 10, 10);
    await e.bouton('bouton-pause');
    await e.texte('Réglage');
    a(1, 10, 15);
    await e.bouton('bouton-reprise');
    a(1, 10, 40);
    await fin('Karim', 20);
    await etape('Axe Ø30×120', 'controle');
    expect(await minutes('Axe Ø30×120'), closeTo(35, 1));
    await e.pc('adel');
    a(1, 10, 45);
    await controler('Axe Ø30×120', mode: 'Échantillon');
    await etape('Axe Ø30×120', 'tarification');
    a(1, 11);
    await debut('Karim', 'Bague Ø50');
    a(1, 11, 30);
    await fin('Karim', 10);
    await e.pc('adel');
    await controler('Bague Ø50', mode: '100 %');
    a(1, 11, 45);
    await prix('Axe Ø30×120', '1200');
    await prix('Bague Ø50', '2500');
    final blA = await livrer('SARL Hydraulique Blida', {'Axe Ø30×120': 20, 'Bague Ø50': 10});
    expect(await du(), 49000);
    await e.encaisser(blA);
    await etape('Axe Ø30×120', 'archive');
    await etape('Bague Ø50', 'archive');

    // ================================================================ Jour 2
    a(2, 8);
    await e.pc('adel');
    await commande('EURL Agro-Pièces Mitidja', [('Flasque Ø120×25', 6), ('Arbre Ø40×300', 4)], nouveau: true);
    await commande('SNC Frères Benali', [('Entretoise Ø25×15', 100)], nouveau: true);
    await preparer('Flasque Ø120×25', [('Tournage', 'Tour CN', '12'), ('Fraisage', 'Fraiseuse CN', '6')]);
    await preparer('Arbre Ø40×300', [('Tournage', 'Tour CN', '25'), ('Fraisage', 'Fraiseuse CN', '10')], brut: 'Ø45 × 305');
    await preparer('Entretoise Ø25×15', [('Tournage', 'Tour CN', '2')]);
    a(2, 8, 35);
    await acheter('Flasque Ø120×25', achat: '1');
    await acheter('Entretoise Ø25×15', achat: '2');
    await article('42CrMo4', '45', '0,5');
    await acheter('Arbre Ø40×300', achat: '1', stock: '0,5');
    a(2, 8, 50);
    await affecter('Flasque Ø120×25', [('Tour CN 1', 'Karim', null)]);
    await affecter('Flasque Ø120×25', [('Fraiseuse CN', 'Youcef', null)], suite: true);
    await affecter('Entretoise Ø25×15', [('Tour CN 1', 'Karim', 60), ('Tour conventionnel', 'Youcef', 40)]);
    a(2, 9);
    await debut('Karim', 'Flasque Ø120×25');
    a(2, 9, 30);
    await e.bouton('bouton-pretes');
    await e.saisir('fin-quantite', '3');
    await e.texte('Confirmer');
    a(2, 9, 35);
    await e.tel('Youcef');
    await e.ouvrirTravail();
    expect(e.k('flux-pretes'), findsOneWidget);
    await debut('Youcef', 'Flasque Ø120×25');
    a(2, 10, 10);
    await fin('Karim', 6);
    a(2, 10, 30);
    await fin('Youcef', 6);
    await etape('Flasque Ø120×25', 'controle');
    a(2, 10, 35);
    await debut('Karim', 'Entretoise Ø25×15');
    a(2, 10, 40);
    await debut('Youcef', 'Entretoise Ø25×15');
    a(2, 11, 15);
    await fin('Youcef', 40);
    a(2, 11, 40);
    await fin('Karim', 60);
    await etape('Entretoise Ø25×15', 'controle');
    expect((await e.piece('Entretoise Ø25×15')).quantiteFaite, 100);
    await e.pc('riad');
    a(2, 11, 45);
    await controler('Flasque Ø120×25', rejet: 1, motif: 'Cote hors tolérance');
    await e.pc('adel');
    await e.bouton('nav-notifications');
    expect(find.textContaining('Pièces rejetées à réaffecter (1)'), findsWidgets, reason: e.erreurTel());
    await affecter('Flasque Ø120×25', [('Fraiseuse CN', 'Youcef', null)]);
    a(2, 11, 52);
    await debut('Youcef', 'Flasque Ø120×25');
    a(2, 12);
    await fin('Youcef', 1);
    await e.pc('riad');
    await controler('Flasque Ø120×25');
    await etape('Flasque Ø120×25', 'tarification');
    expect((await e.piece('Flasque Ø120×25')).quantiteAcceptee, 6);

    // ================================================================ Jour 3
    a(3, 8);
    await e.pc('adel');
    await commande('SARL Hydraulique Blida', [('Axe Ø30×120', 10), ('Écrou spécial M24', 30)], reprise: 0);
    await preparer('Axe Ø30×120', [('Tournage CN', 'Tour CN', '6')]);
    await preparer('Écrou spécial M24', [('Tournage', 'Tour CN', '5')]);
    await acheter('Axe Ø30×120', achat: '1,5');
    await acheter('Écrou spécial M24', achat: '2', prix: '6000');
    await affecter('Arbre Ø40×300', [('Tour CN 1', 'Karim', null)]);
    await affecter('Arbre Ø40×300', [('Fraiseuse CN', 'Youcef', null)], suite: true);
    a(3, 8, 30);
    await debut('Karim', 'Arbre Ø40×300');
    a(3, 9, 25);
    await fin('Karim', 4);
    // Papier pour l'op. 20.
    a(3, 10, 40);
    await e.pc('adel');
    await e.aller('saisie');
    await e.saisir('saisie-recherche', 'Arbre');
    await stabiliser(t);
    await e.toucher(e.kd('saisir-'));
    await heure('fiche-debut', '9', '50');
    await heure('fiche-fin', '10', '35');
    await e.bouton('fiche-valider');
    expect(find.text('Fiche saisie'), findsWidgets, reason: e.erreurTel());
    await etape('Arbre Ø40×300', 'controle');
    a(3, 10, 45);
    await affecter('Écrou spécial M24', [('Tour CN 1', 'Karim', null)]);
    a(3, 10, 55);
    await e.tel('Karim');
    await e.ouvrirTravail();
    expect(e.k('oublie-debut'), findsOneWidget);
    final affEcrou = (await ligne(
      "SELECT a.id FROM affectation a JOIN operation o ON o.id = a.operation_id JOIN piece p ON p.id = o.piece_id WHERE p.designation = 'Écrou spécial M24'",
    ))['id']! as String;
    final karim = Acteur(utilisateurId: await e.id('utilisateur', 'nom', 'Karim'), appareilId: 'tel');
    // Le sélecteur d'heure lit l'heure réelle du téléphone : même appel que le bouton.
    await e.lire(() => atelier.debut(affEcrou, acteur: karim, horodatage: DateTime.utc(2027, 1, 6, 10, 45), declare: true));
    a(3, 11, 30);
    await fin('Karim', 30);
    await e.bouton('fin-par-erreur');
    a(3, 11, 40);
    await fin('Karim', 30);
    await etape('Écrou spécial M24', 'controle');
    expect(await minutes('Écrou spécial M24'), closeTo(55, 1), reason: '10:45 → 11:40');
    await e.pc('adel');
    await affecter('Axe Ø30×120', [('Tour CN 1', 'Karim', null)]);
    await e.aller('saisie');
    await e.saisir('saisie-recherche', 'Axe');
    await stabiliser(t);
    await e.bouton('sans-temps-${await id('Axe Ø30×120')}');
    await e.bouton('jai-compris');
    await e.bouton('sans-temps-confirmer');
    expect((await ligne("SELECT etape_actuelle AS x FROM piece WHERE id = '${await id('Axe Ø30×120')}'"))['x'], 'controle');
    await controler('Arbre Ø40×300');
    await controler('Écrou spécial M24');
    await controler('Axe Ø30×120');
    await controler('Entretoise Ø25×15', rejet: 2, decision: 'rebut');
    expect(find.textContaining('2 au rebut'), findsWidgets, reason: e.erreurTel());
    expect((await e.piece('Entretoise Ø25×15')).quantiteAcceptee, 98);

    // ================================================================ Jour 4
    a(4, 8);
    await e.pc('adel');
    for (final (n, p) in [('Flasque Ø120×25', '3000'), ('Arbre Ø40×300', '6500'), ('Entretoise Ø25×15', '250'), ('Axe Ø30×120', '1200'), ('Écrou spécial M24', '700')]) {
      await prix(n, p);
    }
    a(4, 8, 30);
    final blC1 = await livrer('SNC Frères Benali', {'Entretoise Ø25×15': 50});
    expect(t.widget<TextField>(e.k('bl-qte-${await id('Entretoise Ø25×15')}')).controller!.text, '48');
    await e.aller('livraison');
    await e.texte('À encaisser');
    await e.bouton('encaisser-$blC1');
    await e.bouton('mode-cheque');
    expect(t.widget<TextField>(e.k('encaisser-montant')).controller!.text.replaceAll(RegExp(r'[^0-9]'), ''), startsWith('12500'));
    await e.bouton('encaisser-valider');
    expect(e.k('panneau-cheques'), findsOneWidget);
    a(4, 8, 45);
    final blB = await livrer('EURL Agro-Pièces Mitidja', {'Flasque Ø120×25': 6, 'Arbre Ø40×300': 4});
    await e.encaisser(blB, montant: '22000', mode: 'ccp');
    await e.aller('livraison');
    await e.texte('À encaisser');
    expect(await du(), 22000);
    a(4, 9);
    final blD = await livrer('SARL Hydraulique Blida', {'Axe Ø30×120': 10, 'Écrou spécial M24': 30});
    expect(await du(), 22000 + 33000);
    await e.encaisser(blD);
    await etape('Écrou spécial M24', 'archive');
    a(4, 9, 30);
    await commande('SNC Frères Benali', [('Plaque 100×80', 12), ('Poulie Ø150', 2)]);
    await preparer('Plaque 100×80', [('Fraisage', 'Fraiseuse CN', '15')]);
    await preparer('Poulie Ø150', [('Tournage', 'Tour CN', '30'), ('Fraisage', 'Fraiseuse CN', '10')]);
    await acheter('Plaque 100×80', achat: '2');
    await acheter('Poulie Ø150', achat: '1');
    await affecter('Plaque 100×80', [('Fraiseuse CN', 'Youcef', null)]);
    await affecter('Poulie Ø150', [('Tour CN 1', 'Karim', null)]);
    await affecter('Poulie Ø150', [('Fraiseuse CN', 'Youcef', null)], suite: true);
    a(4, 10);
    await debut('Youcef', 'Plaque 100×80');
    await debut('Karim', 'Poulie Ø150');
    a(4, 10, 15);
    await e.tel('Youcef');
    await e.ouvrirTravail();
    await e.bouton('bouton-pause');
    await e.texte('Panne');
    await e.pc('adel');
    await e.aller('parametres');
    await e.onglet('Machines');
    final fraiseuse = await e.id('machine', 'nom', 'Fraiseuse CN');
    await e.bouton('panne-$fraiseuse');
    a(4, 10, 20);
    await e.tel('Karim');
    await e.ouvrirTravail();
    await e.bouton('signaler-probleme');
    await e.saisir('texte-saisie', 'plan pas clair : gorge de la poulie');
    await e.bouton('texte-valider');
    await e.pc('adel');
    await e.aller('a-faire');
    await e.texte('Messages de l’atelier');
    await e.toucher(e.kd('repondre-'));
    await e.saisir('texte-saisie', 'gorge 38°');
    await e.bouton('texte-valider');
    await e.tel('Karim');
    expect(find.textContaining('gorge 38°'), findsWidgets);
    await e.toucher(e.kd('jai-vu-'));
    a(4, 10, 45);
    await e.pc('adel');
    await e.aller('parametres');
    await e.onglet('Machines');
    await e.bouton('panne-$fraiseuse');
    await e.tel('Youcef');
    await e.ouvrirTravail();
    await e.bouton('bouton-reprise');
    a(4, 11);
    await fin('Karim', 2);
    a(4, 11, 40);
    await fin('Youcef', 12);
    await etape('Plaque 100×80', 'controle');
    a(4, 11, 50);
    await e.pc('adel');
    await commande('EURL Agro-Pièces Mitidja', [('Bride Ø80', 8), ('Couvercle Ø90', 5)]);
    await preparer('Bride Ø80', [('Tournage', 'Tour CN', '10'), ('Fraisage', 'Fraiseuse CN', '8')]);
    await preparer('Couvercle Ø90', [('Tournage', 'Tour CN', '10'), ('Fraisage', 'Fraiseuse CN', '5')], brut: 'Ø95 × 30');
    await acheter('Bride Ø80', achat: '1');
    await article('Alu 2017', '95', '1');
    await acheter('Couvercle Ø90', stock: '0,5');
    await affecter('Bride Ø80', [('Tour CN 1', 'Karim', null)]);
    await affecter('Bride Ø80', [('Fraiseuse CN', 'Youcef', null)], suite: true);
    await affecter('Couvercle Ø90', [('Tour CN 1', 'Karim', null)]);

    // ================================================================ Jour 5
    a(5, 8, 5);
    await debut('Karim', 'Bride Ø80');
    a(5, 8, 10);
    await debut('Youcef', 'Poulie Ø150');
    a(5, 8, 35);
    await fin('Youcef', 2);
    a(5, 8, 50);
    await fin('Karim', 8);
    await etape('Poulie Ø150', 'controle');
    a(5, 9, 10);
    await e.pc('adel');
    await e.aller('livraison');
    await e.texte('À encaisser');
    await e.toucher(e.kd('cheque-rejete-'));
    await e.saisir('texte-saisie', 'sans provision');
    await e.bouton('texte-valider');
    expect(e.k('encaisser-$blC1'), findsOneWidget);
    expect(await du(), 22000 + 12500);
    await e.encaisser(blC1);
    a(5, 9, 30);
    await e.aller('livraison');
    await e.texte('Bons de livraison');
    await e.bouton('menu-bl-$blB');
    await e.bouton('bl-retour');
    await e.choisir('retour-piece', 'Flasque');
    await e.saisir('retour-qte', '1');
    await e.saisir('retour-motif', 'bavure');
    await e.bouton('retour-retouche');
    await e.bouton('retour-valider');
    await etape('Flasque Ø120×25', 'fabrication');
    await affecter('Flasque Ø120×25', [('Fraiseuse CN', 'Youcef', null)]);
    await debut('Youcef', 'Flasque Ø120×25');
    a(5, 9, 35);
    await fin('Youcef', 1);
    await e.pc('adel');
    await controler('Flasque Ø120×25');
    if ((await e.piece('Flasque Ø120×25')).etapeActuelle == 'tarification') {
      await e.aller('tarification');
      await e.bouton('prix-${await id('Flasque Ø120×25')}');
      await e.bouton('prix-valider');
    }
    await livrer('EURL Agro-Pièces Mitidja', {'Flasque Ø120×25': 1});
    expect(await du(), 22000, reason: 'relivrée sans deuxième facture');

    a(5, 9, 40);
    await debut('Youcef', 'Bride Ø80');
    a(5, 9, 58);
    await fin('Youcef', 8);
    await e.pc('adel');

    // Retour arrière.
    a(5, 10);
    await etape('Bride Ø80', 'controle');
    await e.aller('controle');
    await e.bouton('retour-${await id('Bride Ø80')}');
    await e.toucher(e.kd('motif-choix-'));
    await e.bouton('motif-valider');
    await etape('Bride Ø80', 'fabrication');
    await e.aller('affectation');
    await affecter('Bride Ø80', [('Fraiseuse CN', 'Youcef', null)]);
    await debut('Youcef', 'Bride Ø80');
    a(5, 10, 10);
    await fin('Youcef', 8);
    await debut('Karim', 'Couvercle Ø90');
    await e.pc('adel');
    final couvercle = await id('Couvercle Ø90');
    await e.saisir('recherche', 'Couvercle');
    await stabiliser(t);
    await e.bouton('fiche-de-$couvercle');
    await e.bouton('fiche-retour-$couvercle');
    await e.toucher(e.kd('motif-choix-'));
    await e.bouton('motif-valider');
    // La matière prise au stock revient-elle ? Puis : une machine travaille dessus.
    await e.bouton('matiere-rendue-oui');
    await e.bouton('machine-au-travail-ok');
    await etape('Couvercle Ø90', 'achats');
    await e.tel('Karim');
    await e.ouvrirTravail();
    expect(find.text('Couvercle Ø90'), findsNothing);
    await e.pc('adel');
    await acheter('Couvercle Ø90', stock: '0,5');
    a(5, 10, 40);
    final blC2 = await livrer('SNC Frères Benali', {'Entretoise Ø25×15': 48});
    await e.encaisser(blC2, mode: 'cheque');
    await e.toucher(e.kd('cheque-encaisse-'));
    await etape('Entretoise Ø25×15', 'archive');
    expect(await du(), 22000);

    // ================================================================ Jour 6
    a(6, 8);
    await e.tel('Adel M.');
    await e.ecran('commandes');
    await e.attendre(e.k('tel-nouvelle-commande'));
    await e.bouton('tel-nouvelle-commande');
    await e.bouton('tel-choisir-client');
    await e.toucher(find.text('SARL Hydraulique Blida').last);
    await e.bouton('tel-cmd-delai');
    await e.toucher(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
    const g = [('Douille Ø20', 40, '300'), ('Cale 50×50', 20, '400'), ('Goupille Ø10', 50, '150')];
    for (final (i, (nom, q, _)) in g.indexed) {
      if (i > 0) await e.bouton('tel-ligne-ajouter');
      await e.saisir('tel-ligne-$i', nom);
      await t.enterText(find.widgetWithText(TextField, '1').last, '$q');
      await stabiliser(t);
    }
    await e.validerTel();
    for (final (nom, q, _) in g) {
      expect((await e.piece(nom)).quantite, q);
    }
    if ((await e.piece('Cale 50×50')).etapeActuelle == 'commande') {
      await e.toucher(e.kd('valider-'));
      await e.etape('Cale 50×50', 'ingenieur');
    }
    for (final (nom, _, _) in g) {
      await e.actionTel('preparation', 'preparer', nom);
      await e.saisir('tel-brut', 'Ø22 × 35');
      await e.saisir('tel-op-0', nom.startsWith('Cale') ? 'Fraisage' : 'Tournage');
      await e.saisir('tel-op-min-0', '3');
      await e.validerTel();
      await e.actionTel('preparation', 'avancer', nom);
      await e.validerTel();
      await e.etape(nom, 'achats');
    }
    await e.tel('Nadia');
    for (final (nom, _, _) in g) {
      await e.actionTel('achats', 'acheter', nom);
      await e.saisir('tel-quantite-achat', '2');
      await e.validerTel();
      await e.etape(nom, 'fabrication');
    }
    await e.tel('Adel M.');
    for (final (nom, _, _) in g) {
      await e.actionTel('affectation', 'affecter', nom);
      final cale = nom.startsWith('Cale');
      await e.choisir('tel-machine', cale ? 'Fraiseuse CN' : 'Tour CN 1');
      await e.bouton('tel-ouvrier-${await e.id('utilisateur', 'nom', cale ? 'Youcef' : 'Karim')}');
      await e.validerTel();
    }
    a(6, 8, 30);
    await debut('Karim', 'Douille Ø20');
    a(6, 8, 32);
    await debut('Youcef', 'Cale 50×50');
    a(6, 9, 30);
    await fin('Youcef', 20);
    a(6, 10);
    await fin('Karim', 40);
    a(6, 10, 5);
    await debut('Karim', 'Goupille Ø10');
    a(6, 10, 15);
    await e.tel('Riad');
    for (final nom in ['Cale 50×50', 'Douille Ø20']) {
      await e.actionTel('controle', 'controler', nom);
      await e.validerTel();
      await e.etape(nom, 'tarification');
    }
    a(6, 11, 45);
    await fin('Karim', 50);
    for (final (nom, m) in [('Douille Ø20', 90), ('Cale 50×50', 58), ('Goupille Ø10', 100), ('Plaque 100×80', 70)]) {
      expect(await minutes(nom), closeTo(m, 1), reason: nom);
    }
    a(6, 11, 50);
    await e.pc('adel');
    for (final nom in ['Plaque 100×80', 'Poulie Ø150', 'Goupille Ø10']) {
      await controler(nom);
    }
    await prix('Plaque 100×80', '1800');
    await prix('Poulie Ø150', '9000');
    for (final (nom, _, p) in g) {
      await prix(nom, p);
    }
    final blE = await livrer('SNC Frères Benali', {'Plaque 100×80': 12, 'Poulie Ø150': 2});
    expect(await du(), 22000 + 39600);
    await e.encaisser(blE);
    final blG = await livrer('SARL Hydraulique Blida', {for (final (nom, q, _) in g) nom: q});
    expect(await du(), 22000 + 27500);
    await e.encaisser(blG);
    expect(await du(), 22000);
    await e.texte('À encaisser');
    expect(find.textContaining(RegExp(r'Reste à encaisser.*22.000')), findsWidgets, reason: e.erreurTel());
    await e.etat();
    await fermer(t, db);
  }, timeout: const Timeout(Duration(minutes: 20)));
}
