import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/devis_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/data/repositories/stock_repository.dart';
import 'package:usiflow/data/repositories/utilisateurs_repository.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/domain/acces.dart';
import 'package:usiflow/domain/etapes.dart';
import 'package:usiflow/domain/permissions.dart';
import 'package:usiflow/domain/services/auth_service.dart' show Session;
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/serveur_local.dart';
import 'package:usiflow/network/synchronisation.dart';
import 'package:usiflow/providers.dart';

import '../helpers.dart';

/// Remarque 13 : le bureau sur téléphone, avec les droits de chaque PERSONNE.
void main() {
  group('Accès d’une personne', () {
    const ing = Permissions(
      etapesVisibles: {EtapeCode.commande, EtapeCode.ingenieur, EtapeCode.achats},
      etapesConfirmables: {EtapeCode.ingenieur, EtapeCode.achats},
      droits: {Droit.retourArriere, Droit.voirClients},
    );

    test('réduit ou ajoute par rapport au rôle, écran par écran', () {
      const a = AccesPersonne(
        pc: {EtapeCode.commande: Niveau.cache, EtapeCode.achats: Niveau.voir, EtapeCode.controle: Niveau.modifier},
        droits: {Droit.voirClients: false, Droit.voirPrix: true, Droit.admin: true},
      );
      final p = a.appliquer(ing);
      expect(p.voit(EtapeCode.commande), isFalse);
      expect(p.voit(EtapeCode.achats), isTrue);
      expect(p.confirme(EtapeCode.achats), isFalse);
      expect(p.confirme(EtapeCode.controle), isTrue);
      expect(p.confirme(EtapeCode.ingenieur), isTrue, reason: 'pas réglé : comme le rôle');
      expect(p.a(Droit.voirClients), isFalse);
      expect(p.a(Droit.voirPrix), isTrue);
      expect(p.estAdmin, isFalse, reason: 'le droit Responsable vient du rôle seulement');
    });

    test('le responsable n’est jamais réduit sur PC', () {
      const a = AccesPersonne(pc: {EtapeCode.commande: Niveau.cache}, droits: {Droit.voirPrix: false});
      expect(a.appliquer(Permissions.tout).voit(EtapeCode.commande), isTrue);
      expect(a.appliquer(Permissions.tout).a(Droit.voirPrix), isTrue);
    });

    test('téléphone : tout son travail, jamais les prix d’office', () {
      expect(AccesPersonne.vide.ecransTelephone(ing), {
        EcranTelephone.preparation: Niveau.modifier,
        EcranTelephone.achats: Niveau.modifier,
        EcranTelephone.stock: Niveau.modifier,
      });
      // Le responsable a tout, sauf les prix : il les ouvre lui-même, à lui ou à un autre.
      expect(AccesPersonne.vide.ecransTelephone(Permissions.tout), {
        for (final e in EcranTelephone.values)
          if (!e.avecPrix) e: e.lectureSeule ? Niveau.voir : Niveau.modifier,
      });
      expect(
        AccesPersonne.vide.ecransTelephone(Permissions.tout.copyWith(droits: {Droit.voirPrix})).keys.where((e) => e.avecPrix),
        isEmpty,
      );
      // Régler les accès ne s'ouvre à personne d'autre, même écrit dans ses réglages.
      const force = AccesPersonne(telephone: {EcranTelephone.utilisateurs: Niveau.modifier, EcranTelephone.devis: Niveau.voir});
      expect(force.ecransTelephone(Permissions.vide), {EcranTelephone.devis: Niveau.voir});
      expect(AccesPersonne.vide.ecransTelephone(Permissions.vide), isEmpty);
    });

    test('enregistré puis relu à l’identique ; code inconnu ignoré', () {
      const a = AccesPersonne(
        pc: {EtapeCode.achats: Niveau.voir},
        droits: {Droit.voirPrix: false},
        telephone: {EcranTelephone.controle: Niveau.modifier},
      );
      final b = AccesPersonne.fromJson(a.toJson());
      expect(b.toJson(), a.toJson());
      expect(AccesPersonne.vide.toJson(), isNull);
      expect(AccesPersonne.fromJson('pas du json').estVide, isTrue);
      expect(AccesPersonne.fromJson('{"telephone":{"futur":"voir","achats":"futur"}}').estVide, isTrue);
    });

    test('retour arrière : ses étapes seulement (remarque 16)', () {
      const p = Permissions(
        etapesVisibles: {EtapeCode.achats, EtapeCode.fabrication},
        etapesConfirmables: {EtapeCode.ingenieur},
        droits: {Droit.retourArriere},
      );
      expect(p.peutReculer(EtapeCode.ingenieur), isTrue);
      expect(p.peutReculer(EtapeCode.achats), isFalse);
      expect(p.peutReculer(EtapeCode.fabrication), isFalse);
      expect(p.copyWith(droits: {Droit.retourArriere, Droit.affecter}).peutReculer(EtapeCode.fabrication), isTrue);
    });
  });

  group('Serveur (HTTP réel)', () {
    late Contexte c;
    late ServeurLocal http;
    late ClientServeur client;
    late GestionAppairage appairage;
    late Directory plans;
    late String jeton, admin, ing, ach, ctl, liv, karim, tour, clientId;
    final piece = <String, String>{};

    Future<String> creer(String nom, String role, {String pin = '2222'}) async => c.utilisateurs.creer(
      SaisieUtilisateur(nom: nom, identifiant: nom.toLowerCase(), motDePasse: 'secret123', pin: pin, roleIds: {await c.roleId(role)}),
      acteur: Acteur.systeme,
    );

    Future<String> appairer(String id, String type) => client.appairer(
      code: appairage.generer().code,
      appareilId: id,
      type: type,
      nom: id,
      versionSchema: c.db.schemaVersion,
      versionApp: '0',
    );

    setUp(() async {
      c = await Contexte.creer();
      c.horloge.valeur = DateTime.now().toUtc();
      plans = await Directory.systemTemp.createTemp('usiflow-bureau');
      admin = await c.creerAdmin();
      karim = await c.creerOuvrier('Karim');
      ing = await creer('Nadia', 'ingenieur');
      ach = await creer('Sofiane', 'achats');
      ctl = await creer('Amel', 'controle');
      liv = await creer('Mourad', 'livraison');
      final resp = Acteur(utilisateurId: admin, appareilId: 'srv');
      final flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
      tour = await MachinesRepository(c.db, c.historique).creer(
        SaisieMachine(nom: 'Tour 1', type: 'Tour CN', tauxHoraire: 2500, ouvrierIds: {karim}),
        acteur: resp,
      );
      clientId = await ClientsRepository(c.db, c.historique).creer(const SaisieClient(societe: 'Sonatrach'), acteur: resp);
      final commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
      for (final n in ['Axe', 'Bride', 'Moyeu', 'Vis']) {
        await commandes.creer(
          SaisieCommande(
            clientId: clientId,
            delai: c.horloge.maintenant().add(const Duration(days: 5)),
            lignes: [SaisieLigne(designation: n, quantite: 10)],
          ),
          acteur: resp,
          surServeur: true,
        );
        piece[n] = (await (c.db.select(c.db.pieces)..where((p) => p.designation.equals(n))).getSingle()).id;
      }
      Future<void> avancerA(String n, EtapeCode e) async {
        for (var i = 0; i < 8; i++) {
          final p = await flux.piece(piece[n]!);
          if (p.etapeActuelle == e.name) return;
          if (p.etapeActuelle == EtapeCode.achats.name) {
            await flux.confirmerAchat(p.id, quantite: 3, acteur: resp);
          }
          if ((await flux.piece(piece[n]!)).etapeActuelle == p.etapeActuelle) await flux.avancer(p.id, acteur: resp);
        }
      }

      await avancerA('Axe', EtapeCode.ingenieur);
      await avancerA('Bride', EtapeCode.achats);
      await avancerA('Moyeu', EtapeCode.fabrication);
      await (c.db.update(
        c.db.pieces,
      )..where((p) => p.id.equals(piece['Vis']!))).write(const PiecesCompanion(etapeActuelle: Value('controle'), quantiteFaite: Value(10)));

      appairage = GestionAppairage();
      http = ServeurLocal(
        db: c.db,
        appareils: AppareilsRepository(c.db, c.historique),
        parametres: ParametresRepository(c.db),
        appairage: appairage,
        appareilServeurId: 'srv',
        dossierPlans: plans,
        versionApp: '0',
        horloge: const HorlogeSysteme(),
      );
      await http.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4);
      client = ClientServeur(hote: '127.0.0.1', port: http.port!);
      jeton = await appairer('tel', 'telephone');
    });

    tearDown(() async {
      await http.arreter();
      await c.db.close();
      await plans.delete(recursive: true);
    });

    Future<AuteurDemande> entrer(String u, {String pin = '2222'}) async {
      final r = await client.bureauOuvrir(appareilId: 'tel', jeton: jeton, utilisateurId: u, pin: pin);
      expect(r['etat'], 'ok', reason: '$r');
      return AuteurDemande(appareilId: 'tel', jeton: jeton, session: r['jeton'] as String);
    }

    Future<void> regler(String u, Map<EcranTelephone, Niveau> t, {Map<Droit, bool> droits = const {}}) => c.utilisateurs.definirAcces(
      u,
      AccesPersonne(telephone: t, droits: droits),
      acteur: Acteur(utilisateurId: admin),
    );

    Matcher refuse(String code) => throwsA(isA<ReseauException>().having((e) => e.detail, 'code', code));
    List<Map<String, dynamic>> pieces(Map<String, dynamic> v) => (v['pieces'] as List).cast<Map<String, dynamic>>();

    test('le PIN du bureau ne va jamais sur le téléphone ; le Serveur le vérifie et verrouille', () async {
      final db = await baseDeTest(serveur: false);
      final sync = ServiceSynchronisation(
        db: db,
        client: ClientServeur(hote: '127.0.0.1', port: http.port!), // fermé avec la synchro
        appareilId: 'tel',
        jeton: jeton,
        versionApp: '0',
      );
      await sync.synchroniser();
      final tel = {for (final u in await db.select(db.utilisateurs).get()) u.id: u};
      expect(tel[ing]!.pinHash, isNull);
      expect(tel[admin]!.pinHash, isNull);
      expect(tel[karim]!.pinHash, isNotNull);
      final repo = Contexte(db).utilisateurs;
      expect((await repo.bureauSansPinLocal()).map((u) => u.nom), containsAll(['Nadia', 'Sofiane', 'Amel', 'Mourad', 'Adel Responsable']));
      await sync.arreter();
      await db.close();

      Future<Object?> essai(String pin) async =>
          (await client.bureauOuvrir(appareilId: 'tel', jeton: jeton, utilisateurId: ing, pin: pin))['etat'];
      for (var i = 0; i < 4; i++) {
        expect(await essai('0000'), 'refuse');
      }
      expect(await essai('0000'), 'verrouille');
      expect(await essai('2222'), 'verrouille', reason: 'même le bon PIN attend');
    });

    test('sans session, session inventée, PIN changé ou compte désactivé : refusé', () async {
      await expectLater(
        client.bureauVue(EcranTelephone.preparation, AuteurDemande(appareilId: 'tel', jeton: jeton, session: ing)),
        refuse('session_expiree'),
      );
      final a = await entrer(ing);
      await client.bureauVue(EcranTelephone.preparation, a);
      final u = (await c.utilisateurs.detail(ing))!;
      await c.utilisateurs.modifier(
        ing,
        SaisieUtilisateur(
          nom: u.utilisateur.nom,
          identifiant: u.utilisateur.identifiant,
          pin: '9999',
          roleIds: {for (final r in u.roles) r.id},
        ),
        acteur: Acteur(utilisateurId: admin),
      );
      await expectLater(client.bureauVue(EcranTelephone.preparation, a), refuse('session_expiree'));
    });

    test('un poste PC ne peut pas ouvrir de session de téléphone', () async {
      final j = await appairer('pc2', 'poste_client');
      await expectLater(client.bureauOuvrir(appareilId: 'pc2', jeton: j, utilisateurId: ing, pin: '2222'), refuse('droits_refuses'));
    });

    test('chacun ne voit que ses écrans ; aucun prix hors des écrans avec prix', () async {
      final a = await entrer(ing);
      final v = await client.bureauVue(EcranTelephone.preparation, a);
      expect(pieces(v).map((p) => p['designation']), ['Axe']);
      expect(v['niveau'], 'modifier');
      await expectLater(client.bureauVue(EcranTelephone.controle, a), refuse('droits_refuses'));
      await expectLater(client.bureauVue(EcranTelephone.suivi, a), refuse('droits_refuses'));

      await regler(admin, {for (final e in EcranTelephone.values) e: Niveau.voir});
      final r = await entrer(admin, pin: '1234');
      for (final e in EcranTelephone.values.where((e) => !e.avecPrix)) {
        // Le nom du DROIT « voirPrix » n'est pas un prix (écran Personnes).
        final texte = jsonEncode(await client.bureauVue(e, r)).toLowerCase().replaceAll('voirprix', '').replaceAll('livrersansprix', '');
        expect(texte, isNot(contains('prix')));
        expect(texte, isNot(contains('taux')));
        expect(texte, isNot(contains('2500')));
      }
    });

    test('nom du client : absent de la réponse sans le droit, et la recherche ne le révèle pas', () async {
      final a = await entrer(ach); // le rôle Achats n'a pas « Voir le nom des clients »
      final v = await client.bureauVue(EcranTelephone.achats, a);
      expect(pieces(v), hasLength(1));
      expect(jsonEncode(v), isNot(contains('Sonatrach')));
      expect(pieces(await client.bureauVue(EcranTelephone.achats, a, recherche: 'sonatrach')), isEmpty);
      await regler(ach, {}, droits: {Droit.voirClients: true});
      expect(pieces(await client.bureauVue(EcranTelephone.achats, a, recherche: 'sonatrach')).single['client'], 'Sonatrach');
    });

    test('« Voir » ne permet aucune action ; « Modifier » retiré : effet immédiat', () async {
      await regler(ing, {EcranTelephone.preparation: Niveau.voir});
      final a = await entrer(ing);
      final d = {'piece': piece['Axe'], 'texte': 'Chanfrein 1×45'};
      await expectLater(client.bureauAction('commenter', d, a), refuse('droits_refuses'));
      await expectLater(client.bureauPhoto(EcranTelephone.preparation, piece['Axe']!, 'x.jpg', [1, 2, 3], a), refuse('droits_refuses'));
      await regler(ing, {EcranTelephone.preparation: Niveau.modifier});
      await client.bureauAction('commenter', d, a);
      await regler(ing, {EcranTelephone.preparation: Niveau.voir});
      await expectLater(client.bureauAction('commenter', d, a), refuse('droits_refuses'));
      expect(await c.db.select(c.db.commentaires).get(), hasLength(1));
      // Tout changement d'accès est dans l'historique.
      final h = await (c.db.select(c.db.historiques)..where((h) => h.action.equals('acces'))).get();
      expect(h, hasLength(3));
      expect(h.every((x) => x.utilisateurId == admin), isTrue);
    });

    test('Préparation : commentaire et photo, visibles dans l’historique de la pièce', () async {
      await regler(ing, {EcranTelephone.preparation: Niveau.modifier});
      final a = await entrer(ing);
      await client.bureauAction('commenter', {'piece': piece['Axe'], 'texte': 'Chanfrein 1×45'}, a);
      final id = await client.bureauPhoto(EcranTelephone.preparation, piece['Axe']!, 'photo été.jpg', [1, 2, 3], a);
      final v = pieces(await client.bureauVue(EcranTelephone.preparation, a)).single;
      expect((v['commentaires'] as List).single, containsPair('auteur', 'Nadia'));
      final plan = await (c.db.select(c.db.plans)..where((p) => p.id.equals(id))).getSingle();
      expect(plan.pieceId, piece['Axe']);
      expect((await FluxRepository(c.db, c.historique).piece(piece['Axe']!)).planId, isNull, reason: 'une photo ne remplace pas le plan');
      await expectLater(
        client.bureauPhoto(EcranTelephone.preparation, piece['Axe']!, 'virus.exe', [1, 2, 3], a),
        refuse('requete_invalide'),
      );
      final actions = [
        for (final h in await (c.db.select(c.db.historiques)..where((h) => h.pieceId.equals(piece['Axe']!))).get()) h.action,
      ];
      expect(actions, containsAll(['commentaire', 'photo_ajoutee']));
    });

    test('Préparation complète depuis le téléphone, sans aucun réglage : gamme, besoin, plan, envoi, retour', () async {
      final a = await entrer(ing);
      final flux = FluxRepository(c.db, c.historique);
      var v = await client.bureauVue(EcranTelephone.preparation, a);
      expect(v['niveau'], 'modifier', reason: 'son propre travail : ouvert d’office');
      expect(v['types'], isNotEmpty);
      expect((v['natures'] as List).length, greaterThan(5));
      Map<String, Object?> op(String d, {String? type, double? minutes, bool externe = false}) => {
        'description': d,
        'type': type,
        'minutes': minutes,
        'premiere': !externe,
        'controleApres': false,
        'nature': externe ? 'traitement_thermique' : 'usinage',
        'externe': externe,
        'fournisseur': externe ? 'Trempe Blida' : '',
      };
      final gamme = {
        'piece': piece['Axe'],
        'brut': 'Ø45 × 120',
        'matiere': null,
        'operations': [op('Tournage', type: 'Tour', minutes: 7.5), op('Trempe', externe: true)],
        'lu': v['lu'],
        'quandMeme': false,
      };
      await client.bureauAction('preparer', gamme, a);
      final ops = await flux.operations(piece['Axe']!);
      expect(ops.map((o) => (o.description, o.typeMachine, o.minutesEstimees, o.controlePremiere, o.externe, o.fournisseur)), [
        ('Tournage', 'Tour', 7.5, true, false, null),
        ('Trempe', null, null, false, true, 'Trempe Blida'),
      ]);
      v = await client.bureauVue(EcranTelephone.preparation, a);
      final p = pieces(v).singleWhere((p) => p['designation'] == 'Axe');
      expect((p['gamme'] as List).length, 2);
      expect(p['brut'], 'Ø45 × 120');

      // Modifiée au PC pendant la saisie : refusée, puis acceptée si la personne confirme.
      await flux.definirPreparation(
        piece['Axe']!,
        operations: const [(description: 'Au PC', typeMachine: null)],
        acteur: Acteur(utilisateurId: admin, appareilId: 'pc'),
      );
      await expectLater(client.bureauAction('preparer', {...gamme, 'lu': '2020-01-01T00:00:00Z'}, a), refuse('modifiee'));
      expect((await flux.operations(piece['Axe']!)).single.description, 'Au PC');
      await client.bureauAction('preparer', {...gamme, 'lu': '2020-01-01T00:00:00Z', 'quandMeme': true}, a);
      expect(await flux.operations(piece['Axe']!), hasLength(2));
      await expectLater(client.bureauAction('preparer', {...gamme, 'operations': 'x'}, a), refuse('requete_invalide'));

      await client.bureauAction('besoin', {
        'piece': piece['Axe'],
        'matiere': false,
        'designation': 'Plaquette CNMG',
        'quantite': 2,
        'unite': 'piece',
      }, a);
      expect((await (c.db.select(c.db.achats)..where((x) => x.nature.equals('outillage'))).getSingle()).designation, 'Plaquette CNMG');
      final plan = await client.bureauPhoto(EcranTelephone.preparation, piece['Axe']!, 'dessin.jpg', [1, 2, 3], a, plan: true);
      expect((await flux.piece(piece['Axe']!)).planId, plan);

      await client.bureauAction('avancer', {'piece': piece['Axe']}, a);
      expect((await flux.piece(piece['Axe']!)).etapeActuelle, EtapeCode.achats.name);
      await expectLater(client.bureauAction('avancer', {'piece': piece['Axe']}, a), refuse('deja_fait'));
      await expectLater(client.bureauAction('preparer', {...gamme, 'quandMeme': true}, a), refuse('deja_fait'));

      // Achats la renvoie : motif obligatoire, seulement depuis son propre écran.
      final b = await entrer(ach);
      Map<String, Object?> retour(String ecran, {String? texte}) => {
        'piece': piece['Axe'],
        'ecran': ecran,
        'motif': null,
        'texte': texte,
        'forcer': false,
        'matiereRendue': true,
      };
      expect((await client.bureauVue(EcranTelephone.achats, b))['motifsRetour'], isNotEmpty);
      await expectLater(client.bureauAction('reculer', retour('achats'), b), throwsA(isA<FluxException>()));
      await expectLater(client.bureauAction('reculer', retour('preparation', texte: 'x'), b), refuse('droits_refuses'));
      await client.bureauAction('reculer', retour('achats', texte: 'Brut introuvable'), b);
      expect((await flux.piece(piece['Axe']!)).etapeActuelle, EtapeCode.ingenieur.name);
    });

    test('sans le droit « Retour arrière » : ni bouton, ni action', () async {
      await regler(ach, {}, droits: {Droit.retourArriere: false});
      final b = await entrer(ach);
      expect((await client.bureauVue(EcranTelephone.achats, b)).containsKey('motifsRetour'), isFalse);
      await expectLater(
        client.bureauAction('reculer', {
          'piece': piece['Bride'],
          'ecran': 'achats',
          'motif': null,
          'texte': 'x',
          'forcer': false,
          'matiereRendue': true,
        }, b),
        refuse('droits_refuses'),
      );
    });

    test('Achats : matière prise du stock, jamais plus que le disponible, aucun prix envoyé', () async {
      final a = await entrer(ach);
      final flux = FluxRepository(c.db, c.historique);
      final article = await flux.stock.enregistrer(
        dimension: 'Ø50',
        unite: 'kg',
        acteur: Acteur(utilisateurId: admin, appareilId: 'pc'),
      );
      await flux.stock.entree(
        article,
        quantite: 10,
        origine: 'initial',
        acteur: Acteur(utilisateurId: admin, appareilId: 'pc'),
      );
      final v = await client.bureauVue(EcranTelephone.achats, a);
      final x = (v['articles'] as List).single as Map;
      expect((x['id'], x['disponible'], x.keys.any((k) => '$k'.contains('prix'))), (article, 10, false));
      Map<String, Object?> d(double q) => {
        'piece': piece['Bride'],
        'quantite': 0,
        'quantiteStock': q,
        'article': article,
        'unite': 'kg',
        'fournisseur': null,
      };
      await expectLater(
        client.bureauAction('acheter', d(11), a),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'erreur', ErreurFlux.stockInsuffisant)),
      );
      await client.bureauAction('acheter', d(4), a);
      expect((await flux.piece(piece['Bride']!)).etapeActuelle, EtapeCode.fabrication.name);
      expect((await flux.stock.article(article)).disponible, 6);
    });

    test('Achats : confirme la matière, la pièce avance ; deux fois = déjà fait', () async {
      await regler(ach, {EcranTelephone.achats: Niveau.modifier});
      final a = await entrer(ach);
      final d = {'piece': piece['Bride'], 'quantite': 12.5, 'unite': 'kg', 'fournisseur': 'Métal Blida'};
      await client.bureauAction('acheter', d, a);
      final p = await FluxRepository(c.db, c.historique).piece(piece['Bride']!);
      expect(p.etapeActuelle, EtapeCode.fabrication.name);
      final l = await (c.db.select(c.db.achats)..where((x) => x.pieceId.equals(piece['Bride']!))).getSingle();
      expect((l.quantite, l.unite, l.fournisseur, l.prix), (12.5, 'kg', 'Métal Blida', null));
      await expectLater(client.bureauAction('acheter', d, a), refuse('deja_fait'));
    });

    test('Affectation : partage, dépassement refusé, réponse perdue renvoyée sans doubler', () async {
      await regler(admin, {EcranTelephone.affectation: Niveau.modifier});
      final a = await entrer(admin, pin: '1234');
      final v = pieces(await client.bureauVue(EcranTelephone.affectation, a)).singleWhere((p) => p['designation'] == 'Moyeu');
      expect(v['reste'], 10);
      Map<String, Object?> d(int q, String demande) => {
        'piece': piece['Moyeu'],
        'machine': tour,
        'ouvrier': karim,
        'operation': v['operationId'],
        'quantite': q,
        'demande': demande,
      };
      await client.bureauAction('affecter', d(4, 'd1'), a);
      await client.bureauAction('affecter', d(4, 'd1'), a); // la réponse s'était perdue
      final atelier = AtelierRepository(c.db, c.historique, FluxRepository(c.db, c.historique));
      expect((await atelier.surveillerTravauxOuvrier(karim).first).map((t) => t.affectation.quantite), [4]);
      await expectLater(
        client.bureauAction('affecter', d(7, 'd2'), a),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'erreur', ErreurFlux.depasseReste)),
      );
      await client.bureauAction('affecter', d(6, 'd2'), a);
      expect(pieces(await client.bureauVue(EcranTelephone.affectation, a)).where((p) => p['designation'] == 'Moyeu'), isEmpty);
    });

    test('téléphone : session rouverte seule après un redémarrage du PC ; PIN changé = on s’arrête', () async {
      final config = ConfigAppareil(
        appareilId: 'tel',
        mode: ModeAppareil.telephone,
        hoteServeur: '127.0.0.1',
        portServeur: http.port!,
        jeton: jeton,
      );
      final p = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(c.db),
          stockageConfigProvider.overrideWithValue(StockageConfigMemoire(config)),
          configInitialeProvider.overrideWithValue(config),
        ],
      );
      addTearDown(p.dispose);
      final u = (await c.utilisateurs.detail(ing))!;
      p.read(sessionProvider.notifier).ouvrir(Session(utilisateur: u.utilisateur, permissions: Permissions.vide));
      final secrets = p.read(secretsBureauProvider)..pin = '2222';
      final acces = p.read(accesBureauProvider)!;
      expect(pieces(await acces.vue(EcranTelephone.preparation)), hasLength(1));
      secrets.session = 'session-ancienne';
      expect(pieces(await acces.vue(EcranTelephone.preparation)), hasLength(1));
      secrets
        ..session = null
        ..pin = '0000';
      for (var i = 0; i < 8; i++) {
        await expectLater(acces.vue(EcranTelephone.preparation), refuse('session_expiree'));
      }
      expect((await c.utilisateurs.detail(ing))!.utilisateur.echecsConnexion, 1, reason: 'un seul essai : le compte ne se verrouille pas');
      p.read(sessionProvider.notifier).fermer();
      expect((secrets.pin, secrets.session), (null, null));
    });

    test('Contrôle puis Livraison : rejet avec motif, BL numéroté par le Serveur', () async {
      await regler(ctl, {EcranTelephone.controle: Niveau.modifier});
      final a = await entrer(ctl);
      final v = await client.bureauVue(EcranTelephone.controle, a);
      final motif = ((v['motifs'] as List).first as Map)['id'];
      final photo = await client.bureauPhoto(EcranTelephone.controle, piece['Vis']!, 'defaut.jpg', [1, 2], a);
      Map<String, Object?> d(int rejet, Object? m) => {
        'piece': piece['Vis'],
        'controlee': 10,
        'rejetee': rejet,
        'motif': m,
        'texte': null,
        'mode': '100',
        'rebut': rejet > 0,
        'refaire': false,
        'photo': rejet > 0 ? photo : null,
      };
      await expectLater(client.bureauAction('controler', d(2, null), a), throwsA(isA<FluxException>()));
      await client.bureauAction('controler', d(2, motif), a);
      final ligne = await (c.db.select(c.db.controles)..where((x) => x.pieceId.equals(piece['Vis']!))).getSingle();
      expect((ligne.resultat, ligne.photoDefaut, ligne.controleurId), ('rebut', photo, ctl));

      final flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
      await (c.db.update(
        c.db.pieces,
      )..where((p) => p.id.equals(piece['Vis']!))).write(const PiecesCompanion(etapeActuelle: Value('livraison')));
      await regler(liv, {EcranTelephone.livraison: Niveau.modifier}, droits: {Droit.livrerSansPrix: false});
      final b = await entrer(liv);
      final g = ((await client.bureauVue(EcranTelephone.livraison, b))['clients'] as List).single as Map;
      expect(((g['pieces'] as List).single as Map)['pretes'], 8);
      final livrer = {
        'client': clientId,
        'quantites': {piece['Vis']!: 5},
        'recuPar': 'Omar',
      };
      await expectLater(
        client.bureauAction('livrer', livrer, b),
        throwsA(isA<FluxException>().having((e) => e.erreur, 'erreur', ErreurFlux.livraisonSansPrix)),
      );
      await regler(liv, {EcranTelephone.livraison: Niveau.modifier}, droits: {Droit.livrerSansPrix: true});
      final r = await client.bureauAction('livrer', livrer, b);
      expect(r['numero'], startsWith('BL'));
      expect((await flux.piece(piece['Vis']!)).quantiteLivree, 5);
    });

    // ------------------------------------------------------------ 0.3.44 : le téléphone comme le PC
    final demain = DateTime.now().add(const Duration(days: 3)).toIso8601String().substring(0, 10);
    Map<String, Object?> commande(String cl, {bool valider = true, String nom = 'Palier', int q = 4}) => {
      'client': cl,
      'delai': demain,
      'bc': '',
      'matiereClient': false,
      'valider': valider,
      'lignes': [
        {'designation': nom, 'quantite': q, 'reference': null, 'urgente': true, 'reparation': false},
      ],
    };

    test('commande créée depuis le téléphone : numéro, envoi, délai ; renvoyée deux fois = une seule', () async {
      final r = await entrer(admin, pin: '1234');
      final cl = await client.bureauAction('creerClient', {
        'ecran': 'commandes',
        'societe': 'Atelier Nord',
        'telephone': '',
        'adresse': '',
        'contact': '',
      }, r);
      await expectLater(
        client.bureauAction('creerClient', {
          'ecran': 'commandes',
          'societe': 'atelier  NORD',
          'telephone': '',
          'adresse': '',
          'contact': '',
        }, r),
        throwsA(isA<ClientException>().having((e) => e.erreur, 'erreur', ErreurClient.doublon)),
      );
      final d = {...commande(cl['id'] as String), 'demande': 'x1'};
      final a = await client.bureauAction('creerCommande', d, r);
      expect(a['numero'], startsWith('CMD-'));
      expect(await client.bureauAction('creerCommande', d, r), a);
      final palier = await (c.db.select(c.db.pieces)..where((p) => p.designation.equals('Palier'))).getSingle();
      expect((palier.etapeActuelle, palier.priorite), ('ingenieur', 'urgente'));

      await client.bureauAction('creerCommande', commande(cl['id'] as String, valider: false, nom: 'Coude'), r);
      var v = await client.bureauVue(EcranTelephone.commandes, r, recherche: 'coude');
      final x = (v['commandes'] as List).single as Map<String, dynamic>;
      expect((x['client'], x['aValider']), ('Atelier Nord', 1));
      await client.bureauAction('validerCommande', {'commande': x['id']}, r);
      await expectLater(client.bureauAction('validerCommande', {'commande': x['id']}, r), refuse('deja_fait'));
      await client.bureauAction('delaiCommande', {'commande': x['id'], 'delai': '2030-05-06', 'motif': 'demande du client'}, r);
      v = await client.bureauVue(EcranTelephone.commandes, r, recherche: 'coude');
      expect(DateTime.parse(((v['commandes'] as List).single as Map)['delai'] as String).toLocal().day, 6);
      await expectLater(
        client.bureauAction('creerCommande', {...commande(cl['id'] as String), 'delai': '2020-01-01'}, r),
        throwsA(isA<CommandeException>()),
      );
      // Un ingénieur n'a pas cet écran ; ouvert sans voir les clients, il ne crée rien et ne voit aucun nom.
      final i = await entrer(ing);
      await expectLater(client.bureauAction('creerCommande', commande(clientId), i), refuse('droits_refuses'));
      await regler(ing, {EcranTelephone.commandes: Niveau.modifier}, droits: {Droit.voirClients: false});
      await expectLater(client.bureauAction('creerCommande', commande(clientId), i), refuse('droits_refuses'));
      expect(jsonEncode(await client.bureauVue(EcranTelephone.commandes, i)), isNot(contains('Sonatrach')));
      expect(((await client.bureauVue(EcranTelephone.commandes, i, recherche: 'sonatrach'))['commandes'] as List), isEmpty);
    });

    test('licence expirée : ni commande ni devis, le reste continue', () async {
      await ParametresRepository(c.db).ecrire('licence_etat', {'statut': 'expiree', 'jours': -40});
      await regler(admin, {EcranTelephone.devis: Niveau.modifier});
      final r = await entrer(admin, pin: '1234');
      await expectLater(client.bureauAction('creerCommande', commande(clientId), r), refuse('licence_expiree'));
      expect((await client.bureauVue(EcranTelephone.commandes, r))['expiree'], isTrue);
      await client.bureauAction('creerArticle', {'matiere': null, 'dimension': 'Ø50', 'unite': 'm', 'emplacement': null, 'quantite': 3}, r);
    });

    test('stock : entrée, sortie, inventaire ; jamais sous zéro ; « Voir » lit les mouvements seulement', () async {
      final a = await entrer(ach);
      await client.bureauAction('creerArticle', {'matiere': null, 'dimension': 'Ø50', 'unite': 'm', 'emplacement': 'R2', 'quantite': 3}, a);
      final art = ((await client.bureauVue(EcranTelephone.stock, a))['articles'] as List).single as Map<String, dynamic>;
      expect((art['disponible'] as num).toDouble(), 3);
      Future<num> bouger(String type, num q) async =>
          (await client.bureauAction('stock', {'article': art['id'], 'type': type, 'quantite': q, 'note': null}, a))['disponible'] as num;
      expect(await bouger('entree', 2.5), 5.5);
      expect(await bouger('sortie', 1), 4.5);
      await expectLater(bouger('sortie', 10), throwsA(isA<StockException>().having((e) => e.erreur, 'erreur', ErreurStock.insuffisant)));
      expect(await bouger('inventaire', 4), 4);
      await regler(ach, {EcranTelephone.stock: Niveau.voir});
      expect((await client.bureauAction('mouvements', {'article': art['id']}, a))['mouvements'], hasLength(4));
      await expectLater(bouger('entree', 1), refuse('droits_refuses'));
    });

    test('prix : fermés même au responsable, puis ouverts à une personne ; prix, BL encaissé, archive', () async {
      final r = await entrer(admin, pin: '1234');
      for (final e in EcranTelephone.values.where((e) => e.avecPrix)) {
        await expectLater(client.bureauVue(e, r), refuse('droits_refuses'));
      }
      await expectLater(client.bureauAction('proposerPrix', {'piece': piece['Vis']}, r), refuse('droits_refuses'));
      final flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
      final resp = Acteur(utilisateurId: admin, appareilId: 'srv');
      await flux.enregistrerControle(piece['Vis']!, quantiteControlee: 10, quantiteRejetee: 0, mode: '100', acteur: resp);
      expect((await flux.piece(piece['Vis']!)).etapeActuelle, 'tarification');

      // L'acheteur reçoit les prix : le responsable l'a décidé, et seulement ces écrans.
      await regler(liv, {EcranTelephone.tarification: Niveau.modifier, EcranTelephone.paiement: Niveau.modifier});
      final b = await entrer(liv);
      expect(pieces(await client.bureauVue(EcranTelephone.tarification, b)).single['designation'], 'Vis');
      expect((await client.bureauAction('proposerPrix', {'piece': piece['Vis']}, b))['minutes'], isNotNull);
      await client.bureauAction('fixerPrix', {'piece': piece['Vis'], 'prix': 1200.5}, b);
      expect((await flux.piece(piece['Vis']!)).prixFinal, 1200.5);
      await expectLater(client.bureauAction('fixerPrix', {'piece': piece['Vis'], 'prix': 1}, b), refuse('deja_fait'));
      await client.bureauAction('livrer', {
        'client': clientId,
        'quantites': {piece['Vis']!: 10},
        'recuPar': null,
      }, b);
      // Le prix fixé ne sort pas des écrans avec prix.
      await regler(admin, {
        for (final e in EcranTelephone.values)
          if (!e.avecPrix) e: Niveau.voir,
      });
      for (final e in EcranTelephone.values.where((e) => !e.avecPrix)) {
        final t = jsonEncode(await client.bureauVue(e, r));
        expect(t, isNot(contains('1200')), reason: e.name);
        expect(t, isNot(contains('12005')), reason: e.name);
      }

      final bl = ((await client.bureauVue(EcranTelephone.paiement, b))['bls'] as List).single as Map<String, dynamic>;
      expect(((bl['reste'] as num).toDouble(), bl['client']), (12005.0, 'Sonatrach'));
      Future<void> payer(num m) =>
          client.bureauAction('encaisser', {'bl': bl['id'], 'montant': m, 'mode': 'especes', 'note': null, 'echeance': null}, b);
      await expectLater(payer(20000), throwsA(isA<EncaissementException>()));
      await payer(5);
      await payer(12000);
      expect((await client.bureauVue(EcranTelephone.paiement, b))['bls'], isEmpty);
      expect((await flux.piece(piece['Vis']!)).etapeActuelle, 'archive');
      expect(pieces(await client.bureauVue(EcranTelephone.archive, b)).single['designation'], 'Vis');
      // Client caché : ni son nom, ni une recherche qui le révèle.
      await regler(liv, {EcranTelephone.paiement: Niveau.voir}, droits: {Droit.voirClients: false});
      expect((await client.bureauVue(EcranTelephone.paiement, b, recherche: 'sonatrach'))['bls'], isEmpty);
      await expectLater(payer(1), refuse('droits_refuses'));
    });

    test('sous-traitance : envoyée puis reçue en partie depuis le téléphone', () async {
      final flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
      await flux.definirPreparation(
        piece['Axe']!,
        operations: [(description: 'Trempe', typeMachine: null)],
        options: const [OptionsOperation(externe: true, fournisseur: 'Trempe Blida')],
        acteur: Acteur(utilisateurId: admin),
      );
      await (c.db.update(
        c.db.pieces,
      )..where((p) => p.id.equals(piece['Axe']!))).write(const PiecesCompanion(etapeActuelle: Value('fabrication')));
      final r = await entrer(admin, pin: '1234');
      final a = ((await client.bureauVue(EcranTelephone.sousTraitance, r))['aEnvoyer'] as List).single as Map<String, dynamic>;
      expect((a['envoyables'], a['fournisseur']), (10, 'Trempe Blida'));
      Map<String, Object?> envoi(int q) => {
        'piece': a['id'],
        'operation': a['operationId'],
        'fournisseur': 'Trempe Blida',
        'quantite': q,
        'retour': demain,
        'bon': 'B12',
      };
      await expectLater(client.bureauAction('envoyerSousTraitance', envoi(11), r), throwsA(isA<FluxException>()));
      await client.bureauAction('envoyerSousTraitance', envoi(10), r);
      List<dynamic> envois(Map<String, dynamic> v) => v['envois'] as List;
      final e = envois(await client.bureauVue(EcranTelephone.sousTraitance, r)).single as Map<String, dynamic>;
      await client.bureauAction('recevoirSousTraitance', {'envoi': e['id'], 'bonnes': 7, 'refusees': 0, 'motif': null}, r);
      final v = await client.bureauVue(EcranTelephone.sousTraitance, r);
      expect((envois(v).single as Map)['quantite'], 3);
    });

    test('devis : créé, envoyé, devenu commande ; refusé avec un motif', () async {
      await regler(admin, {EcranTelephone.devis: Niveau.modifier});
      final r = await entrer(admin, pin: '1234');
      Map<String, Object?> devis() => {
        'client': clientId,
        'validite': 30,
        'note': null,
        'lignes': [
          {'designation': 'Carter', 'quantite': 3, 'prix': 900, 'calcule': false},
        ],
      };
      await client.bureauAction('creerDevis', devis(), r);
      await client.bureauAction('creerDevis', devis(), r);
      final l = ((await client.bureauVue(EcranTelephone.devis, r))['devis'] as List).cast<Map<String, dynamic>>();
      expect((l.first['total'] as num).toDouble(), 2700);
      await client.bureauAction('statutDevis', {'devis': l[0]['id'], 'statut': 'envoye'}, r);
      final n = await client.bureauAction('convertirDevis', {'devis': l[0]['id'], 'delai': demain}, r);
      expect(n['numero'], startsWith('CMD-'));
      await expectLater(client.bureauAction('convertirDevis', {'devis': l[0]['id'], 'delai': demain}, r), refuse('deja_fait'));
      await expectLater(
        client.bureauAction('refuserDevis', {'devis': l[1]['id'], 'motif': 'autre', 'texte': ''}, r),
        throwsA(isA<DevisException>()),
      );
      await client.bureauAction('refuserDevis', {'devis': l[1]['id'], 'motif': 'prix', 'texte': null}, r);
      expect((await client.bureauAction('calculerDevis', {'client': clientId, 'designation': 'Inconnue'}, r))['prix'], isNull);
    });

    test('accès réglés depuis le téléphone : le responsable seul, effet immédiat, pas d’écrasement', () async {
      final i = await entrer(ing);
      await expectLater(client.bureauVue(EcranTelephone.utilisateurs, i), refuse('droits_refuses'));
      final r = await entrer(admin, pin: '1234');
      Map<String, dynamic> nadia(Map<String, dynamic> v) =>
          (v['personnes'] as List).cast<Map<String, dynamic>>().singleWhere((u) => u['nom'] == 'Nadia');
      final u = nadia(await client.bureauVue(EcranTelephone.utilisateurs, r));
      expect(jsonEncode(u), isNot(contains('hash')));
      final acces = const AccesPersonne(telephone: {EcranTelephone.controle: Niveau.voir, EcranTelephone.utilisateurs: Niveau.modifier})
          .toJson();
      final d = {'personne': u['id'], 'avant': u['acces'], 'acces': acces};
      await expectLater(client.bureauAction('acces', d, i), refuse('droits_refuses'));
      await client.bureauAction('acces', d, r);
      expect((await client.bureauVue(EcranTelephone.controle, i))['niveau'], 'voir');
      await expectLater(client.bureauVue(EcranTelephone.utilisateurs, i), refuse('droits_refuses'));
      await expectLater(client.bureauAction('acces', d, r), refuse('modifiee'));
    });

    test('demande mal formée : refusée sans rien écrire', () async {
      final r = await entrer(admin, pin: '1234');
      for (final (a, d) in <(String, Map<String, Object?>)>[
        ('creerCommande', {'client': clientId}),
        (
          'creerCommande',
          {
            ...commande(clientId),
            'lignes': ['x'],
          },
        ),
        ('creerClient', {'ecran': 'suivi', 'societe': 'X'}),
        ('stock', {'article': 'x', 'type': 'vol', 'quantite': 1, 'note': null}),
        ('inventee', {}),
      ]) {
        await expectLater(client.bureauAction(a, d, r), throwsA(isA<ReseauException>()), reason: a);
      }
      expect(await c.db.select(c.db.commandes).get(), hasLength(4));
    });
  });
}
