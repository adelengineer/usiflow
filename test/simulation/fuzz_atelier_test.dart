// Mise à l'épreuve aléatoire (fuzz) : 1 Serveur, 1 poste client et 3 téléphones
// font des milliers d'actions au hasard (graine fixe → rejouable), avec coupures réseau
// (synchro au hasard) et horloges qui avancent. Après chaque action, on vérifie des
// invariants sur le Serveur ; à la fin, tout le monde se synchronise et on compare.
//
// FUZZ_GRAINES=1,2,3 FUZZ_PAS=600 flutter test test/simulation/fuzz_atelier_test.dart
// Un « refus métier » (FluxException…) est normal ; toute autre exception = bug.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/network/envoi.dart';

import 'atelier_simule_test.dart' show Atelier, Appareil;

final elargi = Platform.environment['FUZZ_ELARGI'] != '0';
final _ecart = int.parse(Platform.environment['FUZZ_ECART'] ?? '0');
final _tous = int.parse(Platform.environment['FUZZ_TOUS'] ?? '5');
const _refusMetier = <Type>[FluxException, EncaissementException, CommandeException, ClientException];

class Fuzz {
  Fuzz(this.w, this.graine) : r = Random(graine);
  final Atelier w;
  final int graine;
  final Random r;
  late List<Appareil> tels;
  late Appareil poste;
  final journal = <String>[];
  final bugs = <String, String>{}; // signature → 1er exemple
  final compteBugs = <String, int>{};
  final refus = <String, int>{};
  int actions = 0;
  int maxPaiements = 0;
  String? motifPause;
  bool derniereFinSeulement = false;

  T _pick<T>(List<T> l) => l[r.nextInt(l.length)];

  void _bug(String sig, String detail) {
    compteBugs[sig] = (compteBugs[sig] ?? 0) + 1;
    bugs.putIfAbsent(sig, () => '$detail\n   dernières actions : ${journal.skip(max(0, journal.length - 8)).join(' ; ')}');
  }

  Future<void> _faire(String nom, Future<void> Function() f) async {
    journal.add(nom);
    actions++;
    try {
      await f();
    } catch (e, st) {
      if (_refusMetier.contains(e.runtimeType)) {
        final k = '$nom → ${e.toString().split('\n').first}';
        refus[k] = (refus[k] ?? 0) + 1;
      } else {
        final lignes = st.toString().split('\n').where((l) => l.contains('package:usiflow')).take(3).join(' | ');
        _bug('EXCEPTION $nom : ${e.runtimeType} ${e.toString().split('\n').first}', '$e\n   $lignes');
      }
    }
  }

  Future<List<Map<String, Object?>>> _q(Appareil? a, String sql) async =>
      (await (a?.db ?? w.s.db).customSelect(sql).get()).map((r) => r.data).toList();

  Future<String> _trace(Object? id) async {
    final h = await _q(null, "SELECT appareil_id, action, etape_avant, etape_apres, motif FROM historique WHERE piece_id = '$id' ORDER BY rowid");
    final af = await _q(null, "SELECT a.id, a.statut, a.quantite, a.retouche, o.ordre, o.statut os FROM affectation a JOIN operation o ON o.id = a.operation_id WHERE o.piece_id = '$id'");
    final pt = await _q(
      null,
      "SELECT p.affectation_id, p.type, p.quantite_faite, p.supprime, p.a_verifier, p.ecart_flux, p.source FROM pointage p JOIN affectation a ON a.id = p.affectation_id "
      "JOIN operation o ON o.id = a.operation_id WHERE o.piece_id = '$id' ORDER BY p.horodatage",
    );
    final pc = await _q(null, "SELECT etape_actuelle, quantite, quantite_faite, quantite_a_refaire FROM piece WHERE id = '$id'");
    return '\n   pièce=$pc\n   historique=${h.map((x) => x.values.join('/')).join(' ; ')}\n   affectations=$af\n   pointages=$pt';
  }

  Acteur _acteurTel(Appareil t, String? ouvrierId) => Acteur(utilisateurId: ouvrierId, appareilId: t.id);

