import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show mergeSort;
import 'package:drift/drift.dart';

import '../core/util/delais.dart';
import '../core/util/horloge.dart';
import '../core/util/texte.dart';
import '../core/licence/licence_service.dart';
import '../data/db/database.dart';
import '../data/repositories/achats_repository.dart';
import '../data/repositories/atelier_repository.dart';
import '../data/repositories/changements_commande_repository.dart';
import '../data/repositories/clients_repository.dart';
import '../data/repositories/commandes_repository.dart';
import '../data/repositories/devis_repository.dart';
import '../data/repositories/encaissements_repository.dart';
import '../data/repositories/journee_repository.dart';
import '../data/repositories/tarification_repository.dart';
import '../data/repositories/flux_repository.dart';
import '../data/repositories/historique_repository.dart';
import '../data/repositories/listes_repository.dart';
import '../data/repositories/livraisons_repository.dart';
import '../data/repositories/machines_repository.dart';
import '../data/repositories/parametres_repository.dart';
import '../data/repositories/plans_repository.dart';
import '../data/repositories/roles_repository.dart';
import '../data/repositories/stock_repository.dart';
import '../data/repositories/suivi_repository.dart';
import '../data/repositories/tableau_de_bord_repository.dart';
import '../data/repositories/utilisateurs_repository.dart';
import '../domain/services/auth_service.dart';
import '../domain/acces.dart';
import '../domain/dimension_matiere.dart';
import '../domain/etapes.dart';
import '../domain/natures_operation.dart';
import '../domain/permissions.dart';
import '../core/util/nombres.dart';

part 'bureau_telephone_suite.dart';

/// Refus d'une demande faite depuis un téléphone (droit absent, demande mal formée).
class BureauException implements Exception {
  const BureauException(this.code);
  final String code;
  static const droit = BureauException('droits_refuses');
  static const requete = BureauException('requete_invalide');
  @override
  String toString() => 'BureauException($code)';
}

