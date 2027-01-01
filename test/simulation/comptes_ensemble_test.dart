// Beaucoup de comptes EN MÊME TEMPS sur beaucoup de commandes : gérants, ingénieurs, achats,
// contrôle, facturation, livraison (téléphone, par le vrai serveur HTTP), ouvriers (téléphones
// avec leur base, synchro), le PC Serveur et un deuxième PC. Chacun lit son écran, attend, puis
// agit sur ce qu'il a lu : entre-temps un collègue a pu faire la même chose sur la même pièce.
//
// ENSEMBLE_GRAINES=1,2,3 ENSEMBLE_COMMANDES=300 flutter test test/simulation/comptes_ensemble_test.dart
// Refus métier (« déjà fait », droits…) = normal ; le reste = bug. À la fin, tout le monde finit
// le travail : chaque pièce doit arriver à l'archive et chaque BL être payé.
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/devis_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/stock_repository.dart';
import 'package:usiflow/data/repositories/utilisateurs_repository.dart';
import 'package:usiflow/domain/acces.dart';
import 'package:usiflow/network/client_serveur.dart';

import 'atelier_simule_test.dart' show Atelier;
import 'fuzz_atelier_test.dart' show Fuzz;

typedef Json = Map<String, dynamic>;

/// Un compte du bureau sur son téléphone.
class Compte {
  Compte(this.nom, this.id, this.appareilId, this.jeton, this.client, this.ecrans);
  final String nom, id, appareilId, jeton;
  final ClientServeur client;
  final Map<EcranTelephone, Niveau> ecrans;
  String? session;
  bool get voitClients => !nom.startsWith('Achats') && !nom.startsWith('Contrôle');

  Future<AuteurDemande> auteur() async {
    if (session == null) {
      final r = await client.bureauOuvrir(appareilId: appareilId, jeton: jeton, utilisateurId: id, pin: '1111');
      if (r['etat'] != 'ok') throw StateError('$nom : session ${r['etat']}');
      session = r['jeton'] as String;
    }
    return AuteurDemande(appareilId: appareilId, jeton: jeton, session: session!);
  }
}

class Ensemble {
  Ensemble(this.w, int graine, this.commandesVoulues) : r = Random(graine), f = (Fuzz(w, graine)..derniereFinSeulement = true);
  final Atelier w;
  final Random r;
  final Fuzz f;
  final int commandesVoulues;
  final comptes = <Compte>[];
  final faites = <String, int>{}; // action → réussies
  final refus = <String, int>{};
  final bls = <String>[];
  final encaisse = <double>[];
  double mouvementsStock = 0;
  late String article;
  int commandes = 0, demandes = 0, simultanees = 0, pireSimultanees = 0, pireMs = 0;
  static const societe = 'ZZ-Secret';

  T pick<T>(List<T> l) => l[r.nextInt(l.length)];

  void bug(String sig, String detail) {
    f.compteBugs[sig] = (f.compteBugs[sig] ?? 0) + 1;
    f.bugs.putIfAbsent(sig, () => detail);
  }

  Future<List<Json>> q(String sql) async => [for (final x in await w.s.db.customSelect(sql).get()) x.data];

  Future<Compte> compte(String nom, String role, {Map<EcranTelephone, Niveau> plus = const {}}) async {
    final id = await w.s.utilisateurs.creer(
      SaisieUtilisateur(nom: nom, pin: '1111', roleIds: {await w.s.roleId(role)}),
      acteur: w.resp,
    );
    if (plus.isNotEmpty) await w.s.utilisateurs.definirAcces(id, AccesPersonne(telephone: plus), acteur: w.resp);
    final client = ClientServeur(hote: '127.0.0.1', port: w.http.port!);
    final appareilId = 'tel-${comptes.length}-bureau';
    final jeton = await client.appairer(
      code: w.appairage.generer().code,
      appareilId: appareilId,
      type: 'telephone',
      nom: nom,
      versionSchema: w.s.db.schemaVersion,
      versionApp: '0.3.30',
    );
    final c = Compte(nom, id, appareilId, jeton, client, await w.s.roles.ecransTelephoneDe(id));
    comptes.add(c);
    return c;
  }