  Future<void> demarrer() async {
    // Horloges : tel-2 retarde de 20 min, tel-3 avance de 7 min (B4).
    // FUZZ_ECART=minutes : écarts tirés au hasard jusqu'à ± cette valeur.
    final ecart = _ecart;
    final decalages = ecart == 0
        ? const [Duration.zero, Duration(minutes: -20), Duration(minutes: 7)]
        : [for (var i = 0; i < 3; i++) Duration(minutes: r.nextInt(2 * ecart + 1) - ecart)];
    journal.add('écarts ${decalages.map((d) => d.inMinutes)}');
    tels = [for (var i = 1; i <= 3; i++) await w.appareil('tel-$i', 'telephone', decalage: decalages[i - 1])];
    poste = await w.appareil('poste-1', 'poste_client');
    motifPause = (await _q(null, "SELECT id FROM motif WHERE type = 'pause' LIMIT 1")).firstOrNull?['id'] as String?;
  }

  // ------------------------------------------------------------------ actions Serveur
  Future<void> nouvelleCommande() => _faire('srv:commande', () async {
    final q = 1 + r.nextInt(12);
    final deuxOps = r.nextInt(3) == 0;
    final id = await w.commandes.creer(
      SaisieCommande(
        clientId: w.clientId,
        delai: DateTime.utc(2027, 1, 10),
        matiereClient: true,
        lignes: [SaisieLigne(designation: 'P${actions % 97}', quantite: q)],
      ),
      acteur: w.resp,
      surServeur: true,
    );
    final p = (await w.commandes.pieces(id)).single.id;
    await w.flux.avancer(p, acteur: w.resp); // → préparation
    if (deuxOps) {
      await w.flux.definirPreparation(
        p,
        operations: const [(description: 'Tournage', typeMachine: 'Tour CN'), (description: 'Fraisage', typeMachine: 'Tour CN')],
        acteur: w.resp,
      );
    }
    var garde = 0;
    while ((await w.flux.piece(p)).etapeActuelle != 'fabrication' && garde++ < 6) {
      await w.flux.avancer(p, acteur: w.resp);
    }
  });

  Future<List<String>> _piecesA(String etape, [Appareil? a]) async =>
      [for (final x in await _q(a, "SELECT id FROM piece WHERE etape_actuelle = '$etape' AND supprime = 0")) x['id'] as String];

  Future<void> affecter() async {
    final ps = await _piecesA('fabrication');
    if (ps.isEmpty) return;
    final p = _pick(ps);
    final ops = await w.flux.operations(p);
    final op = ops.isEmpty ? null : _pick(ops); // sans gamme : opération créée à la 1re affectation
    await _faire('srv:affecter', () async {
      final q = r.nextInt(3) == 0 ? 1 + r.nextInt(8) : null;
      await w.atelier.affecter(
        pieceId: p,
        machineId: _pick(w.machines.values.toList()),
        ouvrierId: _pick(w.ouvriers.values.toList()),
        quantite: q,
        operationId: op?.id,
        acteur: w.resp,
      );
    });
  }

  /// Chaque téléphone appartient à un ouvrier (Amine n'a pas de téléphone : fiche papier).
  late final Map<String, String> ouvrierDuTel = {
    'tel-1': w.ouvriers['Karim']!,
    'tel-2': w.ouvriers['Yacine']!,
    'tel-3': w.ouvriers['Sofiane']!,
  };

  Future<Map<String, Object?>?> _affectation(Appareil? a, String statuts) async {
    // Comme sur le téléphone : « FIN par erreur » seulement pour son dernier travail fini.
    if (statuts.contains('terminee') && derniereFinSeulement) {
      final ouverts = await _affectation(a, "'en_file','en_cours'");
      if (ouverts != null || r.nextInt(4) > 0) return ouverts;
      return (await _q(a, "SELECT a.id, a.ouvrier_id, a.quantite, a.statut FROM affectation a JOIN pointage p ON p.affectation_id = a.id AND p.type = 'fin' AND p.supprime = 0 "
              "WHERE a.supprime = 0 AND a.ouvrier_id = '${ouvrierDuTel[a!.id]}' ORDER BY p.horodatage DESC LIMIT 1"))
          .where((x) => x['statut'] == 'terminee')
          .firstOrNull;
    }
    final filtre = a != null && ouvrierDuTel.containsKey(a.id) ? " AND ouvrier_id = '${ouvrierDuTel[a.id]}'" : '';
    final l = await _q(a, "SELECT id, ouvrier_id, quantite, statut FROM affectation WHERE statut IN ($statuts) AND supprime = 0$filtre");
    return l.isEmpty ? null : _pick(l);
  }

