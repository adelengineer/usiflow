import 'dart:io';
import 'dart:math' show Random;

import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:flutter/gestures.dart' show HitTestTarget;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/providers.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, lancer, stabiliser;
import 'bureau_telephone_widget_test.dart' show bureauDirect, telephone;

/// Le grand essai (idée d'Adel, 01/01/2027) : un programme VIDE, puis un atelier entier monté et
/// utilisé seulement par les écrans, chacun avec SON compte, sur PC et sur téléphone.
class Essai {
  Essai(this.t, this.db);
  final WidgetTester t;
  final AppDatabase db;
  final horloge = HorlogeFixe(DateTime.utc(2027, 1, 4, 8));
  late final histo = HistoriqueRepository(db, horloge: horloge);
  late final flux = FluxRepository(db, histo, horloge: horloge);
  late final enc = EncaissementsRepository(db, histo, flux, horloge: horloge);
  bool surTel = false;

  Future<T> lire<T>(Future<T> Function() f) async => (await t.runAsync(f)) as T;
  Future<String> id(String table, String colonne, String valeur) async => lire(
    () async => (await db.customSelect('SELECT id FROM "$table" WHERE "$colonne" = ? AND supprime = 0', variables: [Variable.withString(valeur)]).getSingle())
        .read<String>('id'),
  );
  Future<Piece> piece(String nom) =>
      lire(() => (db.select(db.pieces)..where((p) => p.designation.equals(nom) & p.supprime.equals(false))).getSingle());
  Future<int> nb(String sql) => lire(() async => (await db.customSelect('SELECT COUNT(*) AS n FROM $sql').getSingle()).read<int>('n'));

