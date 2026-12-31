import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show mergeSort;
import 'package:drift/drift.dart';

import '../core/util/delais.dart';
import '../core/util/horloge.dart';
import '../core/util/texte.dart';
import '../data/db/database.dart';
import '../data/repositories/atelier_repository.dart';
import '../data/repositories/flux_repository.dart';
import '../data/repositories/historique_repository.dart';
import '../data/repositories/listes_repository.dart';
import '../data/repositories/livraisons_repository.dart';
import '../data/repositories/machines_repository.dart';
import '../data/repositories/plans_repository.dart';
import '../data/repositories/roles_repository.dart';
import '../data/repositories/suivi_repository.dart';
import '../data/repositories/utilisateurs_repository.dart';
import '../domain/services/auth_service.dart';
import '../domain/acces.dart';
import '../domain/etapes.dart';
import '../domain/permissions.dart';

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
/// client masqué ne quitte pas le PC, un prix n'est jamais envoyé, un téléphone perdu ne
/// contient rien de plus. Les actions passent par les mêmes règles que sur le PC.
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
    return {
      'niveau': niveau.name,
      ...switch (e) {
        EcranTelephone.suivi => await _suivi(recherche, clients),
        EcranTelephone.affectation => await _affectation(recherche, clients),
        EcranTelephone.preparation => await _etape(EtapeCode.ingenieur, recherche, clients, commentaires: true),
        EcranTelephone.achats => await _achats(recherche, clients),
        EcranTelephone.controle => await _controle(recherche, clients),
        EcranTelephone.livraison => await _livraison(recherche, clients),
      },
    };
  }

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

  Future<Map<String, Object?>> _affectation(String recherche, bool clients) async {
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

  Future<Map<String, Object?>> _etape(EtapeCode e, String recherche, bool clients, {bool commentaires = false}) async {
    final pieces = await _pieces(etape: e.name, recherche: recherche, clients: clients);
    final textes = <String, List<Map<String, Object?>>>{};
    if (commentaires && pieces.isNotEmpty) {
      final q = db.select(db.commentaires).join([leftOuterJoin(db.utilisateurs, db.utilisateurs.id.equalsExp(db.commentaires.auteurId))])
        ..where(db.commentaires.supprime.equals(false) & db.commentaires.pieceId.isIn([for (final p in pieces) p.piece.id]))
        ..orderBy([OrderingTerm.asc(db.commentaires.date)]);
      for (final r in await q.get()) {
        final c = r.readTable(db.commentaires);
        (textes[c.pieceId] ??= []).add({
          'texte': c.texte,
          'auteur': r.readTableOrNull(db.utilisateurs)?.nom,
          'date': c.date.toUtc().toIso8601String(),
        });
      }
    }
    return {
      'pieces': [
        for (final p in pieces) {..._ligne(p, clients), if (commentaires) 'commentaires': textes[p.piece.id] ?? const []},
      ],
    };
  }

  Future<Map<String, Object?>> _achats(String recherche, bool clients) async {
    final pieces = await _pieces(etape: EtapeCode.achats.name, recherche: recherche, clients: clients);
    final matieres = {for (final m in await db.select(db.matieres).get()) m.id: m.nom};
    return {
      'pieces': [
        for (final p in pieces) {..._ligne(p, clients), 'matiere': matieres[p.piece.matiereId], 'brut': p.piece.brut},
      ],
      'fournisseurs': await flux.fournisseursConnus(),
    };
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
    if (demande is! String || demande.isEmpty) return _agir(action, d, utilisateurId: utilisateurId, appareilId: appareilId);
    final cle = '$appareilId/$utilisateurId/$demande';
    final deja = _faites[cle];
    if (deja != null) return deja;
    final f = _faites[cle] = _agir(action, d, utilisateurId: utilisateurId, appareilId: appareilId);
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
    final ecran = switch (action) {
      'affecter' => EcranTelephone.affectation,
      'commenter' => EcranTelephone.preparation,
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
      case 'acheter':
        await encoreA(lire('piece'), EtapeCode.achats);
        await flux.confirmerAchat(
          lire('piece'),
          quantite: lire<num>('quantite').toDouble(),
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
        final quantites = {for (final e in lire<Map<String, dynamic>>('quantites').entries) e.key: (e.value as num).toInt()};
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
  }) async {
    if (ecran != EcranTelephone.preparation && ecran != EcranTelephone.controle) throw BureauException.requete;
    if (PlansRepository.typeDe(nom) != 'image') throw BureauException.requete;
    if (await _niveau(utilisateurId, ecran) != Niveau.modifier) throw BureauException.droit;
    final p = await plans.ajouter(
      pieceId: pieceId,
      nomFichier: nom,
      contenu: contenu,
      joint: true,
      acteur: Acteur(utilisateurId: utilisateurId, appareilId: appareilId),
    );
    return p.id;
  }
}