  Future<void> retirer() async {
    final a = await _affectation(null, "'en_file','en_cours'");
    if (a == null) return;
    await _faire('srv:retirer(${a['statut']})', () => w.atelier.retirer(a['id'] as String, acteur: w.resp));
  }

  Future<void> saisirFiche() async {
    final a = await _affectation(null, "'en_file'");
    if (a == null) return;
    final fin = w.s.horloge.maintenant();
    final q = (a['quantite'] as int) + (r.nextInt(4) == 0 ? r.nextInt(3) - 1 : 0);
    await _faire('srv:fiche', () => w.atelier.saisirFiche(
      a['id'] as String,
      debut: fin.subtract(Duration(minutes: 10 + r.nextInt(200))),
      fin: fin,
      quantite: max(0, q),
      forcer: r.nextBool(),
      acteur: w.resp,
    ));
  }

  Future<void> reculer() async {
    final ps = await _q(null, "SELECT id, etape_actuelle FROM piece WHERE etape_actuelle IN ('fabrication','controle','tarification','livraison') AND supprime = 0");
    if (ps.isEmpty) return;
    final p = _pick(ps);
    await _faire('srv:reculer(${p['etape_actuelle']})', () async {
      await w.flux.reculer(p['id'] as String, acteur: w.resp, motifTexte: 'erreur');
    });
  }

  Future<void> controle() async {
    final ps = await _piecesA('controle');
    if (ps.isEmpty) return;
    final p = await w.flux.piece(_pick(ps));
    final rej = r.nextInt(4) == 0 ? 1 + r.nextInt(max(1, p.quantiteFaite)) : 0;
    await _faire('srv:controle(rej=$rej)', () => w.flux.enregistrerControle(
      p.id,
      quantiteControlee: max(1, p.quantiteFaite),
      quantiteRejetee: min(rej, max(1, p.quantiteFaite)),
      motifTexte: rej > 0 ? 'cote' : null,
      rebut: rej > 0 && r.nextBool(),
      acteur: w.resp,
    ));
  }

  Future<void> tarifer() async {
    final ps = await _piecesA('tarification');
    if (ps.isEmpty) return;
    final p = _pick(ps);
    await _faire('srv:prix', () async {
      await w.flux.fixerPrix(p, prixUnitaire: (1 + r.nextInt(50)) * 100.0, acteur: w.resp); // passe aussi en Livraison
    });
  }

  Future<void> livrer() async {
    final ps = await _q(null, "SELECT p.id, p.quantite_faite, c.client_id FROM piece p JOIN commande c ON c.id = p.commande_id WHERE p.etape_actuelle = 'livraison' AND p.supprime = 0");
    if (ps.isEmpty) return;
    final p = _pick(ps);
    final q = max(1, (p['quantite_faite'] as int) - r.nextInt(2));
    await _faire('srv:BL', () async {
      await w.livraisons.creerBl(clientId: p['client_id'] as String, quantites: {p['id'] as String: q}, surServeur: true, acteur: w.resp);
    });
  }

  Future<void> encaisser(Appareil? a) async {
    final bls = await _q(a, "SELECT id FROM livraison WHERE statut = 'valide' AND supprime = 0");
    if (bls.isEmpty) return;
    final bl = _pick(bls)['id'] as String;
    final enc = a?.encaissements ?? w.encaissements;
    await _faire('${a?.id ?? 'srv'}:encaisser', () async {
      final reste = (await enc.detail(bl)).reste;
      if (reste <= 0) return;
      final m = r.nextBool() ? reste : (reste * (0.2 + r.nextDouble() * 0.7)).roundToDouble();
      await enc.enregistrer(livraisonId: bl, montant: max(1, m), mode: r.nextInt(4) == 0 ? 'cheque' : 'especes', acteur: a == null ? w.resp : Acteur(appareilId: a.id));
    });
  }

  Future<void> annulerBl() async {
    final bls = await _q(null, "SELECT id FROM livraison WHERE statut = 'valide' AND supprime = 0");
    if (bls.isEmpty) return;
    await _faire('srv:annulerBL', () => w.livraisons.annulerBl(_pick(bls)['id'] as String, motif: 'erreur', acteur: w.resp));
  }