  Finder k(String cle) => find.byKey(Key(cle));
  Finder kd(String debut) => find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith(debut));

  /// Comme une personne : fait défiler jusqu'au bouton, appuie ; il doit vraiment recevoir l'appui.
  Future<void> toucher(Finder f) async {
    for (var i = 0; i < 6 && f.evaluate().isEmpty; i++) {
      await stabiliser(t);
    }
    expect(f, findsWidgets, reason: erreurTel());
    await t.ensureVisible(f.first);
    await t.pump(const Duration(milliseconds: 300));
    final r = t.hitTestOnBinding(t.getCenter(f.first));
    final cible = t.renderObject(f.first);
    expect(r.path.any((e) => e.target == cible || _dedans(e.target, cible)), isTrue, reason: 'bouton couvert : ${f.describeMatch(Plurality.many)}');
    await t.tap(f.first, warnIfMissed: false);
    await stabiliser(t);
    expect(t.takeException(), isNull);
  }

  static bool _dedans(HitTestTarget x, RenderObject cible) {
    for (Object? o = x; o is RenderObject; o = o.parent) {
      if (o == cible) return true;
    }
    return false;
  }

  Future<void> bouton(String cle) => toucher(k(cle));
  Future<void> texte(String s) => toucher(find.text(s).last);
  Future<void> saisir(String cle, String v) async {
    await t.ensureVisible(k(cle));
    await t.enterText(k(cle), v);
    await t.pump(const Duration(milliseconds: 50));
  }

  /// Liste déroulante : l'ouvre et prend la ligne qui contient [valeur].
  Future<void> choisir(String cle, String valeur) async {
    await bouton(cle);
    await toucher(find.textContaining(valeur).last);
  }

  Future<void> entree() async {
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await stabiliser(t);
  }

  Future<void> _ouvrir(ConfigAppareil c, Size taille, {bool adminExiste = true}) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    await lancer(
      t,
      db,
      config: c,
      adminExiste: adminExiste,
      taille: taille,
      extra: [horlogeProvider.overrideWithValue(horloge), if (c.mode == ModeAppareil.telephone) ...bureauDirect(db)],
    );
  }

  Future<void> pc(String identifiant, [String mdp = 'atelier2027']) async {
    await _ouvrir(const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur), const Size(1456, 819));
    surTel = false;
    await saisir('login-identifiant', identifiant);
    await saisir('login-mdp', mdp);
    await bouton('login-valider');
  }

  Future<void> tel(String nom, [String pin = '1111']) async {
    final u = await id('utilisateur', 'nom', nom);
    await _ouvrir(telephone, const Size(390, 844));
    surTel = true;
    await t.scrollUntilVisible(k('carte-$u'), 150, scrollable: find.byType(Scrollable).first);
    await toucher(k('carte-$u'));
    if (k('pin-1').evaluate().isNotEmpty) {
      for (final c in pin.split('')) {
        await t.tap(k('pin-$c'));
        await t.pump();
      }
      await stabiliser(t);
    }
  }

  Future<void> onglet(String nom) async {
    final liste = Scrollable.maybeOf(t.element(kd('onglet-').first));
    if (k('onglet-$nom').evaluate().isEmpty) liste?.position.jumpTo(0);
    await t.pump();
    if (k('onglet-$nom').evaluate().isEmpty) liste?.position.jumpTo(liste.position.maxScrollExtent);
    await bouton('onglet-$nom');
  }

  Future<void> aller(String section) => bouton('nav-$section');

  Future<void> utilisateur(String nom, String role, {String? identifiant, List<String> autres = const [], List<String> machines = const []}) async {
    await bouton('ajouter-utilisateur');
    await saisir('u-nom', nom);
    for (final r in [role, ...autres]) {
      await bouton('u-role-$r');
    }
    for (final m in machines) {
      await bouton('u-machine-${await id('machine', 'nom', m)}');
    }
    if (identifiant != null) {
      await saisir('u-identifiant', identifiant);
      await saisir('u-mdp', 'atelier2027');
    }
    await saisir('u-pin', '1111');
    await bouton('u-enregistrer');
    expect(k('u-enregistrer'), findsNothing, reason: 'fenêtre fermée : $nom');
  }

  Future<void> machine(String nom, String type, {String taux = '2500'}) async {
    await bouton('ajouter-machine');
    await saisir('m-nom', nom);
    await saisir('m-type', type);
    await saisir('m-taux', taux);
    await bouton('m-enregistrer');
    expect(k('m-enregistrer'), findsNothing, reason: nom);
  }

  Future<void> commande(String client, List<(String, int, String)> lignes, {int jours = 7}) async {
    await aller('commandes');
    await bouton('nouvelle-commande');
    await t.tap(k('cmd-client'));
    await stabiliser(t);
    await t.enterText(find.descendant(of: k('cmd-client'), matching: find.byType(EditableText)), client.substring(0, 4));
    await stabiliser(t);
    await toucher(find.widgetWithText(MenuItemButton, client).last);
    await bouton('cmd-delai');
    await toucher(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
    for (final (i, (nom, q, _)) in lignes.indexed) {
      if (i > 0) await bouton('cmd-ajouter-ligne');
      await saisir('cmd-designation-$i', nom);
      await saisir('cmd-quantite-$i', '$q');
    }
    await bouton('cmd-enregistrer');
    expect(k('cmd-enregistrer'), findsNothing, reason: 'commande enregistrée');
  }

  Future<void> etat() async {
    print('@@ ecran : ${[for (final w in find.byType(Text).evaluate()) (w.widget as Text).data].whereType<String>().join(' | ')}');
    for (final p in await lire(() => db.select(db.pieces).get())) {
      print('@@ ${p.numero} ${p.designation} ${p.etapeActuelle} ${p.statut} q${p.quantite} f${p.quantiteFaite} a${p.quantiteAcceptee} l${p.quantiteLivree} prix ${p.prixFinal}');
    }
  }

  String cles() => [for (final w in find.byWidgetPredicate((w) => w.key is ValueKey<String>).evaluate()) (w.widget.key! as ValueKey<String>).value].join(' ');

  void menu(String qui) {
    print('@@ menu $qui : ${[for (final w in kd('nav-').evaluate()) (w.widget.key! as ValueKey<String>).value.substring(4)].join(' ')}');
    expect(k('nav-parametres'), findsNothing, reason: '$qui ne règle pas les comptes');
  }

  Future<void> preparer(String nom, String brut, List<(String, String?, String)> ops, {bool premiere = false, String? traitement}) async {
    final p = (await piece(nom)).id;
    await aller('preparation');
    await bouton('preparer-$p');
    await saisir('gamme-brut', brut);
    for (final (i, (op, type, min)) in ops.indexed) {
      if (k('gamme-op-$i').evaluate().isEmpty) await bouton('gamme-ajouter');
      await saisir('gamme-op-$i', op);
      await saisir('gamme-min-$i', min);
      if (type != null) {
        await toucher(find.byType(DropdownButtonFormField<String?>).at(i + 1));
        await texte(type);
      }
    }
    if (premiere) await bouton('gamme-premiere-0');
    if (traitement != null) {
      await bouton('gamme-ajouter');
      await saisir('gamme-op-${ops.length}', traitement);
      await bouton('gamme-externe-${ops.length}');
      await saisir('gamme-fournisseur-${ops.length}', 'Galva Blida');
    }
    await bouton('gamme-enregistrer');
    expect(k('gamme-enregistrer'), findsNothing, reason: 'gamme enregistrée : $nom');
    await bouton('avancer-$p');
    expect((await piece(nom)).etapeActuelle, 'achats', reason: nom);
  }

  Future<void> affecter(String nom, String machine, {String? ouvrier, bool suite = false}) async {
    final p = (await piece(nom)).id;
    await aller('affectation');
    await toucher(kd('affecter-$p${suite ? '-' : ''}'));
    await bouton('choix-machine-${await id('machine', 'nom', machine)}');
    if (ouvrier != null) await bouton('choix-ouvrier-${await id('utilisateur', 'nom', ouvrier)}');
    await bouton('affecter-valider');
    expect(k('affecter-valider'), findsNothing, reason: 'affectée : $nom');
  }

  /// L'ouvrier, sur son téléphone : DÉBUT, du temps, FIN.
  Future<void> travailler(String ouvrier, String nom, {required int bonnes, int rebut = 0, int minutes = 30}) async {
    await tel(ouvrier);
    expect(find.text(nom), findsWidgets, reason: '$ouvrier voit $nom');
    await bouton('bouton-debut');
    horloge.avancer(Duration(minutes: minutes));
    await bouton('bouton-fin');
    await saisir('fin-quantite', '$bonnes');
    if (rebut > 0) {
      await saisir('fin-rebut', '$rebut');
      await saisir('fin-motif-rebut', 'outil cassé');
    }
    await bouton('fin-valider');
    expect(k('fin-valider'), findsNothing);
  }

  /// Le bureau saisit DÉBUT puis FIN d'un ouvrier sans téléphone.
  Future<void> travailPc(String nom, {required int bonnes, int rebut = 0, int minutes = 30}) async {
    await aller('affectation');
    final aff = await lire(
      () async => (await db
              .customSelect(
                "SELECT a.id FROM affectation a JOIN operation o ON o.id = a.operation_id JOIN piece p ON p.id = o.piece_id "
                "WHERE p.designation = ? AND a.statut = 'en_file' AND a.supprime = 0 ORDER BY o.ordre LIMIT 1",
                variables: [Variable.withString(nom)],
              )
              .getSingle())
          .read<String>('id'),
    );
    await bouton('pc-demarrer-$aff');
    await bouton('pc-valider');
    horloge.avancer(Duration(minutes: minutes));
    await bouton('pc-terminer-$aff');
    await saisir('pc-quantite', '$bonnes');
    if (rebut > 0) {
      await saisir('pc-rebut', '$rebut');
      await saisir('pc-motif-rebut', 'casse');
    }
    await bouton('pc-valider');
    expect(k('pc-valider'), findsNothing, reason: 'FIN saisie au bureau : $nom');
  }

  Future<void> prix(String nom, String montant, {bool total = false}) async {
    await aller('tarification');
    await bouton('prix-${(await piece(nom)).id}');
    if (total) await toucher(find.descendant(of: k('prix-mode'), matching: find.byType(Text)).last);
    await saisir('prix-saisie', montant);
    await bouton('prix-valider');
    expect(k('prix-valider'), findsNothing, reason: 'prix fait : $nom');
    expect((await piece(nom)).etapeActuelle, 'livraison', reason: nom);
  }

  /// Livre : seules les pièces de [q] partent ; rend l'id du BL.
  Future<String> livrer(String client, Map<String, int> q) async {
    await aller('livraison');
    await texte('À livrer');
    final c = await id('client', 'societe', client);
    if (k('bl-rien-$c').evaluate().isNotEmpty) await bouton('bl-rien-$c');
    for (final x in q.entries) {
      await saisir('bl-qte-${(await piece(x.key)).id}', '${x.value}');
    }
    final avant = await nb('livraison');
    await bouton('creer-bl-$c');
    expect(await nb('livraison'), avant + 1, reason: 'BL créé : $client');
    return lire(() async => (await db.customSelect('SELECT id FROM livraison ORDER BY numero_bl DESC LIMIT 1').getSingle()).read<String>('id'));
  }

  Future<void> encaisser(String bl, {String? montant, String mode = 'especes'}) async {
    await aller('livraison');
    await texte('À encaisser');
    await bouton('encaisser-$bl');
    if (montant != null) await saisir('encaisser-montant', montant);
    await bouton('mode-$mode');
    await bouton('encaisser-valider');
    expect(k('encaisser-valider'), findsNothing, reason: 'encaissé');
  }

  /// Téléphone de l'ouvrier : « Mon travail ».
  Future<void> ouvrirTravail() async {
    if (k('bouton-debut').evaluate().isNotEmpty || k('menu-tel-travail').evaluate().isEmpty) return;
    await bouton('menu-tel-travail');
  }

  /// Téléphone de bureau : ouvre l'écran (menu du bas ou « Mes écrans »).
  Future<void> ecran(String nom) async {
    for (var i = 0; i < 4 && k('bureau-$nom').evaluate().isEmpty && k('menu-tel-$nom').evaluate().isEmpty; i++) {
      if (k('menu-tel-plus').evaluate().isNotEmpty) await bouton('menu-tel-plus');
      await stabiliser(t);
    }
    if (k('menu-tel-$nom').evaluate().isNotEmpty) await bouton('menu-tel-$nom');
    await attendre(k('recherche-tel'));
  }

  /// Les écrans de bureau répondent hors du temps simulé.
  Future<void> attendre(Finder f) async {
    for (var i = 0; i < 12 && f.evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await stabiliser(t);
    }
    expect(f, findsWidgets, reason: erreurTel());
  }

  Future<void> etape(String nom, String attendue) async {
    for (var i = 0; i < 12 && (await piece(nom)).etapeActuelle != attendue; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await stabiliser(t);
    }
    expect((await piece(nom)).etapeActuelle, attendue, reason: '$nom : ${erreurTel()}');
  }

  String erreurTel() => [for (final w in find.byType(Text).evaluate()) (w.widget as Text).data].join(' | ');

  Future<void> actionTel(String nomEcran, String action, String nom) async {
    final p = (await piece(nom)).id;
    await ecran(nomEcran);
    await saisir('recherche-tel', nom);
    await t.pump(const Duration(milliseconds: 500)); // la recherche part après une courte attente
    await attendre(k('$action-$p'));
    for (var i = 0; i < 12 && find.byType(LinearProgressIndicator).evaluate().isNotEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await stabiliser(t);
    }
    await bouton('$action-$p');
  }

  Future<void> validerTel() async {
    await bouton('feuille-valider');
    for (var i = 0; i < 12 && k('feuille-valider').evaluate().isNotEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await stabiliser(t);
    }
    expect(k('feuille-valider'), findsNothing, reason: erreurTel());
  }

  Future<void> controler(String nom, {int rejet = 0, String? decision}) async {
    await aller('controle');
    await bouton('controler-${(await piece(nom)).id}');
    if (rejet > 0) {
      await saisir('controle-rejet', '$rejet');
      await stabiliser(t);
      await toucher(kd('rejet-'));
      if (decision != null) await bouton('decision-$decision');
    }
    await bouton('controle-valider');
    expect(k('controle-valider'), findsNothing, reason: 'contrôle fait : $nom');
  }
}