  Future<void> demarrer(int ouvriers) async {
    const argent = {
      EcranTelephone.tarification: Niveau.modifier,
      EcranTelephone.paiement: Niveau.modifier,
      EcranTelephone.devis: Niveau.modifier,
    };
    for (var i = 1; i <= 2; i++) {
      await compte('Gérant $i', 'responsable', plus: argent);
      await compte('Ingénieur $i', 'ingenieur');
      await compte('Achats $i', 'achats');
      await compte('Contrôle $i', 'controle');
      await compte('Facturation $i', 'facturation', plus: argent);
      await compte('Livraison $i', 'livraison');
    }
    for (var i = w.ouvriers.length; i < ouvriers; i++) {
      w.ouvriers['O$i'] = await w.s.creerOuvrier('Ouvrier $i', pin: '1111');
    }
    final m = MachinesRepository(w.s.db, w.s.historique, horloge: w.s.horloge);
    for (var i = 0; i < 5; i++) {
      w.machines['M$i'] = await m.creer(SaisieMachine(nom: 'M$i', type: 'Tour CN', ouvrierIds: w.ouvriers.values.toSet()), acteur: w.resp);
    }
    await m.surveiller().first;
    for (var i = 0; i < 4; i++) {
      await ClientsRepository(w.s.db, w.s.historique, horloge: w.s.horloge).creer(SaisieClient(societe: '$societe $i'), acteur: w.resp);
    }
    article = await w.flux.stock.enregistrer(matiereId: null, dimension: 'Ø40', unite: 'm', acteur: w.resp);
    await w.flux.stock.entree(article, quantite: 1000, origine: 'initial', acteur: w.resp);
    mouvementsStock = 1000;
    f.tels = [for (var i = 1; i < ouvriers; i++) await w.appareil('tel-$i', 'telephone')];
    f.poste = await w.appareil('poste-1', 'poste_client');
    f.motifPause = (await q("SELECT id FROM motif WHERE type = 'pause' LIMIT 1")).first['id'] as String;
    final ids = w.ouvriers.values.toList(); // le dernier n'a pas de téléphone : papier, ou le PC pointe
    for (final (i, t) in f.tels.indexed) {
      f.ouvrierDuTel[t.id] = ids[i];
    }
  }

  /// Une demande HTTP comme l'application la fait ; null = refusée.
  Future<Json?> demander(Compte c, String nom, Future<Json> Function(AuteurDemande) f0) async {
    demandes++;
    simultanees++;
    pireSimultanees = max(pireSimultanees, simultanees);
    final chrono = Stopwatch()..start();
    try {
      for (var essai = 0; ; essai++) {
        try {
          return await f0(await c.auteur());
        } on ReseauException catch (e) {
          if (e.detail != 'session_expiree' || essai > 0) rethrow;
          c.session = null; // 12 h passées : l'application en rouvre une
        }
      }
    } on ReseauException catch (e) {
      if (!const {'deja_fait', 'modifiee', 'droits_refuses'}.contains(e.detail)) bug('HTTP $nom : ${e.detail ?? e.erreur}', '${c.nom} : $e');
      refus['$nom : ${e.detail}'] = (refus['$nom : ${e.detail}'] ?? 0) + 1;
    } on Exception catch (e) {
      if (e is! FluxException && e is! EncaissementException && e is! CommandeException && e is! StockException && e is! ClientException && e is! DevisException) rethrow;
      refus['$nom : $e'] = (refus['$nom : $e'] ?? 0) + 1;
    } finally {
      simultanees--;
      pireMs = max(pireMs, chrono.elapsedMilliseconds);
    }
    return null;
  }

  Future<Json?> voir(Compte c, EcranTelephone e, {String recherche = ''}) async {
    final v = await demander(c, 'voir ${e.name}', (a) => c.client.bureauVue(e, a, recherche: recherche));
    if (v != null && !c.voitClients && '$v'.contains(societe)) bug('FUITE nom du client', '${c.nom} sur ${e.name}');
    return v;
  }

  int _n = 0;
  Future<Json?> agir(Compte c, String action, Json d) async {
    final corps = {...d, 'demande': 'd${_n++}'};
    Future<Json?> une() => demander(c, action, (a) => c.client.bureauAction(action, corps, a));
    // Une fois sur dix la réponse s'est perdue : la même demande repart, parfois pendant la première.
    final double_ = r.nextInt(10) == 0;
    final res = double_ ? await Future.wait([une(), une()]) : [await une()];
    final ok = res.nonNulls.firstOrNull;
    if (ok != null) faites[action] = (faites[action] ?? 0) + 1;
    return ok;
  }