  // ------------------------------------------------------------------ actions élargies
  Future<void> cheque() async {
    final l = await _q(null, "SELECT id FROM paiement WHERE mode = 'cheque' AND statut = 'valide' AND supprime = 0 AND IFNULL(cheque_statut, '') NOT IN ('encaisse','rejete')");
    if (l.isEmpty) return;
    final id = _pick(l)['id'] as String;
    if (r.nextBool()) {
      await _faire('srv:chèque encaissé', () => w.encaissements.encaisserCheque(id, acteur: w.resp));
    } else {
      await _faire('srv:chèque rejeté', () => w.encaissements.rejeterCheque(id, motif: 'sans provision', acteur: w.resp));
    }
  }

  Future<void> paiementGlobal() async {
    await _faire('srv:paiement global', () async {
      await w.encaissements.enregistrerGlobal(clientId: w.clientId, montant: (1 + r.nextInt(40)) * 500.0, mode: r.nextInt(3) == 0 ? 'cheque' : 'especes', acteur: w.resp);
    });
  }

  Future<void> acompte() async {
    await _faire('srv:acompte', () async {
      await w.encaissements.enregistrerAcompte(clientId: w.clientId, montant: (1 + r.nextInt(10)) * 1000.0, mode: 'especes', acteur: w.resp);
    });
  }

  Future<void> retourClient() async {
    final l = await _q(null, "SELECT l.livraison_id, l.piece_id, l.quantite FROM livraison_ligne l JOIN livraison b ON b.id = l.livraison_id WHERE b.statut = 'valide' AND l.supprime = 0 AND l.quantite > 0");
    if (l.isEmpty) return;
    final x = _pick(l);
    final d = _pick(DecisionRetour.values);
    await _faire('srv:retour client(${d.name})', () async {
      await w.livraisons.enregistrerRetour(
        livraisonId: x['livraison_id'] as String,
        pieceId: x['piece_id'] as String,
        quantite: 1 + r.nextInt(x['quantite'] as int),
        motif: 'défaut',
        decision: d,
        montantAvoir: d == DecisionRetour.avoir ? 500 : null,
        acteur: w.resp,
      );
    });
  }

  Future<void> interrompreOuTransferer() async {
    final a = await _affectation(null, "'en_cours'");
    if (a == null) return;
    final q = r.nextInt((a['quantite'] as int) + 1);
    if (r.nextBool()) {
      await _faire('srv:interrompre', () => w.atelier.interrompre(a['id'] as String, quantiteFaite: q, acteur: w.resp));
    } else {
      await _faire('srv:transférer', () => w.atelier.transferer(a['id'] as String, ouvrierId: _pick(w.ouvriers.values.toList()), quantiteFaite: q, acteur: w.resp));
    }
  }

  Future<void> pretes(Appareil t) async {
    final a = await _affectation(t, "'en_cours'");
    if (a == null) return;
    await _faire('${t.id}:prêtes', () => t.atelier.signalerPretes(a['id'] as String, quantite: r.nextInt((a['quantite'] as int) + 1), acteur: _acteurTel(t, a['ouvrier_id'] as String?)));
  }

  /// v0.3.37 — le bureau pointe à la place de l'ouvrier, pendant qu'un téléphone hors ligne
  /// a peut-être déjà pointé le même travail de son côté.
  Future<void> pointerAuBureau() async {
    final a = await _affectation(null, "'en_file','en_cours'");
    if (a == null) return;
    final id = a['id'] as String;
    final dernier = (await _q(null, "SELECT type, horodatage FROM pointage WHERE affectation_id = '$id' AND supprime = 0 ORDER BY horodatage DESC, rowid DESC LIMIT 1")).firstOrNull;
    final maintenant = w.s.horloge.maintenant();
    final avant = dernier == null ? maintenant.subtract(const Duration(hours: 4)) : DateTime.parse(dernier['horodatage'] as String);
    // Entre le dernier pointage et maintenant (tel-3 avance : l'écart peut être négatif).
    final ecart = max(0, maintenant.difference(avant).inSeconds);
    final heure = maintenant.subtract(Duration(seconds: r.nextInt(ecart + 1)));
    final type = dernier?['type'];
    if (type == null || type == 'pause') {
      await _faire('srv:bureau debut', () => w.atelier.demarrerBureau(id, heure: heure, acteur: w.resp));
    } else if (motifPause != null && r.nextInt(3) == 0) {
      await _faire('srv:bureau pause', () => w.atelier.pauseBureau(id, heure: heure, motifId: motifPause!, acteur: w.resp));
    } else {
      final q = r.nextInt((a['quantite'] as int) + 1);
      await _faire('srv:bureau fin(q=$q)', () => w.atelier.terminerBureau(id, heure: heure, quantite: q, forcer: r.nextBool(), acteur: w.resp));
    }
  }