/// Programme vide : assistant, machines, comptes, clients.
Future<void> monter(Essai e) async {
  // ------------------------------------------------------------------ 1. Programme vide
  await e._ouvrir(const ConfigAppareil(appareilId: 'pc-1'), const Size(1456, 819), adminExiste: false);
  await e.bouton('mode-serveur');
  await e.bouton('mode-continuer');
  for (final (c, v) in [('atelier', 'Atelier Blida'), ('nom', 'Adel M.'), ('identifiant', 'adel'), ('mdp', 'atelier2027'), ('mdp2', 'atelier2027')]) {
    await e.saisir('assistant-$c', v);
  }
  await e.bouton('assistant-creer');
  expect(find.text('À faire maintenant'), findsWidgets);

  // ------------------------------------------------------------------ 2. Machines, personnes, clients
  await e.aller('parametres');
  await e.onglet('Machines');
  await e.machine('Tour CN 1', 'Tour CN');
  await e.machine('Fraiseuse 1', 'Fraiseuse CN', taux: '3000');
  await e.machine('Rectifieuse', 'Rectifieuse');
  await e.onglet('Utilisateurs');
  await e.utilisateur('Nadia', 'ingenieur', identifiant: 'nadia');
  await e.utilisateur('Amine', 'achats', identifiant: 'amine');
  await e.utilisateur('Samira', 'controle', identifiant: 'samira');
  await e.utilisateur('Leila', 'livraison', identifiant: 'leila');
  await e.utilisateur('Farid', 'facturation', identifiant: 'farid');
  await e.utilisateur('Karim', 'ouvrier', machines: ['Tour CN 1']);
  await e.utilisateur('Yacine', 'ouvrier', machines: ['Fraiseuse 1']);
  await e.utilisateur('Omar', 'ouvrier', identifiant: 'omar', autres: ['controle'], machines: ['Rectifieuse', 'Tour CN 1']);
  expect(await e.nb('utilisateur WHERE supprime = 0'), 9);
  await e.onglet('Clients');
  for (final (n, tel) in [('SARL Atlas', '0550000001'), ('شركة النور', '0660000002'), ('EURL Sud Meca', '0770000003')]) {
    await e.bouton('ajouter-client');
    await e.saisir('c-societe', n);
    await e.saisir('c-tel', tel);
    await e.bouton('c-enregistrer');
    expect(e.k('c-enregistrer'), findsNothing);
  }
}