  List<Json> liste(Json? v, String k) => [for (final x in (v?[k] as List?) ?? const []) x as Json];

  Future<void> reflechir() => Future<void>.delayed(Duration(milliseconds: r.nextInt(12)));

  Map<String, Object?> ligne(int q0) => {
    'designation': 'Pièce ${r.nextInt(40)} Ø${10 + r.nextInt(80)}',
    'quantite': q0,
    'reference': null,
    'urgente': r.nextInt(8) == 0,
    'reparation': false,
  };

  /// La personne ouvre un de ses écrans, regarde, et fait une chose. [finir] : toujours dans le
  /// bon sens (fin de la simulation). Rend vrai si quelque chose a avancé.
  Future<bool> tour(Compte c, {EcranTelephone? ecran, bool finir = false}) async {
    final EcranTelephone e = ecran ?? pick<EcranTelephone>(c.ecrans.keys.toList());
    final v = await voir(c, e, recherche: !finir && r.nextInt(12) == 0 ? pick(['Ø4', 'pièce 1', societe, '%', 'CMD']) : '');
    if (v == null) return false;
    if (!finir) await reflechir();
    Future<void> reculer(Json p) =>
        agir(c, 'reculer', {'piece': p['id'], 'ecran': e.name, 'motif': null, 'texte': 'erreur', 'forcer': r.nextBool(), 'matiereRendue': r.nextBool()});
    final pieces = liste(v, 'pieces');
    final recule = !finir && v.containsKey('motifsRetour') && r.nextInt(12) == 0;
    switch (e) {
      case EcranTelephone.commandes:
        final aValider = [for (final x in liste(v, 'commandes')) if ((x['aValider'] as int) > 0) x];
        if (aValider.isNotEmpty && (finir || r.nextBool())) {
          return await agir(c, 'validerCommande', {'commande': pick(aValider)['id']}) != null;
        }
        if (finir) return false;
        final toutes = liste(v, 'commandes');
        if (toutes.isNotEmpty && r.nextInt(6) == 0) {
          await agir(c, 'delaiCommande', {'commande': pick(toutes)['id'], 'delai': '2027-02-${10 + r.nextInt(18)}', 'motif': 'le client a demandé'});
          return true;
        }
        if (commandes >= commandesVoulues) return false;
        commandes++;
        await agir(c, 'creerCommande', {
          'client': pick(liste(v, 'clients'))['id'],
          'delai': '2027-01-${10 + r.nextInt(18)}',
          'bc': null,
          'matiereClient': r.nextInt(3) == 0,
          'valider': r.nextBool(),
          'lignes': [for (var i = 0; i <= r.nextInt(4); i++) ligne(1 + r.nextInt(12))],
        });
        return true;
      case EcranTelephone.preparation:
        if (pieces.isEmpty) return false;
        final p = pick(pieces);
        if (recule) {
          await reculer(p);
          return true;
        }
        if ((p['gamme'] as List).isEmpty || (!finir && r.nextInt(5) == 0)) {
          await agir(c, 'preparer', {
            'piece': p['id'],
            'lu': v['lu'],
            'quandMeme': finir || r.nextInt(4) == 0,
            'brut': 'Ø40 × 100',
            'matiere': null,
            'operations': [
              for (var i = 0; i <= r.nextInt(3); i++)
                {
                  'description': ['Tournage', 'Fraisage', 'Perçage'][i],
                  'type': 'Tour CN',
                  'minutes': 5,
                  'premiere': false,
                  'controleApres': false,
                  'nature': 'usinage',
                  'externe': false,
                  'fournisseur': null,
                },
            ],
          });
        }
        if (!finir && r.nextInt(6) == 0) await agir(c, 'commenter', {'piece': p['id'], 'texte': 'À voir'});
        return await agir(c, 'avancer', {'piece': p['id']}) != null;
      case EcranTelephone.achats:
        if (pieces.isEmpty) return false;
        final p = pick(pieces);
        if (recule) {
          await reculer(p);
          return true;
        }
        final stock = r.nextBool() ? 1 + r.nextInt(3) : 0;
        return await agir(c, 'acheter', {
              'piece': p['id'],
              'quantite': stock == 0 || r.nextInt(3) == 0 ? 2 : 0,
              'quantiteStock': stock,
              'article': stock == 0 ? null : article,
              'unite': 'm',
              'fournisseur': 'Fournisseur',
            }) !=
            null;
      case EcranTelephone.stock:
        if (finir) return false;
        final q0 = 1 + r.nextInt(5), entree = r.nextBool();
        if (await agir(c, 'stock', {'type': entree ? 'entree' : 'sortie', 'article': article, 'quantite': q0, 'note': null}) != null) {
          mouvementsStock += entree ? q0 : -q0;
        }
        return true;
      case EcranTelephone.affectation:
        if (pieces.isEmpty) return false;
        final p = pick(pieces);
        if (recule) {
          await reculer(p);
          return true;
        }
        final m = pick(liste(v, 'machines'));
        final reste = (p['reste'] as num).toInt();
        return await agir(c, 'affecter', {
              'piece': p['id'],
              'machine': m['id'],
              'ouvrier': pick(liste(m, 'ouvriers'))['id'],
              'operation': p['operationId'],
              'quantite': !finir && r.nextInt(4) == 0 ? 1 + r.nextInt(max(1, reste)) : null,
            }) !=
            null;
      case EcranTelephone.controle:
        if (pieces.isEmpty) return false;
        final p = pick(pieces);
        if (recule) {
          await reculer(p);
          return true;
        }
        final reste = (p['quantite'] as int) - (p['acceptee'] as int);
        if (reste <= 0) bug('CONTRÔLE pièce déjà toute acceptée', '$p');
        final n = finir ? max(1, reste) : 1 + r.nextInt(max(1, reste));
        final rej = finir || r.nextInt(5) > 0 ? 0 : 1 + r.nextInt(n);
        final rebut = r.nextBool();
        return await agir(c, 'controler', {
              'piece': p['id'],
              'controlee': n,
              'rejetee': rej,
              'motif': null,
              'texte': rej > 0 ? 'cote' : null,
              'mode': r.nextBool() ? '100' : 'echantillon',
              'rebut': rej > 0 && rebut,
              'refaire': rej > 0 && rebut && r.nextBool(),
              'photo': null,
            }) !=
            null;
      case EcranTelephone.tarification:
        if (pieces.isEmpty) return false;
        final p = pick(pieces);
        if (recule) {
          await reculer(p);
          return true;
        }
        await demander(c, 'proposerPrix', (a) => c.client.bureauAction('proposerPrix', {'piece': p['id']}, a));
        return await agir(c, 'fixerPrix', {'piece': p['id'], 'prix': (1 + r.nextInt(50)) * 100}) != null;
      case EcranTelephone.livraison:
        final cl = liste(v, 'clients');
        if (cl.isEmpty) return false;
        final g = pick(cl);
        final siennes = liste(g, 'pieces');
        if (recule) {
          await reculer(pick(siennes));
          return true;
        }
        final choix = {
          for (final p in siennes)
            if (finir || r.nextBool()) '${p['id']}': finir ? p['pretes'] as int : 1 + r.nextInt(max(1, p['pretes'] as int)),
        };
        if (choix.isEmpty) return false;
        final res = await agir(c, 'livrer', {'client': g['id'], 'quantites': choix, 'recuPar': null});
        if (res != null) bls.add('${res['numero']}');
        return res != null;
      case EcranTelephone.paiement:
        final l = liste(v, 'bls');
        if (l.isEmpty) return false;
        final b = pick(l);
        final reste = (b['reste'] as num).toDouble();
        final montant = finir || r.nextBool() ? reste : max(1, (reste * r.nextDouble()).floorToDouble()).toDouble();
        final ok = await agir(c, 'encaisser', {'bl': b['id'], 'montant': montant, 'mode': 'especes', 'note': 'ensemble', 'echeance': null});
        if (ok != null) encaisse.add(montant);
        return ok != null;
      case EcranTelephone.devis:
        if (finir) return false;
        final l = [for (final d in liste(v, 'devis')) if (d['statut'] != 'refuse' && d['commande'] != true) d];
        if (l.isNotEmpty && r.nextBool()) {
          final d = pick(l);
          switch (r.nextInt(3)) {
            case 0:
              await agir(c, 'statutDevis', {'devis': d['id'], 'statut': 'envoye'});
            case 1:
              await agir(c, 'refuserDevis', {'devis': d['id'], 'motif': 'prix', 'texte': null});
            default:
              await agir(c, 'convertirDevis', {'devis': d['id'], 'delai': '2027-02-10'});
          }
        } else if (l.length < 20) {
          await agir(c, 'creerDevis', {
            'client': pick(liste(v, 'clients'))['id'],
            'validite': 30,
            'note': null,
            'lignes': [
              {'designation': 'Axe', 'quantite': 1 + r.nextInt(9), 'prix': 500, 'calcule': false},
            ],
          });
        }
        return true;
      case EcranTelephone.clients || EcranTelephone.suivi || EcranTelephone.journee || EcranTelephone.archive || EcranTelephone.utilisateurs || EcranTelephone.sousTraitance:
        return false;
    }
  }