  Future<void> facturer() async {
    final bls = await _q(null, "SELECT id FROM livraison WHERE statut = 'valide' AND supprime = 0");
    if (bls.isEmpty) return;
    await _faire('srv:facture', () => w.encaissements.facturer(_pick(bls)['id'] as String, surServeur: true, acteur: w.resp));
  }
  /// B10 — coupure pendant l'envoi : le Serveur applique, la réponse se perd ; l'appareil
  /// renverra tout au prochain cycle.
  Future<void> reponsePerdue() async {
    final a = _pick(w.appareils);
    await _faire('${a.id}:réponse perdue', () async {
      final lot = await FileEnvoi(a.db).lot(500);
      if (lot.isEmpty) return;
      await RecepteurEnvois(w.s.db, horloge: w.s.horloge).appliquer(lot, appareilId: a.id, typeAppareil: a.type);
    });
  }

  // ------------------------------------------------------------------ actions téléphone
  Future<void> telephone(Appareil t) async {
    final a = await _affectation(t, "'en_file','en_cours','terminee'");
    if (a == null) return;
    final id = a['id'] as String;
    final ac = _acteurTel(t, a['ouvrier_id'] as String?);
    final dernier = (await _q(t, "SELECT type FROM pointage WHERE affectation_id = '$id' AND supprime = 0 ORDER BY horodatage DESC, rowid DESC LIMIT 1"))
        .firstOrNull?['type'] as String?;
    if (a['statut'] == 'terminee') {
      if (r.nextInt(8) == 0) await _faire('${t.id}:annulerFin', () => t.atelier.annulerFin(id, acteur: ac));
      return;
    }
    if (dernier == null || dernier == 'pause') {
      await _faire('${t.id}:debut', () => t.atelier.debut(id, acteur: ac));
    } else if (motifPause != null && r.nextInt(4) == 0) {
      await _faire('${t.id}:pause', () => t.atelier.pause(id, motifId: motifPause!, acteur: ac));
    } else {
      final q0 = a['quantite'] as int;
      final q = switch (r.nextInt(6)) {
        0 => q0 + 1 + r.nextInt(3), // déclare plus
        1 => max(0, q0 - 1 - r.nextInt(2)), // déclare moins
        _ => q0,
      };
      final forcer = r.nextBool();
      await _faire('${t.id}:fin(q=$q/$q0,forcer=$forcer)', () => t.atelier.fin(id, quantite: q, forcer: forcer, rebut: r.nextInt(10) == 0 ? 1 : 0, motifRebut: 'casse', acteur: ac));
    }
  }