void main() {
  // Les vraies polices : celle des tests, plus large, ferait déborder à tort.
  setUpAll(() async {
    for (final famille in ['IBMPlexSans', 'IBMPlexSansArabic']) {
      final p = FontLoader(famille);
      for (final g in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        p.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$famille-$g.ttf').readAsBytesSync())));
      }
      await p.load();
    }
  });

  testWidgets('grand essai : du programme vide à l’archive, chacun avec son compte', (t) async {
    final db = (await t.runAsync(() => baseDeTest(serveur: false)))!;
    final e = Essai(t, db);

    await monter(e);

    // ------------------------------------------------------------------ 3. Commandes
    await e.commande('SARL Atlas', [('Axe cannelé', 10, ''), ('Bride zinguée', 4, '')]);
    await e.commande('شركة النور', [('مسنن Z24', 6, '')]);
    await e.commande('EURL Sud Meca', [('Vis M12', 50, ''), ('Moyeu', 3, '')]);
    expect(await e.nb("piece WHERE etape_actuelle = 'commande'"), 5);
    for (var i = 0; i < 3; i++) {
      await e.toucher(e.kd('valider-commande-'));
    }
    expect(await e.nb("piece WHERE etape_actuelle = 'ingenieur'"), 5);

    // ------------------------------------------------------------------ 4. Chacun son compte
    await e.pc('nadia');
    e.menu('Nadia');
    await e.preparer('Axe cannelé', 'Ø45 × 220', [('Tournage', 'Tour CN', '6'), ('Fraisage cannelures', 'Fraiseuse CN', '8')]);
    await e.preparer('Bride zinguée', 'Plat 120 × 20', [('Fraisage', 'Fraiseuse CN', '12')], traitement: 'Zingage');
    await e.preparer('مسنن Z24', 'Ø60 × 40', [('Taillage', 'Fraiseuse CN', '15')], premiere: true);
    await e.preparer('Vis M12', 'Ø14 × 3000', [('Tournage', 'Tour CN', '1,5')]);
    await e.preparer('Moyeu', 'Ø90 × 60', [('Tournage', 'Tour CN', '20')]);

    await e.pc('amine');
    e.menu('Amine');
    await e.aller('achats');
    for (final (n, q) in [('Axe cannelé', '28'), ('مسنن Z24', '6,5'), ('Vis M12', '4'), ('Moyeu', '9')]) {
      await e.bouton('acheter-${(await e.piece(n)).id}');
      await e.saisir('achat-quantite', q);
      await e.entree(); // Entrée = Confirmer
      expect((await e.piece(n)).etapeActuelle, 'fabrication', reason: n);
    }
    final bride = (await e.piece('Bride zinguée')).id;
    await e.bouton('menu-achat-$bride');
    await e.bouton('commander-$bride');
    await e.saisir('commande-quantite', '12,5');
    await e.saisir('commande-fournisseur', 'Métal Blida');
    await e.bouton('commande-valider');
    await e.toucher(e.kd('recevoir-achat-'));
    await e.saisir('recu-coulee', 'C-4471');
    await e.bouton('recu-valider');
    expect((await e.piece('Bride zinguée')).etapeActuelle, 'fabrication');

    // ------------------------------------------------------------------ 5. Fabrication
    await e.pc('adel');
    await e.affecter('Axe cannelé', 'Tour CN 1', ouvrier: 'Karim');
    await e.affecter('Vis M12', 'Tour CN 1', ouvrier: 'Omar');
    await e.affecter('Moyeu', 'Tour CN 1', ouvrier: 'Karim');
    await e.affecter('Bride zinguée', 'Fraiseuse 1');
    await e.affecter('مسنن Z24', 'Fraiseuse 1');

    await e.travailler('Karim', 'Axe cannelé', bonnes: 9, rebut: 1, minutes: 62);
    await e.travailler('Yacine', 'Bride zinguée', bonnes: 4, minutes: 50);

    // Première pièce à valider : Yacine attend, Samira valide, Yacine finit.
    await e.bouton('bouton-debut');
    await e.bouton('bouton-premiere');
    await e.pc('samira');
    e.menu('Samira');
    await e.aller('controle');
    await e.toucher(e.kd('premiere-valider-'));
    await e.tel('Yacine');
    await e.toucher(e.kd('jai-vu-'));
    await e.bouton('bouton-reprise');
    e.horloge.avancer(const Duration(minutes: 90));
    await e.bouton('bouton-fin');
    await e.saisir('fin-quantite', '6');
    await e.bouton('fin-valider');
    expect((await e.piece('مسنن Z24')).etapeActuelle, 'controle');

    // Omar n'a pas son téléphone : le bureau saisit début et fin.
    await e.pc('adel');
    await e.aller('affectation');
    // 1 pièce ratée à refaire au tour : les 9 bonnes passent quand même au fraisage.
    await e.affecter('Axe cannelé', 'Fraiseuse 1', suite: true);
    await e.travailler('Karim', 'Moyeu', bonnes: 3, minutes: 65);
    await e.travailler('Yacine', 'Axe cannelé', bonnes: 9, minutes: 80);

    await e.pc('adel');
    await e.aller('sous-traitance');
    await e.toucher(e.kd('envoyer-'));
    await e.bouton('envoi-valider');
    e.horloge.avancer(const Duration(days: 2));
    await e.toucher(e.kd('recevoir-'));
    await e.saisir('reception-cout', '3200');
    await e.bouton('reception-valider');
    expect((await e.piece('Bride zinguée')).etapeActuelle, 'controle');

    // ------------------------------------------------------------------ 6. Contrôle : rejet, rebut, retouche
    await e.pc('samira');
    await e.controler('Bride zinguée');
    await e.controler('مسنن Z24', rejet: 1, decision: 'rebut');
    await e.controler('Moyeu', rejet: 1);
    await e.etat();

    // ------------------------------------------------------------------ 7. Le reste de la fabrication
    await e.pc('adel');
    await e.affecter('Axe cannelé', 'Tour CN 1', ouvrier: 'Karim');
    await e.affecter('Moyeu', 'Tour CN 1', ouvrier: 'Karim');
    await e.travailPc('Vis M12', bonnes: 50, minutes: 75);
    await e.travailPc('Axe cannelé', bonnes: 1, minutes: 7);
    await e.affecter('Axe cannelé', 'Fraiseuse 1');
    await e.travailler('Yacine', 'Axe cannelé', bonnes: 1, minutes: 9);
    await e.travailler('Karim', 'Moyeu', bonnes: 1, minutes: 15);
    await e.pc('omar');
    e.menu('Omar');
    await e.controler('Vis M12');
    await e.controler('Axe cannelé');
    await e.controler('Moyeu');

    // ------------------------------------------------------------------ 8. Prix, livraison, argent
    await e.pc('farid');
    e.menu('Farid');
    await e.prix('Axe cannelé', '2500');
    await e.prix('Bride zinguée', '12000', total: true);
    await e.prix('مسنن Z24', '4000');
    await e.prix('Vis M12', '100');
    await e.prix('Moyeu', '5000');
    await e.etat();
    await e.pc('leila');
    e.menu('Leila');
    final bl1 = await e.livrer('SARL Atlas', {'Axe cannelé': 6, 'Bride zinguée': 4});
    final bl2 = await e.livrer('شركة النور', {'مسنن Z24': 5});
    final bl3 = await e.livrer('EURL Sud Meca', {'Vis M12': 50, 'Moyeu': 3});
    final bl4 = await e.livrer('SARL Atlas', {'Axe cannelé': 4});
    await e.pc('farid');
    await e.encaisser(bl1, montant: '10000');
    await e.encaisser(bl2, mode: 'cheque');
    await e.encaisser(bl3);
    await e.encaisser(bl1);
    await e.etat();

    // ------------------------------------------------------------------ 9. Ce qui tourne mal avec l'argent
    Future<String> champ(String sql) => e.lire(() async => '${(await db.customSelect(sql).getSingle()).data.values.first}');
    // Le chèque de شركة النور revient impayé : le BL redevient à payer.
    await e.toucher(e.kd('cheque-rejete-'));
    await e.saisir('texte-saisie', 'sans provision');
    await e.bouton('texte-valider');
    expect(e.k('encaisser-$bl2'), findsOneWidget, reason: 'chèque rejeté : à encaisser de nouveau');
    expect((await e.piece('مسنن Z24')).etapeActuelle, 'paiement', reason: 'chèque rejeté : la pièce sort de l’archive');
    await e.encaisser(bl2, mode: 'virement');
    expect((await e.piece('مسنن Z24')).etapeActuelle, 'archive');
    // Acompte d'Atlas, puis utilisé sur le dernier BL.
    await e.bouton('acompte');
    await e.choisir('versement-client', 'SARL Atlas');
    await e.saisir('encaisser-montant', '3000');
    await e.bouton('versement-valider');
    // L'acompte part tout seul sur le BL qui attend.
    expect(await champ("SELECT SUM(montant) FROM paiement WHERE mode = 'credit' AND livraison_id = '$bl4'"), '3000.0');

    await e.pc('adel');
    Future<void> menuBl(String bl, String action) async {
      await e.aller('livraison');
      await e.texte('Bons de livraison');
      await e.bouton('menu-bl-$bl');
      await e.bouton('bl-$action');
    }

    await menuBl(bl4, 'remise');
    await e.saisir('remise-valeur', '500');
    await e.saisir('remise-motif', 'fidélité');
    await e.bouton('remise-valider');
    // 1 vis revient : à refaire ; puis 1 moyeu : avoir.
    await menuBl(bl3, 'retour');
    await e.choisir('retour-piece', 'Moyeu');
    await e.saisir('retour-qte', '1');
    await e.saisir('retour-motif', 'alésage trop grand');
    await e.bouton('retour-refabrication');
    await e.bouton('retour-valider');
    expect(e.k('retour-valider'), findsNothing);
    print('@@ avoir : ${await champ("SELECT COUNT(*) FROM retour_client")}');
    await e.etat();

    // ------------------------------------------------------------------ 10. Devis → commande
    await e.aller('devis');
    await e.bouton('nouveau-devis');
    await e.t.tap(e.k('devis-client'));
    await stabiliser(t);
    await e.toucher(find.widgetWithText(MenuItemButton, 'EURL Sud Meca').last);
    await e.saisir('devis-designation-0', 'Poulie V');
    await e.saisir('devis-quantite-0', '8');
    await e.saisir('devis-prix-0', '1800');
    await e.bouton('devis-ajouter-ligne');
    await e.saisir('devis-designation-1', 'Axe lisse');
    await e.saisir('devis-quantite-1', '8');
    await e.saisir('devis-prix-1', '900,50');
    await e.bouton('devis-enregistrer');
    expect(e.k('devis-enregistrer'), findsNothing);
    final devis = await champ('SELECT id FROM devis');
    for (final x in ['Marquer envoyé', 'Marquer accepté']) {
      await e.bouton('devis-menu-$devis');
      await e.texte(x);
    }
    await e.bouton('devis-menu-$devis');
    await e.texte('Créer la commande');
    await e.bouton('conv-delai');
    await e.toucher(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
    await e.bouton('conv-valider');
    expect(e.k('conv-valider'), findsNothing);
    expect((await e.piece('Poulie V')).prixConvenu, 1800);
    await e.etat();

    // ------------------------------------------------------------------ 11. Le client change d'avis
    await e.aller('commandes');
    final cmdDevis = (await e.piece('Poulie V')).commandeId;
    if (e.k('valider-commande-$cmdDevis').evaluate().isNotEmpty) await e.bouton('valider-commande-$cmdDevis');
    await e.bouton('menu-commande-$cmdDevis');
    await e.texte('Modifier quantité / délai / prix');
    await e.saisir('modif-quantite-${(await e.piece('Poulie V')).id}', '12');
    await e.saisir('modif-motif', 'le client en veut 12');
    await e.bouton('modif-valider');
    expect((await e.piece('Poulie V')).quantite, 12);
    await e.commande('SARL Atlas', [('Plaque test', 2, '')]);
    final cmdPlaque = (await e.piece('Plaque test')).commandeId;
    await e.bouton('menu-commande-$cmdPlaque');
    await e.bouton('annuler-commande-$cmdPlaque');
    await e.saisir('annulation-motif', 'client a renoncé');
    await e.bouton('annulation-valider');

    // ------------------------------------------------------------------ 12. Le moyeu rendu est refait et relivré sans nouvelle facture
    await e.affecter('Moyeu', 'Tour CN 1', ouvrier: 'Karim');
    await e.tel('Karim');
    await e.bouton('bouton-debut');
    await e.bouton('bouton-pause');
    await e.toucher(e.kd('pause-'));
    e.horloge.avancer(const Duration(minutes: 20));
    await e.bouton('signaler-probleme');
    await e.saisir('texte-saisie', 'alésage Ø30 ou Ø32 ?');
    await e.bouton('texte-valider');
    await e.pc('adel');
    await e.aller('a-faire');
    await e.texte('Messages de l’atelier');
    await e.toucher(e.kd('repondre-'));
    await e.saisir('texte-saisie', 'Ø32 H7');
    await e.bouton('texte-valider');
    await e.tel('Karim');
    expect(find.textContaining('Ø32 H7'), findsWidgets, reason: 'la réponse arrive chez Karim');
    await e.toucher(e.kd('jai-vu-'));
    await e.bouton('bouton-reprise');
    e.horloge.avancer(const Duration(minutes: 21));
    await e.bouton('bouton-fin');
    await e.saisir('fin-quantite', '1');
    await e.bouton('fin-valider');
    await e.pc('samira');
    await e.controler('Moyeu');
    await e.etat();

    // ------------------------------------------------------------------ 13. Toute une pièce, seulement par téléphone
    await e.pc('adel');
    await e.aller('parametres');
    await e.onglet('Utilisateurs');
    await e.bouton('acces-${await e.id('utilisateur', 'nom', 'Farid')}');
    for (final x in ['tarification', 'paiement']) {
      await e.toucher(find.descendant(of: e.k('acces-tel-$x'), matching: find.text('Modifier')));
    }
    await e.bouton('acces-enregistrer');

    await e.tel('Adel M.');
    print('@@ tel Adel ${e.cles()}');
    await e.ecran('commandes');
    await e.attendre(e.k('tel-nouvelle-commande'));
    await e.bouton('tel-nouvelle-commande');
    await e.bouton('tel-choisir-client');
    await e.toucher(find.text('شركة النور').last);
    await e.bouton('tel-cmd-delai');
    await e.toucher(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
    await e.saisir('tel-ligne-0', 'Bague bronze');
    await e.validerTel();
    await e.etat();
    await e.tel('Nadia');
    print('@@ tel Nadia ${e.cles()}');
    await e.actionTel('preparation', 'preparer', 'Bague bronze');
    await e.saisir('tel-brut', 'Ø50 × 30');
    await e.saisir('tel-op-0', 'Tournage');
    await e.saisir('tel-op-min-0', '10');
    await e.validerTel();
    await e.actionTel('preparation', 'avancer', 'Bague bronze');
    await e.validerTel();
    await e.etape('Bague bronze', 'achats');
    await e.tel('Amine');
    print('@@ tel Amine ${e.cles()}');
    await e.actionTel('achats', 'acheter', 'Bague bronze');
    await e.saisir('tel-quantite-achat', '3');
    await e.validerTel();
    await e.tel('Adel M.');
    await e.actionTel('affectation', 'affecter', 'Bague bronze');
    await e.choisir('tel-machine', 'Tour CN 1');
    await e.bouton('tel-ouvrier-${await e.id('utilisateur', 'nom', 'Karim')}');
    await e.validerTel();
    await e.travailler('Karim', 'Bague bronze', bonnes: 1, minutes: 11);
    await e.tel('Samira');
    print('@@ tel Samira ${e.cles()}');
    await e.actionTel('controle', 'controler', 'Bague bronze');
    await e.validerTel();
    await e.tel('Farid');
    print('@@ tel Farid ${e.cles()}');
    await e.actionTel('tarification', 'prix', 'Bague bronze');
    await e.saisir('tel-prix', '3500');
    await e.validerTel();
    await e.tel('Leila');
    print('@@ tel Leila ${e.cles()}');
    await e.ecran('livraison');
    await e.attendre(e.kd('livrer-'));
    await e.toucher(e.kd('livrer-'));
    await e.validerTel();
    await e.etat();
    await fermer(t, db);
  });

  // Très grand : GRAND_TOURS=40 GRAND_GRAINE=7 flutter test test/widget/grand_essai_test.dart --name « grandes séries »
  final tours = int.parse(Platform.environment['GRAND_TOURS'] ?? '1');
  final parTour = int.parse(Platform.environment['GRAND_COMMANDES'] ?? '3');
  final graine = int.parse(Platform.environment['GRAND_GRAINE'] ?? '1');
  testWidgets('grandes séries : $tours × $parTour commandes, tous les comptes, rien ne se perd', (t) async {
    final db = (await t.runAsync(() => baseDeTest(serveur: false)))!;
    final e = Essai(t, db);
    final hasard = Random(graine);
    await monter(e);
    await e.aller('parametres');
    await e.onglet('Machines');
    await e.machine('Tour CN 2', 'Tour CN');
    await e.machine('Fraiseuse 2', 'Fraiseuse CN');
    await e.onglet('Utilisateurs');
    await e.utilisateur('Salim', 'ouvrier', machines: ['Tour CN 2', 'Fraiseuse 2', 'Rectifieuse']);
    const clients = ['SARL Atlas', 'شركة النور', 'EURL Sud Meca'];
    const noms = ['Axe', 'Bride', 'مسنن', 'Flasque', 'Douille', 'Vis', 'Moyeu', 'Poulie', 'Chape', 'Entretoise'];
    var n = 0;
    final debut = DateTime.now();

    /// Tant qu'il reste une ligne avec ce bouton, traite la première.
    Future<void> tous(String cle, Future<void> Function(String id) f, {bool Function(String id)? si}) async {
      for (var garde = 0; garde < 400; garde++) {
        await stabiliser(t);
        final ids = [
          for (final w in e.kd(cle).evaluate()) (w.widget.key! as ValueKey<String>).value.substring(cle.length),
        ].where((x) => x.length == 36 && (si?.call(x) ?? true)).toList();
        if (ids.isEmpty) return;
        await f(ids.first);
      }
      fail('$cle : la liste ne se vide jamais');
    }

    Future<int> reste(String etape) => e.nb("piece WHERE statut = 'active' AND supprime = 0 AND etape_actuelle = '$etape'");

    Future<void> atelier() async {
      // Affecter, travailler, contrôler, jusqu'à ce que plus rien n'attende dans l'atelier.
      for (var passe = 0; passe < 25 && await reste('fabrication') + await reste('controle') > 0; passe++) {
        await e.pc('adel');
        await e.aller('affectation');
        await tous('affecter-', (id) async {
          await e.bouton('affecter-$id');
          final machines = e.kd('choix-machine-');
          await e.toucher(machines.at(hasard.nextInt(machines.evaluate().length)));
          final ouvriers = e.kd('choix-ouvrier-');
          await e.toucher(ouvriers.at(hasard.nextInt(ouvriers.evaluate().length)));
          await e.bouton('affecter-valider');
          expect(e.k('affecter-valider'), findsNothing, reason: e.erreurTel());
        });
        for (final o in ['Karim', 'Yacine', 'Omar', 'Salim']) {
          final ouvrier = await e.id('utilisateur', 'nom', o);
          if (await e.nb("affectation WHERE supprime = 0 AND statut IN ('en_file','en_cours') AND ouvrier_id = '$ouvrier'") == 0) continue;
          await e.tel(o);
          await e.ouvrirTravail();
          for (var i = 0; i < 200 && e.k('bouton-debut').evaluate().isNotEmpty; i++) {
            await e.bouton('bouton-debut');
            final q = await e.lire(
              () async => (await db
                      .customSelect("SELECT quantite AS q FROM affectation WHERE ouvrier_id = '$ouvrier' AND statut = 'en_cours' AND supprime = 0")
                      .getSingle())
                  .read<int>('q'),
            );
            e.horloge.avancer(Duration(minutes: 3 + hasard.nextInt(40)));
            final rebut = q > 3 && hasard.nextInt(5) == 0 ? 1 + hasard.nextInt(2) : 0;
            await e.bouton('bouton-fin');
            await e.saisir('fin-quantite', '${q - rebut}');
            if (rebut > 0) {
              await e.saisir('fin-rebut', '$rebut');
              await e.saisir('fin-motif-rebut', 'outil cassé');
            }
            await e.bouton('fin-valider');
            expect(e.k('fin-valider'), findsNothing, reason: e.erreurTel());
          }
        }
        if (await reste('controle') == 0) continue;
        await e.pc('samira');
        await e.aller('controle');
        await tous('controler-', (id) async {
          await e.bouton('controler-$id');
          final p = await e.lire(() => (db.select(db.pieces)..where((x) => x.id.equals(id))).getSingle());
          final aVoir = p.quantite - p.quantiteAcceptee;
          if (aVoir > 2 && hasard.nextInt(6) == 0) {
            await e.saisir('controle-rejet', '1');
            await stabiliser(t);
            await e.toucher(e.kd('rejet-'));
            if (hasard.nextBool()) await e.bouton('decision-rebut');
          }
          await e.bouton('controle-valider');
          expect(e.k('controle-valider'), findsNothing, reason: e.erreurTel());
        });
      }
      expect(await reste('fabrication') + await reste('controle'), 0, reason: 'l’atelier se vide');
    }

    Future<void> argent({required bool tout}) async {
      await e.pc('farid');
      await e.aller('tarification');
      await tous('prix-', (id) async {
        await e.bouton('prix-$id');
        await e.saisir('prix-saisie', '${100 + hasard.nextInt(9000)},5');
        await e.bouton('prix-valider');
      });
      await e.pc('leila');
      await e.aller('livraison');
      for (final c in clients) {
        final idClient = await e.id('client', 'societe', c);
        if (e.k('creer-bl-$idClient').evaluate().isEmpty) continue;
        if (!tout) {
          // Livraison partielle : chaque quantité proposée peut être réduite.
          for (final cle in [for (final w in e.kd('bl-qte-').evaluate()) (w.widget.key! as ValueKey<String>).value]) {
            // Une ligne sortie de l'écran par le défilement : elle garde sa quantité proposée.
            if (e.k(cle).evaluate().isEmpty) continue;
            final q = int.tryParse(t.widget<TextField>(e.k(cle)).controller!.text) ?? 0;
            if (q > 1 && hasard.nextBool()) await e.saisir(cle, '${1 + hasard.nextInt(q - 1)}');
          }
        }
        await e.bouton('creer-bl-$idClient');
      }
      await e.pc('farid');
      await e.aller('livraison');
      await e.texte('À encaisser');
      final vus = <String>{};
      await tous('encaisser-', si: (id) => !vus.contains(id), (id) async {
        vus.add(id);
        await e.bouton('encaisser-$id');
        if (!tout && hasard.nextInt(3) == 0) await e.saisir('encaisser-montant', '${50 + hasard.nextInt(50)}');
        await e.bouton('mode-${['especes', 'virement'][hasard.nextInt(2)]}');
        await e.bouton('encaisser-valider');
        expect(e.k('encaisser-valider'), findsNothing, reason: e.erreurTel());
      });
    }

    Future<void> verifier({required bool fin}) async {
      Future<List<Map<String, Object?>>> q(String sql) => e.lire(() async => [for (final r in await db.customSelect(sql).get()) r.data]);
      expect(
        await q('SELECT numero, designation, quantite, quantite_acceptee, quantite_livree FROM piece '
            'WHERE supprime = 0 AND (quantite_livree > quantite_acceptee OR quantite_acceptee > quantite OR quantite_livree < 0)'),
        isEmpty,
        reason: 'jamais plus livré qu’accepté, ni plus accepté que commandé',
      );
      expect(
        await q('SELECT p.numero, p.quantite_livree AS l, SUM(x.quantite) AS s FROM piece p JOIN livraison_ligne x ON x.piece_id = p.id AND x.supprime = 0 '
            'GROUP BY p.id HAVING l <> s'),
        isEmpty,
        reason: 'les BL et les pièces disent la même quantité',
      );
      for (final (table, col) in [('commande', 'numero'), ('livraison', 'numero_bl'), ('piece', 'numero')]) {
        expect(await q('SELECT $col, COUNT(*) AS n FROM $table WHERE $col IS NOT NULL GROUP BY $col HAVING n > 1'), isEmpty, reason: 'numéros $table');
      }
      final bl = [for (final r in await q('SELECT numero_bl AS b FROM livraison ORDER BY numero_bl')) int.parse('${r['b']}'.split('-').last)];
      expect(bl, [for (var i = 1; i <= bl.length; i++) i], reason: 'numéros de BL sans trou');
      if (!fin) return;
      expect(await q("SELECT numero, etape_actuelle, quantite_acceptee, quantite_livree FROM piece WHERE supprime = 0 AND etape_actuelle <> 'archive'"), isEmpty,
          reason: 'tout est payé et archivé');
      expect(e.kd('encaisser-'), findsNothing, reason: 'plus rien à encaisser');
    }

    for (var tour = 1; tour <= tours; tour++) {
      await e.pc('adel');
      for (var c = 0; c < parTour; c++) {
        await e.commande(clients[hasard.nextInt(3)], [
          for (var i = 0; i < 1 + hasard.nextInt(3); i++) ('${noms[hasard.nextInt(noms.length)]} ${++n}', 1 + hasard.nextInt(300), ''),
        ]);
        await e.toucher(e.kd('valider-commande-'));
      }
      await e.pc('nadia');
      await e.aller('preparation');
      await tous('preparer-', (id) async {
        final p = await e.lire(() => (db.select(db.pieces)..where((x) => x.id.equals(id))).getSingle());
        await e.preparer(p.designation, 'Ø${20 + hasard.nextInt(100)} × ${10 + hasard.nextInt(300)}', [
          ('Tournage', 'Tour CN', '${1 + hasard.nextInt(20)}'),
          if (hasard.nextBool()) ('Fraisage', 'Fraiseuse CN', '${1 + hasard.nextInt(20)}'),
          if (hasard.nextInt(4) == 0) ('Rectification', 'Rectifieuse', '5'),
        ]);
      });
      await e.pc('amine');
      await e.aller('achats');
      await tous('acheter-', (id) async {
        await e.bouton('acheter-$id');
        await e.saisir('achat-quantite', '${1 + hasard.nextInt(60)},5');
        await e.entree();
      });
      await atelier();
      await argent(tout: false);
      await verifier(fin: false);
      print('@@ tour $tour/$tours : $n pièces, ${await e.nb('livraison')} BL, ${await e.nb('paiement')} paiements, ${DateTime.now().difference(debut).inSeconds} s');
    }
    for (var i = 0; i < 2; i++) {
      await argent(tout: true);
    }
    await verifier(fin: true);
    await fermer(t, db);
  }, timeout: const Timeout(Duration(hours: 2)));
}