/// Les écrans du bureau sur téléphone, servis par le Serveur.
///
/// Rien de tout cela n'est copié sur le téléphone : il demande, le Serveur regarde les
/// droits de la PERSONNE à chaque demande et ne répond que ce qu'elle peut voir. Un nom de
/// client masqué ne quitte pas le PC ; un prix ne part que sur les écrans avec prix, à qui le
/// responsable les a ouverts ; un téléphone perdu ne contient rien de plus. Les actions passent
/// par les mêmes règles que sur le PC.
class BureauTelephone {
  BureauTelephone(this.db, {required this.dossierPlans, Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final Directory? dossierPlans;
  final Horloge horloge;

  late final historique = HistoriqueRepository(db, horloge: horloge);
  late final roles = RolesRepository(db, historique, horloge: horloge);
  late final flux = FluxRepository(db, historique, horloge: horloge);
  late final atelier = AtelierRepository(db, historique, flux, horloge: horloge);
  late final suivi = SuiviRepository(db, horloge: horloge);
  late final livraisons = LivraisonsRepository(db, historique, flux, horloge: horloge);
  late final achats = AchatsRepository(db, historique, flux, horloge: horloge);
  late final plans = PlansRepository(db, historique, dossier: dossierPlans, horloge: horloge);

  late final utilisateurs = UtilisateursRepository(db, historique, roles, horloge: horloge);
  late final auth = AuthService(db: db, utilisateurs: utilisateurs, roles: roles, historique: historique, horloge: horloge);

  static const limite = 100;

  Future<Niveau> _niveau(String utilisateurId, EcranTelephone e) async => (await roles.ecransTelephoneDe(utilisateurId))[e] ?? Niveau.cache;

  /// Contenu d'un écran. [recherche] : n°, désignation, client…
  Future<Map<String, Object?>> vue(EcranTelephone e, String utilisateurId, {String recherche = ''}) async {
    final niveau = await _niveau(utilisateurId, e);
    if (niveau == Niveau.cache) throw BureauException.droit;
    final droits = await roles.permissionsDe(utilisateurId);
    final clients = droits.a(Droit.voirClients);
    final etape = _etapeDe(e);
    final retour = niveau == Niveau.modifier && etape != null && droits.peutReculer(etape);
    return {
      'niveau': niveau.name,
      // Heure du Serveur : pour savoir si la pièce a changé pendant une saisie.
      'lu': horloge.maintenant().toUtc().toIso8601String(),
      if (retour)
        'motifsRetour': [
          for (final m in await ListesRepository(db, historique).motifs(TypeMotif.retour))
            {'id': m.id, 'libelle': m.libelle, 'code': m.code},
        ],
      ...switch (e) {
        EcranTelephone.suivi => await _suivi(recherche, clients),
        EcranTelephone.affectation => await _affectation(recherche, clients, retour: retour),
        EcranTelephone.preparation => await _preparation(recherche, clients),
        EcranTelephone.achats => await _achats(recherche, clients),
        EcranTelephone.controle => await _controle(recherche, clients),
        EcranTelephone.livraison => await _livraison(recherche, clients),
        EcranTelephone.commandes => await _vueCommandes(recherche, clients, modifier: niveau == Niveau.modifier),
        EcranTelephone.clients => await _vueClients(recherche, clients),
        EcranTelephone.stock => await _vueStock(recherche),
        EcranTelephone.sousTraitance => await _vueSousTraitance(recherche, clients),
        EcranTelephone.tarification => await _vueTarification(recherche, clients),
        EcranTelephone.paiement => await _vuePaiement(recherche, clients),
        EcranTelephone.devis => await _vueDevis(recherche, clients, modifier: niveau == Niveau.modifier),
        EcranTelephone.journee => await _vueJournee(recherche),
        EcranTelephone.archive => await _vueArchive(recherche, clients),
        EcranTelephone.utilisateurs => await _vueUtilisateurs(recherche),
      },
    };
  }

  /// Accueil du téléphone : combien de choses attendent sur chaque écran ouvert à la personne
  /// (mêmes listes que les écrans), les retards et l'état des machines. Jamais un écran caché.
  Future<Map<String, Object?>> accueil(String utilisateurId) async {
    final ouverts = (await roles.ecransTelephoneDe(utilisateurId)).keys.toSet();
    final c = await TableauDeBordRepository(db, horloge: horloge).surveillerCompteurs().first;
    final comptes = <EcranTelephone, int>{
      for (final e in ouverts)
        e: switch (e) {
          EcranTelephone.affectation => (await atelier.surveillerAAffecter().first).where((p) => !p.externe).length,
          EcranTelephone.commandes =>
            (await db
                    .customSelect(
                      "SELECT COUNT(DISTINCT p.commande_id) AS n FROM piece p JOIN commande c ON c.id = p.commande_id "
                      "WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'commande' AND c.supprime = 0 AND c.statut <> 'annulee'",
                    )
                    .getSingle())
                .read<int>('n'),
          EcranTelephone.preparation => c.preparation,
          EcranTelephone.achats => c.matiereNonAchetee,
          EcranTelephone.sousTraitance => c.sousTraitance,
          EcranTelephone.controle => c.controle,
          EcranTelephone.livraison => (await livraisons.surveillerALivrer().first).length,
          EcranTelephone.tarification => c.tarification,
          EcranTelephone.paiement => (await _encaissements.surveillerAEncaisser().first).length,
          _ => 0,
        },
    };
    final retard = !ouverts.contains(EcranTelephone.suivi)
        ? null
        : await db
              .customSelect(
                "SELECT COUNT(*) AS n, MIN(IFNULL(p.delai, c.delai)) AS d FROM piece p JOIN commande c ON c.id = p.commande_id "
                "WHERE p.supprime = 0 AND p.statut = 'active' AND IFNULL(p.delai, c.delai) < ?1 "
                "AND p.etape_actuelle NOT IN ('livraison','paiement','archive')",
                variables: [Variable.withString(debutJourLocal(horloge.maintenant()).toIso8601String())],
              )
              .getSingle();
    final machines = !ouverts.contains(EcranTelephone.suivi) && !ouverts.contains(EcranTelephone.affectation)
        ? const <String>[]
        : [for (final f in await atelier.surveillerFiles().first) _machine(f)['etat']! as String];
    return {
      'comptes': {for (final e in comptes.entries) e.key.name: e.value},
      if (retard != null) 'retard': {'n': retard.read<int>('n'), 'delai': retard.readNullable<String>('d')},
      if (machines.isNotEmpty)
        'machines': {
          for (final etat in const ['marche', 'pause', 'libre', 'panne']) etat: machines.where((m) => m == etat).length,
        },
    };
  }

  /// Étape dont les pièces sont sur cet écran (« Retour arrière ») ; null : aucune.
  static EtapeCode? _etapeDe(EcranTelephone e) => switch (e) {
    EcranTelephone.affectation => EtapeCode.fabrication,
    EcranTelephone.preparation => EtapeCode.ingenieur,
    EcranTelephone.achats => EtapeCode.achats,
    EcranTelephone.controle => EtapeCode.controle,
    EcranTelephone.livraison => EtapeCode.livraison,
    EcranTelephone.tarification => EtapeCode.tarification,
    _ => null,
  };

  Map<String, Object?> _piece(Piece p, {required String numero, required DateTime delai, String? societe}) => {
    'id': p.id,
    'numero': numero,
    'designation': p.designation,
    'quantite': p.quantite,
    'etape': p.etapeActuelle,
    'priorite': p.priorite,
    'delai': delai.toUtc().toIso8601String(),
    'retard': delaiDepasse(delai, horloge.maintenant()),
    'plan': p.planId,
    'client': ?societe,
  };

  /// Client masqué : chercher son nom ne trouve rien.
  Future<List<PieceSuivi>> _pieces({String? etape, String recherche = '', bool enRetard = false, required bool clients}) =>
      suivi.surveiller(etape: etape, filtre: recherche, enRetard: enRetard, limite: limite, parClient: clients).first;

  Map<String, Object?> _ligne(PieceSuivi p, bool clients) =>
      _piece(p.piece, numero: p.numero, delai: p.delai, societe: clients ? p.societe : null);

  // ---------------------------------------------------------------- écrans
  Future<Map<String, Object?>> _suivi(String recherche, bool clients) async {
    final retards = recherche.trim().isEmpty;
    final pieces = await _pieces(recherche: recherche, enRetard: retards, clients: clients);
    return {
      'pieces': [for (final p in pieces) _ligne(p, clients)],
      'machines': !retards ? const [] : [for (final f in await atelier.surveillerFiles().first) _machine(f)],
    };
  }

  Map<String, Object?> _machine(FileMachine f) {
    final t = f.travaux.where((t) => t.enCours).firstOrNull ?? f.travaux.where((t) => t.enPause).firstOrNull;
    return {
      'id': f.machine.id,
      'nom': f.machine.nom,
      'etat': f.machine.statut == MachinesRepository.statutEnPanne
          ? 'panne'
          : t == null
          ? 'libre'
          : (t.enCours ? 'marche' : 'pause'),
      'ouvrier': t?.ouvrierNom,
      'piece': t == null ? null : '${t.numero} · ${t.designation}',
      'depuis': t?.dernierHorodatage?.toUtc().toIso8601String(),
      'file': f.travaux.length,
    };
  }

  Future<Map<String, Object?>> _affectation(String recherche, bool clients, {required bool retour}) async {
    final tout = (await atelier.surveillerAAffecter().first).where((p) => !p.externe).toList();
    String numero(PieceAAffecter p) => p.piece.numero ?? '—';
    final liste = [
      for (final p in tout)
        if (correspond(recherche, [numero(p), p.piece.designation, p.piece.reference, if (clients) p.societe])) p,
    ];
    final machines = await MachinesRepository(db, historique, horloge: horloge).surveiller().first;
    return {
      'total': liste.length,
      'pieces': [
        for (final p in liste.take(limite))
          {
            ..._piece(p.piece, numero: numero(p), delai: p.delai, societe: clients ? p.societe : null),
            'operationId': p.operationId,
            'operation': p.operation,
            'rang': p.rang,
            'operations': p.nbOperations,
            'typeMachine': p.typeMachine,
            'reste': p.reste,
            'partielle': p.partielle,
            'rejetee': p.rejetee,
            // Questions à poser avant un retour arrière (J7).
            if (retour) 'auTravail': await flux.machinesAuTravail(p.piece.id) > 0,
            if (retour) 'matiereStock': await flux.matiereDuStock(p.piece.id),
          },
      ],
      'machines': [
        for (final m in machines)
          if (!m.enPanne && m.ouvriers.isNotEmpty)
            {
              'id': m.machine.id,
              'nom': m.machine.nom,
              'type': m.machine.type,
              'ouvriers': [
                for (final o in m.ouvriers) {'id': o.id, 'nom': o.nom},
              ],
            },
      ],
    };
  }

  /// Tout ce qu'il faut pour préparer la pièce : gamme, brut, matière, commentaires.
  Future<Map<String, Object?>> _preparation(String recherche, bool clients) async {
    final pieces = await _pieces(etape: EtapeCode.ingenieur.name, recherche: recherche, clients: clients);
    final ids = [for (final p in pieces) p.piece.id];
    final textes = <String, List<Map<String, Object?>>>{};
    final gammes = <String, List<Map<String, Object?>>>{};
    if (ids.isNotEmpty) {
      final q = db.select(db.commentaires).join([leftOuterJoin(db.utilisateurs, db.utilisateurs.id.equalsExp(db.commentaires.auteurId))])
        ..where(db.commentaires.supprime.equals(false) & db.commentaires.pieceId.isIn(ids))
        ..orderBy([OrderingTerm.asc(db.commentaires.date)]);
      for (final r in await q.get()) {
        final c = r.readTable(db.commentaires);
        (textes[c.pieceId] ??= []).add({
          'texte': c.texte,
          'auteur': r.readTableOrNull(db.utilisateurs)?.nom,
          'date': c.date.toUtc().toIso8601String(),
        });
      }
      final ops =
          await (db.select(db.operations)
                ..where((o) => o.supprime.equals(false) & o.pieceId.isIn(ids))
                ..orderBy([(o) => OrderingTerm.asc(o.ordre)]))
              .get();
      for (final o in ops) {
        (gammes[o.pieceId] ??= []).add({
          'description': o.description,
          'type': o.typeMachine,
          'minutes': o.minutesEstimees,
          'premiere': o.controlePremiere,
          'controleApres': o.controleApres,
          'nature': o.nature,
          'externe': o.externe,
          'fournisseur': o.fournisseur,
          // Déjà commencée (pièce revenue en arrière) : gardée telle quelle.
          'statut': o.statut,
        });
      }
    }
    final machines = await MachinesRepository(db, historique, horloge: horloge).surveiller().first;
    final natures = NaturesOperation.depuisJson(await ParametresRepository(db, horloge: horloge).lire<Object>(NaturesOperation.cle));
    return {
      'pieces': [
        for (final p in pieces)
          {
            ..._ligne(p, clients),
            'commentaires': textes[p.piece.id] ?? const [],
            'gamme': gammes[p.piece.id] ?? const [],
            'brut': p.piece.brut,
            'matiereId': p.piece.matiereId,
          },
      ],
      'types': {for (final m in machines) m.machine.type}.toList()..sort(),
      'matieres': await _matieres(),
      'natures': NaturesOperation.versJson(natures),
    };
  }

  Future<Map<String, Object?>> _achats(String recherche, bool clients) async {
    final pieces = await _pieces(etape: EtapeCode.achats.name, recherche: recherche, clients: clients);
    final matieres = {for (final m in await db.select(db.matieres).get()) m.id: m.nom};
    final articles = await flux.stock.surveiller().first;
    return {
      'pieces': [
        for (final p in pieces)
          {
            ..._ligne(p, clients),
            'matiere': matieres[p.piece.matiereId],
            'brut': p.piece.brut,
            'article': _articlePropose(p.piece, articles)?.article.id,
          },
      ],
      // Magasin : quantités seulement, jamais de prix.
      'articles': [
        for (final a in articles) {'id': a.article.id, 'libelle': a.libelle, 'disponible': a.disponible, 'unite': a.article.unite},
      ],
      'fournisseurs': await flux.fournisseursConnus(),
    };
  }

  /// L'article proposé : même matière et même diamètre que le brut, et il en reste. Jamais un
  /// autre diamètre proposé tout seul (même règle que sur le PC).
  ArticleStockDetail? _articlePropose(Piece p, List<ArticleStockDetail> articles) {
    if (p.matiereId == null) return null;
    final voulue = DimensionMatiere.duBrut(p.brut);
    return articles
        .where((a) => a.article.matiereId == p.matiereId && a.disponible > 0 && voulue != null && a.dimension == voulue)
        .firstOrNull;
  }

  Future<Map<String, Object?>> _controle(String recherche, bool clients) async {
    final pieces = await _pieces(etape: EtapeCode.controle.name, recherche: recherche, clients: clients);
    return {
      'pieces': [
        for (final p in pieces)
          {
            ..._ligne(p, clients),
            'acceptee': p.piece.quantiteAcceptee,
            'faite': p.piece.quantiteFaite,
            'mode': p.piece.modeControle == 'echantillon' ? 'echantillon' : '100',
          },
      ],
      'motifs': [
        for (final m in await ListesRepository(db, historique).motifs(TypeMotif.rejet)) {'id': m.id, 'libelle': m.libelle, 'code': m.code},
      ],
    };
  }

  Future<Map<String, Object?>> _livraison(String recherche, bool clients) async {
    final groupes = <String, List<PieceALivrer>>{};
    for (final p in await livraisons.surveillerALivrer().first) {
      if (correspond(recherche, [p.piece.numero, p.commandeNumero, p.piece.designation, if (clients) p.societe])) {
        (groupes[p.clientId] ??= []).add(p);
      }
    }
    // Le plus urgent en premier (clients, puis pièces de chaque client), comme les autres écrans.
    int urgence(PieceALivrer a, PieceALivrer b) => a.delai.compareTo(b.delai);
    for (final g in groupes.values) {
      mergeSort(g, compare: urgence);
    }
    final ordre = groupes.entries.toList();
    mergeSort(ordre, compare: (a, b) => urgence(a.value.first, b.value.first));
    return {
      'clients': [
        for (final g in ordre)
          {
            'id': g.key,
            'nom': clients ? g.value.first.societe : null,
            'pieces': [
              for (final p in g.value)
                {
                  ..._piece(p.piece, numero: p.piece.numero ?? p.commandeNumero, delai: p.delai),
                  'pretes': p.piece.quantiteAcceptee - p.piece.quantiteLivree,
                },
            ],
          },
      ],
    };
  }

  // ---------------------------------------------------------------- actions
  /// Dernières demandes déjà faites : si la réponse s'est perdue (Wi-Fi), le téléphone renvoie
  /// la même demande et reçoit le même résultat, sans la faire deux fois.
  final _faites = <String, Future<Map<String, Object?>>>{};
  static const _demandesGardees = 500;

  /// Exécute une action du bureau pour [utilisateurId]. Refusée sans le niveau « Modifier ».
  /// `demande` : identifiant unique donné par le téléphone à chaque appui.
  Future<Map<String, Object?>> agir(
    String action,
    Map<String, dynamic> d, {
    required String utilisateurId,
    required String appareilId,
  }) async {
    final demande = d['demande'];
    // D'un bloc : la pièce ne peut pas bouger entre la vérification et l'action, même si deux
    // collègues appuient en même temps.
    Future<Map<String, Object?>> faire() => db.transaction(() => _agir(action, d, utilisateurId: utilisateurId, appareilId: appareilId));
    if (demande is! String || demande.isEmpty) return faire();
    final cle = '$appareilId/$utilisateurId/$demande';
    final deja = _faites[cle];
    if (deja != null) return deja;
    final f = _faites[cle] = faire();
    if (_faites.length > _demandesGardees) _faites.remove(_faites.keys.first);
    try {
      return await f;
    } catch (_) {
      unawaited(_faites.remove(cle)); // refusée : rien n'a été fait, on peut recommencer
      rethrow;
    }
  }

  Future<Map<String, Object?>> _agir(
    String action,
    Map<String, dynamic> d, {
    required String utilisateurId,
    required String appareilId,
  }) async {
    if (!_raisonnable(d)) throw BureauException.requete;
    final suite = BureauTelephoneSuite._ecranDe(action, d);
    if (suite != null) {
      final (e, voirSuffit) = suite;
      final n = await _niveau(utilisateurId, e);
      if (n == Niveau.cache || (!voirSuffit && n != Niveau.modifier)) throw BureauException.droit;
      return _agirSuite(
        action,
        d,
        droits: await roles.permissionsDe(utilisateurId),
        acteur: Acteur(utilisateurId: utilisateurId, appareilId: appareilId),
      );
    }
    final ecran = switch (action) {
      'affecter' => EcranTelephone.affectation,
      'commenter' || 'preparer' || 'avancer' || 'besoin' => EcranTelephone.preparation,
      'reculer' => EcranTelephone.depuisCode(d['ecran']) ?? (throw BureauException.requete),
      'acheter' => EcranTelephone.achats,
      'controler' => EcranTelephone.controle,
      'livrer' => EcranTelephone.livraison,
      _ => throw BureauException.requete,
    };
    if (await _niveau(utilisateurId, ecran) != Niveau.modifier) throw BureauException.droit;
    final acteur = Acteur(utilisateurId: utilisateurId, appareilId: appareilId);
    T lire<T>(String k) => switch (d[k]) {
      final T v => v,
      _ => throw BureauException.requete,
    };

    // La pièce a pu avancer entre l'affichage et l'appui (au PC, ou sur un autre téléphone).
    Future<void> encoreA(String pieceId, EtapeCode e) async {
      final p = await (db.select(db.pieces)..where((p) => p.id.equals(pieceId))).getSingleOrNull();
      if (p == null || p.supprime || p.statut != 'active' || p.etapeActuelle != e.name) throw const BureauException('deja_fait');
    }

    switch (action) {
      case 'affecter':
        await encoreA(lire('piece'), EtapeCode.fabrication);
        await _existe(db.machines, lire('machine'));
        await _existe(db.utilisateurs, lire('ouvrier'));
        await atelier.affecter(
          pieceId: lire('piece'),
          machineId: lire('machine'),
          ouvrierId: lire('ouvrier'),
          operationId: lire<String?>('operation'),
          quantite: lire<int?>('quantite'),
          acteur: acteur,
        );
      case 'commenter':
        final texte = lire<String>('texte').trim();
        if (texte.isEmpty || texte.length > 2000) throw BureauException.requete;
        await encoreA(lire('piece'), EtapeCode.ingenieur);
        await _commenter(lire('piece'), texte, acteur);
      case 'preparer':
        final id = lire<String>('piece');
        await encoreA(id, EtapeCode.ingenieur);
        // Modifiée au PC ou par un collègue pendant la saisie : ne pas écraser son travail.
        final lu = DateTime.tryParse(lire<String>('lu')) ?? (throw BureauException.requete);
        final m = lire<bool>('quandMeme') ? null : await historique.modifieeDepuis(pieceIds: [id], depuis: lu, moi: acteur);
        if (m != null) throw const BureauException('modifiee');
        if (lire<String?>('matiere') case final m?) await _existe(db.matieres, m);
        final ops = [
          for (final o in lire<List<dynamic>>('operations'))
            if (o is Map<String, dynamic>) o else throw BureauException.requete,
        ];
        if (ops.length > 50) throw BureauException.requete;
        T champ<T>(Map<String, dynamic> o, String k) => o[k] is T ? o[k] as T : throw BureauException.requete;
        await flux.definirPreparation(
          id,
          operations: [for (final o in ops) (description: champ<String>(o, 'description'), typeMachine: champ<String?>(o, 'type'))],
          minutesEstimees: [for (final o in ops) champ<num?>(o, 'minutes')?.toDouble()],
          options: [
            for (final o in ops)
              OptionsOperation(
                controlePremiere: champ(o, 'premiere'),
                controleApres: champ(o, 'controleApres'),
                nature: champ(o, 'nature'),
                externe: champ(o, 'externe'),
                fournisseur: champ<String?>(o, 'fournisseur'),
              ),
          ],
          brut: lire<String?>('brut'),
          matiereId: lire<String?>('matiere'),
          acteur: acteur,
        );
      case 'avancer':
        await encoreA(lire('piece'), EtapeCode.ingenieur);
        await flux.avancer(lire('piece'), acteur: acteur);
      case 'besoin':
        await encoreA(lire('piece'), EtapeCode.ingenieur);
        await achats.creerBesoin(
          pieceId: lire('piece'),
          nature: lire<bool>('matiere') ? 'matiere' : 'outillage',
          designation: lire('designation'),
          quantite: lire<num>('quantite').toDouble(),
          unite: lire('unite'),
          acteur: acteur,
        );
      case 'reculer':
        final etape = _etapeDe(ecran);
        if (etape == null || !(await roles.permissionsDe(utilisateurId)).peutReculer(etape)) throw BureauException.droit;
        await encoreA(lire('piece'), etape);
        await flux.reculer(
          lire('piece'),
          motifId: lire<String?>('motif'),
          motifTexte: lire<String?>('texte'),
          forcer: lire('forcer'),
          matiereRendue: lire('matiereRendue'),
          acteur: acteur,
        );
      case 'acheter':
        await encoreA(lire('piece'), EtapeCode.achats);
        await flux.confirmerAchat(
          lire('piece'),
          quantite: lire<num>('quantite').toDouble(),
          // Absents : téléphone pas encore à jour (achat seulement).
          quantiteStock: lire<num?>('quantiteStock')?.toDouble() ?? 0,
          articleStockId: lire<String?>('article'),
          unite: lire('unite'),
          fournisseur: lire<String?>('fournisseur'),
          acteur: acteur,
        );
      case 'controler':
        await encoreA(lire('piece'), EtapeCode.controle);
        await flux.enregistrerControle(
          lire('piece'),
          quantiteControlee: lire('controlee'),
          quantiteRejetee: lire('rejetee'),
          motifId: lire<String?>('motif'),
          motifTexte: lire<String?>('texte'),
          mode: lire('mode'),
          rebut: lire('rebut'),
          refaire: lire('refaire'),
          photoDefaut: lire<String?>('photo'),
          acteur: acteur,
        );
      case 'livrer':
        final droits = await roles.permissionsDe(utilisateurId);
        final client = lire<String>('client');
        final quantites = {
          for (final MapEntry(:key, :value) in lire<Map<String, dynamic>>('quantites').entries)
            key: value is num ? value.toInt() : throw BureauException.requete,
        };
        // Un BL = un client : chaque pièce doit être prête, et à lui.
        final siennes = {
          for (final p in await livraisons.surveillerALivrer().first)
            if (p.clientId == client) p.piece.id,
        };
        if (!siennes.containsAll(quantites.keys)) throw const BureauException('deja_fait');
        final numero = await livraisons.creerBl(
          clientId: client,
          quantites: quantites,
          recuPar: lire<String?>('recuPar'),
          surServeur: true,
          sansPrixAutorise: droits.a(Droit.livrerSansPrix),
          acteur: acteur,
        );
        return {'numero': numero};
    }
    return const {};
  }

  /// Supprimé entre l'affichage et l'appui, ou inconnu : refus clair, pas une erreur du Serveur.
  Future<void> _existe<T extends Table, R>(TableInfo<T, R> table, String id) async {
    final r = await db
        .customSelect('SELECT 1 FROM "${table.actualTableName}" WHERE id = ?1 AND supprime = 0', variables: [Variable(id)])
        .get();
    if (r.isEmpty) throw const BureauException('deja_fait');
  }

  /// Un nombre infini ou énorme (faute de frappe) fausserait les totaux pour toujours.
  static bool _raisonnable(Object? v) => switch (v) {
    final num n => n.isFinite && n.abs() <= montantMax,
    final List<dynamic> l => l.every(_raisonnable),
    final Map<dynamic, dynamic> m => m.entries.every(
      (e) => _raisonnable(e.value) && !('${e.key}'.startsWith('quantite') && e.value is num && (e.value as num).abs() > quantiteMax),
    ),
    _ => true,
  };

  Future<void> _commenter(String pieceId, String texte, Acteur acteur) => db.transaction(() async {
    final now = horloge.maintenant();
    await db
        .into(db.commentaires)
        .insert(
          CommentairesCompanion.insert(
            pieceId: pieceId,
            auteurId: acteur.utilisateurId!,
            texte: texte,
            date: now,
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await historique.journaliser(
      acteur: acteur,
      entite: 'piece',
      entiteId: pieceId,
      pieceId: pieceId,
      action: 'commentaire',
      details: {'texte': texte},
    );
  });

  /// Photo prise avec le téléphone, jointe à la pièce (Préparation ou défaut au Contrôle).
  /// Rend l'identifiant du fichier. Une photo seulement : ni plan, ni fichier CAO.
  Future<String> photo(
    EcranTelephone ecran,
    String pieceId,
    String nom,
    Uint8List contenu, {
    required String utilisateurId,
    required String appareilId,

    /// Photo du dessin : devient le plan de la pièce (Préparation seulement).
    bool plan = false,
  }) async {
    if (plan && ecran != EcranTelephone.preparation) throw BureauException.requete;
    if (ecran != EcranTelephone.preparation && ecran != EcranTelephone.controle) throw BureauException.requete;
    if (PlansRepository.typeDe(nom) != 'image') throw BureauException.requete;
    if (await _niveau(utilisateurId, ecran) != Niveau.modifier) throw BureauException.droit;
    final p = await plans.ajouter(
      pieceId: pieceId,
      nomFichier: nom,
      contenu: contenu,
      joint: !plan,
      acteur: Acteur(utilisateurId: utilisateurId, appareilId: appareilId),
    );
    return p.id;
  }
}