  // ------------------------------------------------------------------ invariants
  Future<void> invariants(String quand) async {
    Future<void> regle(String nom, String sql) async {
      final l = await _q(null, sql);
      if (l.isNotEmpty && !bugs.containsKey('INVARIANT $nom')) {
        _bug('INVARIANT $nom', '$quand : ${l.take(3).toList()}${l.first.containsKey('piece') ? await _trace(l.first['piece']) : ''}');
      } else if (l.isNotEmpty) {
        _bug('INVARIANT $nom', '');
      }
    }

    await regle('quantité faite négative ou > quantité+à refaire', 'SELECT id piece, quantite, quantite_faite FROM piece WHERE quantite_faite < 0 OR quantite_faite > quantite + quantite_a_refaire');
    await regle(
      'étape inconnue',
      "SELECT id, etape_actuelle FROM piece WHERE etape_actuelle NOT IN ('commande','ingenieur','achats','fabrication','controle','tarification','livraison','paiement','archive')",
    );
    await regle(
      'affectation en_cours sans DÉBUT',
      "SELECT a.id FROM affectation a WHERE a.statut = 'en_cours' AND a.supprime = 0 AND NOT EXISTS (SELECT 1 FROM pointage p WHERE p.affectation_id = a.id AND p.supprime = 0 AND p.type IN ('debut','reglage','reprise'))",
    );
    await regle(
      'affectation active sur pièce hors Fabrication',
      "SELECT a.id, a.statut, pc.etape_actuelle, pc.id piece FROM affectation a JOIN operation o ON o.id = a.operation_id JOIN piece pc ON pc.id = o.piece_id "
          "WHERE a.statut = 'en_file' AND a.supprime = 0 AND pc.etape_actuelle NOT IN ('fabrication','achats','preparation','commande')",
    );
    await regle(
      'livré (retours déduits) > commandé',
      "SELECT pc.id piece, pc.quantite, SUM(l.quantite) - (SELECT IFNULL(SUM(r.quantite), 0) FROM retour_client r WHERE r.piece_id = pc.id AND r.supprime = 0 AND r.decision <> 'avoir') s FROM livraison_ligne l JOIN livraison b ON b.id = l.livraison_id JOIN piece pc ON pc.id = l.piece_id "
          "WHERE b.statut = 'valide' AND l.supprime = 0 GROUP BY pc.id HAVING s > pc.quantite",
    );
    await regle(
      'BL payé plus que son montant',
      "SELECT b.id, (SELECT SUM(prix_unitaire*quantite) FROM livraison_ligne l WHERE l.livraison_id = b.id AND l.supprime = 0) - COALESCE(b.remise,0) m, "
          "(SELECT SUM(montant) FROM paiement p WHERE p.livraison_id = b.id AND p.supprime = 0 AND p.statut = 'valide' AND p.mode NOT IN ('perte')) pay "
          "FROM livraison b WHERE b.supprime = 0 AND b.statut = 'valide' AND pay > m + 0.5",
    );
    await regle(
      'pièce en Contrôle/plus loin avec opération non terminée',
      "SELECT pc.id, pc.etape_actuelle, o.statut FROM piece pc JOIN operation o ON o.piece_id = pc.id AND o.supprime = 0 "
          "WHERE pc.etape_actuelle IN ('controle','tarification','livraison') AND o.statut NOT IN ('terminee') AND pc.quantite_a_refaire = 0",
    );
    await regle(
      'crédit client négatif',
      "SELECT c.id, (SELECT IFNULL(SUM(montant),0) FROM paiement p WHERE p.client_id = c.id AND p.livraison_id IS NULL AND p.supprime = 0 AND p.statut = 'valide' AND p.mode <> 'credit') "
          "- (SELECT IFNULL(SUM(montant),0) FROM paiement p WHERE p.client_id = c.id AND p.supprime = 0 AND p.statut = 'valide' AND p.mode = 'credit') AS credit FROM client c WHERE credit < -0.5",
    );
    await regle(
      'affectation terminée dont le dernier pointage n’est pas une FIN (ou l’inverse)',
      "SELECT a.id, a.statut, o.piece_id piece FROM affectation a JOIN operation o ON o.id = a.operation_id WHERE a.supprime = 0 AND a.statut IN ('terminee','en_cours') AND (a.statut = 'terminee') <> IFNULL("
          "(SELECT p.type = 'fin' FROM pointage p WHERE p.affectation_id = a.id AND p.supprime = 0 ORDER BY p.horodatage DESC, p.created_at DESC, p.rowid DESC LIMIT 1), a.statut = 'terminee')",
    );
    await regle(
      'pointage dans le futur sans « à vérifier »',
      "SELECT id, type, horodatage, appareil_origine FROM pointage WHERE supprime = 0 AND a_verifier = 0 AND julianday(horodatage) > julianday('${w.s.horloge.maintenant().add(const Duration(minutes: 2)).toIso8601String()}')",
    );
    await regle('montant négatif ou nul', "SELECT id, montant FROM paiement WHERE montant <= 0 AND supprime = 0");
    await regle('quantité livrée nulle ou négative', "SELECT id, quantite FROM livraison_ligne WHERE quantite < 0 AND supprime = 0");
    final nPay = (await _q(null, 'SELECT COUNT(*) n FROM paiement')).single['n'] as int;
    if (nPay < maxPaiements) _bug('INVARIANT paiement disparu', '$quand : $nPay < $maxPaiements');
    maxPaiements = max(maxPaiements, nPay);
    final fk = await _q(null, 'PRAGMA foreign_key_check');
    if (fk.isNotEmpty) _bug('INVARIANT clé étrangère cassée', '$quand : ${fk.take(3).toList()}');
  }