  /// Une action d'un écran que la personne n'a pas : toujours refusée, rien ne change.
  Future<void> interdit(Compte c) async {
    const actions = {
      EcranTelephone.commandes: 'validerCommande',
      EcranTelephone.preparation: 'avancer',
      EcranTelephone.achats: 'acheter',
      EcranTelephone.controle: 'controler',
      EcranTelephone.tarification: 'fixerPrix',
      EcranTelephone.livraison: 'livrer',
      EcranTelephone.paiement: 'encaisser',
      EcranTelephone.utilisateurs: 'acces',
    };
    final fermes = [for (final e in actions.keys) if (!c.ecrans.containsKey(e)) e];
    if (fermes.isEmpty) return;
    final e = pick(fermes);
    for (final essai in [
      () async => c.client.bureauVue(e, await c.auteur()),
      () async => c.client.bureauAction(actions[e]!, const {'piece': 'x'}, await c.auteur()),
    ]) {
      try {
        await essai();
        bug('DROIT écran fermé ouvert quand même', '${c.nom} → ${e.name}');
      } on ReseauException catch (x) {
        if (x.detail == 'session_expiree') {
          c.session = null;
        } else if (x.detail != 'droits_refuses') {
          bug('DROIT refus inattendu', '${c.nom} → ${e.name} : ${x.detail}');
        }
      }
    }
  }