  /// Fin : tout le monde se synchronise ; on compare et on cherche les pièces bloquées.
  Future<void> bilan() async {
    for (var i = 0; i < 4; i++) {
      for (final a in w.appareils) {
        await _faire('${a.id}:synchro', () async => a.synchro());
      }
    }
    await invariants('après synchro finale');
    for (final a in w.appareils) {
      final n = await a.enAttente();
      if (n > 0) {
        final l = await _q(a, 'SELECT table_nom, COUNT(*) n FROM sync_file_attente GROUP BY table_nom');
        _bug('SYNCHRO file non vidée', '${a.id} : $n lignes coincées $l');
      }
      for (final t in ['piece:etape_actuelle,quantite_faite', 'affectation:statut', 'operation:statut', 'paiement:montant,statut', 'livraison:statut']) {
        final parts = t.split(':');
        final sql = 'SELECT id, ${parts[1]} FROM ${parts[0]} ORDER BY id';
        final srv = {for (final x in await _q(null, sql)) x['id']: x.toString()};
        final loc = {for (final x in await _q(a, sql)) x['id']: x.toString()};
        var diff = 0;
        String? ex;
        for (final e in loc.entries) {
          if (srv[e.key] != e.value) {
            diff++;
            ex ??= 'appareil ${e.value} / Serveur ${srv[e.key]}';
          }
        }
        if (a.type == 'poste_client' || parts[0] != 'paiement') {
          for (final k in srv.keys) {
            if (!loc.containsKey(k) && parts[0] != 'paiement' && parts[0] != 'livraison') {
              diff++;
              ex ??= 'absente sur ${a.id} : ${srv[k]}';
            }
          }
        }
        if (diff > 0) _bug('DIVERGENCE ${parts[0]} (${a.type})', '${a.id} : $diff lignes différentes ; ex. $ex');
      }
    }
    // Pièces bloquées : toutes les ops terminées, rien en cours, mais toujours en Fabrication.
    final bloquees = await _q(
      null,
      "SELECT pc.id, pc.quantite, pc.quantite_faite FROM piece pc WHERE pc.etape_actuelle = 'fabrication' AND pc.supprime = 0 "
          "AND NOT EXISTS (SELECT 1 FROM operation o WHERE o.piece_id = pc.id AND o.supprime = 0 AND o.statut <> 'terminee') "
          "AND EXISTS (SELECT 1 FROM operation o WHERE o.piece_id = pc.id AND o.supprime = 0)",
    );
    if (bloquees.isNotEmpty) {
      final id = bloquees.first['id'];
      final h = await _q(null, "SELECT appareil_id, action, etape_avant, etape_apres, motif FROM historique WHERE piece_id = '$id' ORDER BY rowid");
      final af = await _q(null, "SELECT a.id, a.statut, a.quantite, a.retouche, o.ordre, o.statut os FROM affectation a JOIN operation o ON o.id = a.operation_id WHERE o.piece_id = '$id'");
      final pt = await _q(null, "SELECT p.affectation_id, p.type, p.quantite_faite, p.supprime, p.a_verifier, p.ecart_flux FROM pointage p JOIN affectation a ON a.id = p.affectation_id JOIN operation o ON o.id = a.operation_id WHERE o.piece_id = '$id' ORDER BY p.horodatage");
      _bug('BLOQUÉE ops terminées mais pièce en Fabrication', '${bloquees.length} : ${bloquees.take(3).toList()}\n   historique=${h.map((x) => x.values.join('/')).join(' ; ')}\n   affectations=$af\n   pointages=$pt');
    }
    // Recalcul : un état « juste » ne doit pas changer si on recalcule.
    final avant = {for (final x in await _q(null, "SELECT id, etape_actuelle, quantite_faite FROM piece WHERE etape_actuelle = 'fabrication' ORDER BY id")) x['id']: x.toString()};
    final traces = {for (final id in avant.keys) id: await _trace(id)};
    for (final p in await _piecesA('fabrication')) {
      // Comme ReconciliationServeur : en retouche (dernier contrôle non conforme), pas de recalcul.
      final ctl = await _q(null, "SELECT resultat FROM controle WHERE piece_id = '$p' AND supprime = 0 AND type = 'final' ORDER BY date DESC LIMIT 1");
      if (ctl.firstOrNull?['resultat'] == 'non_conforme') {
        avant.remove(p);
        continue;
      }
      await _faire('srv:recalcul', () => w.atelier.recalculerFabrication(p, acteur: w.resp));
    }
    for (final id in avant.keys) {
      final apres = (await _q(null, "SELECT id, etape_actuelle, quantite_faite FROM piece WHERE id = '$id'")).single.toString();
      if (apres != avant[id]) _bug('RECALCUL change l’état (état non à jour)', '${avant[id]} → $apres ${traces[id]}');
    }
    final integ = (await _q(null, 'PRAGMA integrity_check')).single.values.first;
    if (integ != 'ok') _bug('INTÉGRITÉ base Serveur', '$integ');
  }

  Future<void> lancer(int pas) async {
    await demarrer();
    for (var i = 0; i < 3; i++) {
      await nouvelleCommande();
    }
    for (var i = 0; i < pas; i++) {
      final x = r.nextInt(100);
      if (x < 8) {
        await nouvelleCommande();
      } else if (x < 22) {
        await affecter();
      } else if (x < 52) {
        await telephone(_pick(tels));
      } else if (x < 57) {
        await saisirFiche();
      } else if (x < 60) {
        await retirer();
      } else if (x < 63) {
        await reculer();
      } else if (x < 70) {
        await controle();
      } else if (x < 75) {
        await tarifer();
      } else if (x < 79) {
        await livrer();
      } else if (x < 84) {
        await encaisser(r.nextBool() ? null : poste);
      } else if (x < 85) {
        await annulerBl();
      } else if (x < 92 && elargi) {
        await switch (r.nextInt(10)) {
          0 => cheque(),
          1 => paiementGlobal(),
          2 => acompte(),
          3 => retourClient(),
          4 => interrompreOuTransferer(),
          5 => pretes(_pick(tels)),
          6 => facturer(),
          7 || 8 => pointerAuBureau(),
          _ => reponsePerdue(),
        };
      } else {
        final a = _pick(w.appareils);
        await _faire('${a.id}:synchro', () async => a.synchro());
      }
      w.avancer(Duration(minutes: r.nextInt(30)));
      // Quelqu'un change l'heure d'un téléphone en pleine journée (FUZZ_ECART).
      if (_ecart > 0 && r.nextInt(60) == 0) {
        final t = _pick(tels);
        final saut = r.nextInt(2 * _ecart + 1) - _ecart;
        journal.add('${t.id}:heure changée de $saut min');
        t.horloge.avancer(Duration(minutes: saut));
      }
      if (i % _tous == 0) await invariants('pas $i');
    }
    await bilan();
  }

  String rapport() {
    final b = StringBuffer('=== graine $graine : $actions actions, ${bugs.length} problèmes distincts\n');
    for (final e in bugs.entries) {
      b.writeln('• [${compteBugs[e.key]}×] ${e.key}\n   ${e.value}');
    }
    b.writeln('refus métier (normaux) : ${refus.entries.map((e) => '${e.value}× ${e.key}').take(25).join('\n   ')}');
    return b.toString();
  }
}

void main() {
  // Lancé seulement à la demande (FUZZ_GRAINES=…) : chaque nuit par .github/workflows/nuit.yml, ou à la main pour chercher des bugs.
  final demande = Platform.environment['FUZZ_GRAINES'];
  final graines = (demande ?? '1').split(',').map(int.parse).toList();
  final pas = int.parse(Platform.environment['FUZZ_PAS'] ?? '300');
  for (final g in graines) {
    test('fuzz graine $g ($pas pas)', () async {
      final w = Atelier();
      await w.demarrer();
      final f = Fuzz(w, g);
      try {
        await f.lancer(pas);
      } finally {
        // De nuit : seulement les graines en échec. À la main : toutes.
        final dossier = Platform.environment['FUZZ_DOSSIER'];
        if (dossier == null || f.bugs.isNotEmpty) {
          final rep = f.rapport();
          // ignore: avoid_print
          print(rep);
          File('${dossier ?? '/tmp'}/fuzz-$g.txt').writeAsStringSync(rep);
        }
        await w.arreter();
      }
      expect(f.bugs, isEmpty, reason: f.rapport());
    }, timeout: const Timeout(Duration(minutes: 30)), skip: demande == null ? 'FUZZ_GRAINES non défini' : false);
  }
}