  /// Le responsable au PC Serveur : mêmes pièces, même moment.
  Future<void> pc() => switch (r.nextInt(17)) {
    0 || 1 => f.affecter(),
    2 || 3 => f.controle(),
    4 || 5 => f.tarifer(),
    6 || 7 => f.livrer(),
    8 => f.encaisser(null),
    9 => f.reculer(),
    10 => f.saisirFiche(),
    11 => f.pointerAuBureau(),
    12 => f.annulerBl(),
    13 => f.retourClient(),
    14 => f.facturer(),
    15 => f.interrompreOuTransferer(),
    _ => f.retirer(),
  };

  Future<void> invariants(String quand) async {
    await f.invariants(quand);
    Future<void> vide(String nom, String sql) async {
      final l = await q(sql);
      if (l.isNotEmpty) bug('INVARIANT $nom', '$quand : ${l.length}, ex. ${l.take(3).toList()}${l.first['pid'] == null ? '' : '\n${await trace('${l.first['pid']}')}'}');
    }

    for (final (t, col) in const [('commande', 'numero'), ('piece', 'numero'), ('livraison', 'numero_bl'), ('facture', 'numero')]) {
      await vide('$t : $col en double', "SELECT $col, COUNT(*) n FROM $t WHERE $col IS NOT NULL GROUP BY 1 HAVING n > 1");
    }
    await vide('accepté > quantité', 'SELECT numero, quantite, quantite_acceptee FROM piece WHERE quantite_acceptee > quantite OR quantite_acceptee < 0');
    await vide('livré > accepté', 'SELECT id pid, numero, quantite, quantite_acceptee, quantite_livree, etape_actuelle FROM piece WHERE quantite_livree > quantite_acceptee');
    await vide(
      'livré ≠ somme des BL',
      "SELECT p.id pid, p.numero, p.quantite_livree, IFNULL(SUM(l.quantite), 0) s FROM piece p LEFT JOIN livraison_ligne l ON l.piece_id = p.id AND l.supprime = 0 "
          "AND l.livraison_id IN (SELECT id FROM livraison WHERE statut = 'valide') GROUP BY p.id HAVING p.quantite_livree > s",
    );
    await vide(
      'BL mélangé (deux clients)',
      'SELECT l.livraison_id FROM livraison_ligne l JOIN piece p ON p.id = l.piece_id JOIN commande c ON c.id = p.commande_id JOIN livraison b ON b.id = l.livraison_id WHERE c.client_id <> b.client_id',
    );
    final stock = (await q("SELECT IFNULL(SUM(quantite), 0) s FROM mouvement_stock WHERE supprime = 0 AND origine NOT IN ('piece','annulation')")).single['s'] as num;
    if ((stock - mouvementsStock).abs() > 0.001 && quand != 'en route') bug('STOCK mouvements perdus ou en double', '$quand : base $stock, attendu $mouvementsStock');
    await vide('stock négatif', 'SELECT article_id, SUM(quantite) s FROM mouvement_stock WHERE supprime = 0 GROUP BY 1 HAVING s < -0.001');
    await vide(
      'matière prise deux fois',
      "SELECT m.piece_id, SUM(m.quantite) s, COUNT(*) n FROM mouvement_stock m JOIN achat a ON a.id = m.achat_id WHERE a.statut = 'valide' AND m.supprime = 0 AND m.origine = 'piece' "
          "AND NOT EXISTS (SELECT 1 FROM historique h WHERE h.piece_id = m.piece_id AND h.etape_apres IN ('achats','ingenieur','commande') AND h.etape_avant NOT IN ('commande','ingenieur')) GROUP BY 1 HAVING n > 1",
    );
  }

  /// Chaque passage d'étape part d'où le précédent est arrivé : sinon deux personnes ont
  /// fait avancer la même pièce en même temps.
  Future<void> parcours() async {
    final h = await q("SELECT piece_id, action, etape_avant a, etape_apres b FROM historique WHERE etape_apres IS NOT NULL AND etape_avant IS NOT NULL AND etape_avant <> etape_apres AND piece_id NOT IN (SELECT piece_id FROM historique WHERE appareil_id = 'poste-1' AND piece_id IS NOT NULL) ORDER BY rowid");
    final ou = <Object?, Object?>{};
    for (final x in h) {
      final p = x['piece_id'];
      if (ou.containsKey(p) && ou[p] != x['a']) bug('PARCOURS étape sautée ou faite deux fois', 'pièce $p : était en ${ou[p]}, ligne ${x['a']} → ${x['b']} (${x['action']})');
      ou[p] = x['b'];
    }
    for (final x in await q('SELECT id, etape_actuelle e FROM piece')) {
      if (ou.containsKey(x['id']) && ou[x['id']] != x['e']) bug('PARCOURS historique ≠ pièce', '${x['id']} : ${x['e']} / ${ou[x['id']]}');
    }
  }

  Future<void> ensemble() async {
    var fini = false;
    final sw = Stopwatch()..start();
    Future<void> boucle(Future<void> Function() pas) async {
      while (!fini) {
        try {
          await pas();
        } catch (e, st) {
          bug('EXCEPTION ${e.runtimeType}', '$e\n${st.toString().split('\n').where((l) => l.contains('usiflow')).take(4).join('\n')}');
        }
        await reflechir();
      }
    }

    final gens = <Future<void>>[
      for (final c in comptes) boucle(() async => r.nextInt(25) == 0 ? interdit(c) : tour(c)),
      for (final t in f.tels)
        boucle(() async {
          await f.telephone(t);
          // Un ouvrier sur trois pointe hors ligne, et envoie plus tard.
          if (r.nextInt(3) > 0) await t.synchro();
        }),
      boucle(pc),
      boucle(() async {
        await f.encaisser(f.poste);
        await f.poste.synchro();
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }),
      // Le temps passe ; on vérifie en route.
      boucle(() async {
        w.avancer(Duration(minutes: 1 + r.nextInt(4)));
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }),
    ];
    // Assez de commandes, puis encore un moment où tout le monde travaille dessus.
    while (commandes < commandesVoulues && sw.elapsed < const Duration(minutes: 6)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    await Future<void>.delayed(const Duration(seconds: 5));
    fini = true;
    await Future.wait(gens);
  }

  /// Fin de journée : plus d'erreurs ni de retours, chacun vide ses listes, toujours ensemble.
  Future<void> ecouler() async {
    Compte de(String n, int i) => comptes.firstWhere((c) => c.nom == '$n ${i + 1}');
    for (final t in f.tels) {
      await t.synchro();
    }
    final qui = [
      for (var i = 0; i < 2; i++) ...[
        (de('Gérant', i), EcranTelephone.commandes),
        (de('Ingénieur', i), EcranTelephone.preparation),
        (de('Achats', i), EcranTelephone.achats),
        (de('Gérant', i), EcranTelephone.affectation),
        (de('Contrôle', i), EcranTelephone.controle),
        (de('Facturation', i), EcranTelephone.tarification),
        (de('Livraison', i), EcranTelephone.livraison),
        (de('Facturation', i), EcranTelephone.paiement),
      ],
    ];
    var vides = 0;
    for (var k = 0; k < 60 && vides < 3; k++) {
      final avant = '${await q('SELECT etape_actuelle e, COUNT(*) n FROM piece GROUP BY 1')}${await q('SELECT COUNT(*) n FROM paiement')}';
      await Future.wait([
        for (final (c, e) in qui)
          () async {
            for (var i = 0; i < 120 && await tour(c, ecran: e, finir: true); i++) {}
          }(),
      ]);
      w.avancer(const Duration(minutes: 30));
      // Les ouvriers finissent tout ce qu'ils ont (le bureau saisit la fiche papier du dernier).
      for (final a in await q("SELECT a.id, a.statut, a.quantite, a.ouvrier_id, (SELECT p.type FROM pointage p WHERE p.affectation_id = a.id AND p.supprime = 0 ORDER BY p.horodatage DESC, p.rowid DESC LIMIT 1) t "
          "FROM affectation a JOIN operation o ON o.id = a.operation_id WHERE a.statut IN ('en_file','en_cours') AND a.supprime = 0 ORDER BY o.ordre")) {
        final id = a['id'] as String, maintenant = w.s.horloge.maintenant();
        try {
          if (a['t'] == null || a['t'] == 'pause') await w.atelier.demarrerBureau(id, heure: maintenant, acteur: w.resp);
          await w.atelier.terminerBureau(id, heure: maintenant, quantite: a['quantite'] as int, forcer: true, acteur: w.resp);
        } on FluxException catch (e) {
          refus['fin de journée : ${e.erreur.name}'] = (refus['fin de journée : ${e.erreur.name}'] ?? 0) + 1;
        }
      }
      // Plus de pièces déclarées que reçues de l'opération d'avant : le bureau confirme (À faire maintenant).
      for (final p in await q('SELECT id FROM pointage WHERE a_verifier = 1 AND supprime = 0')) {
        await w.atelier.validerPointage(p['id'] as String, acteur: w.resp);
      }
      // Tout livré et payé, le reste au rebut : « Archiver » (page Livraison & paiement).
      for (final p in await w.encaissements.piecesSoldeesEnAttente()) {
        await w.encaissements.archiver(p, acteur: w.resp);
      }
      final apres = '${await q('SELECT etape_actuelle e, COUNT(*) n FROM piece GROUP BY 1')}${await q('SELECT COUNT(*) n FROM paiement')}';
      vides = avant == apres ? vides + 1 : 0;
    }
    final reste = await q("SELECT id, numero, etape_actuelle e, quantite q, quantite_faite f, quantite_acceptee a, quantite_livree l, quantite_a_refaire r FROM piece WHERE statut = 'active' AND etape_actuelle <> 'archive'");
    for (final x in reste) {
      final cle = 'BLOQUÉE en ${x['e']}, n’arrive pas à l’archive';
      bug(cle, f.bugs.containsKey(cle) ? '' : '$x\n${await trace('${x['id']}')}');
    }
  }

  Future<String> trace(String id) async {
    final h = await w.s.db
        .customSelect('SELECT appareil_id, action, etape_avant, etape_apres, motif, details FROM historique WHERE piece_id = ?1 ORDER BY rowid', variables: [Variable<String>(id)])
        .get();
    final af = await q("SELECT a.id, a.statut, a.quantite, a.retouche, o.ordre, o.statut os FROM affectation a JOIN operation o ON o.id = a.operation_id WHERE o.piece_id = '$id'");
    final bl = await q("SELECT b.numero_bl, b.statut, l.quantite, l.supprime FROM livraison_ligne l JOIN livraison b ON b.id = l.livraison_id WHERE l.piece_id = '$id'");
    final a = await w.atelier.aAffecter(id).then((x) => '${x?.operation} reste ${x?.reste}', onError: (Object e) => '$e');
    final pt = await q("SELECT o.ordre, p.type, p.quantite_faite q, p.a_verifier v, p.ecart_flux e, a.statut, a.retouche r FROM pointage p JOIN affectation a ON a.id = p.affectation_id JOIN operation o ON o.id = a.operation_id WHERE o.piece_id = '$id' AND p.type = 'fin' AND p.supprime = 0");
    return 'à affecter : $a\nFIN : $pt\n${h.map((x) => x.data.values.join(' / ')).join('\n')}\n$af\n$bl';
  }

  Future<void> bilan() async {
    final enDouble = bls.length - bls.toSet().length;
    if (enDouble > 0) bug('BL même numéro rendu deux fois', '$enDouble');
    final p = (await q("SELECT COUNT(*) n, IFNULL(SUM(json_extract(details, '\$.montant')), 0) s FROM historique WHERE action = 'paiement' AND appareil_id LIKE '%-bureau'")).single;
    if (p['n'] != encaisse.length || ((p['s'] as num) - encaisse.fold<double>(0, (a, b) => a + b)).abs() > 0.01) {
      bug('ARGENT paiements perdus ou en double', 'base $p, confirmés ${encaisse.length} pour ${encaisse.fold<double>(0, (a, b) => a + b)}');
    }
  }
}

void main() {
  final demande = Platform.environment['ENSEMBLE_GRAINES'];
  final graines = (demande ?? '1').split(',').map(int.parse).toList();
  final n = int.parse(Platform.environment['ENSEMBLE_COMMANDES'] ?? '40');
  final ouvriers = int.parse(Platform.environment['ENSEMBLE_OUVRIERS'] ?? '9');
  for (final g in graines) {
    test('${13 + ouvriers} comptes ensemble, $n commandes, graine $g', () async {
      final w = Atelier();
      await w.demarrer();
      final e = Ensemble(w, g, n);
      final sw = Stopwatch()..start();
      try {
        await e.demarrer(ouvriers);
        await e.ensemble();
        await e.parcours();
        await e.invariants('après le travail ensemble');
        await e.ecouler();
        await e.parcours();
        await e.invariants('à la fin');
        await e.bilan();
        await e.f.bilan();
      } finally {
        final c = (await e.q("SELECT (SELECT COUNT(*) FROM commande) c, (SELECT COUNT(*) FROM piece) p, (SELECT COUNT(*) FROM piece WHERE etape_actuelle = 'archive') ar, (SELECT COUNT(*) FROM livraison) b, (SELECT COUNT(*) FROM paiement) pa")).single;
        final rep =
            '@@ graine $g : $c, ${e.demandes} demandes (${e.pireSimultanees} en même temps au plus, la plus lente ${e.pireMs} ms), ${sw.elapsed.inSeconds} s, ${e.f.bugs.length} problème(s)\n'
            'faites ${e.faites}\nrefus ${(e.refus.entries.toList()..sort((a, b) => b.value - a.value)).take(30).map((x) => '${x.value}× ${x.key}').join('\n   ')}\n'
            '${e.f.bugs.entries.map((x) => '• [${e.f.compteBugs[x.key]}×] ${x.key}\n   ${x.value}').join('\n')}\n';
        // ignore: avoid_print
        print(rep);
        if (Platform.environment['ENSEMBLE_DOSSIER'] case final d?) File('$d/ensemble-$g.txt').writeAsStringSync('$rep\n${e.f.rapport()}');
        await w.arreter();
      }
      expect(e.f.bugs.keys, isEmpty);
    }, timeout: const Timeout(Duration(minutes: 20)));
  }
}
