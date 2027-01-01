import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:shelf/shelf.dart';
import 'package:uuid/uuid.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

import '../core/config/app_config.dart';
import '../core/diagnostic/journal_erreurs.dart';
import '../core/util/horloge.dart';
import '../data/db/database.dart';
import '../data/repositories/appareils_repository.dart';
import '../data/repositories/parametres_repository.dart';
import '../data/repositories/flux_repository.dart';
import '../data/repositories/plans_repository.dart';
import '../domain/acces.dart';
import 'appairage.dart';
import '../domain/services/auth_service.dart';
import 'bureau_telephone.dart';
import 'envoi.dart';
import 'erreurs_metier.dart';
import 'protocole.dart';

/// Serveur HTTP local du PC « Serveur » (réseau de l'atelier, sans internet).
class ServeurLocal {
  ServeurLocal({
    required this.db,
    required this.appareils,
    required this.parametres,
    required this.appairage,
    required this.appareilServeurId,
    required this.versionApp,
    this.dossierPlans,
    Horloge? horloge,
  }) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final AppareilsRepository appareils;
  final ParametresRepository parametres;
  final GestionAppairage appairage;
  final String appareilServeurId;
  final String versionApp;
  final Horloge horloge;

  /// Dossier des fichiers de plans (servis aux appareils appairés).
  final Directory? dossierPlans;

  HttpServer? _http;
  bool get demarre => _http != null;
  int? get port => _http?.port;

  Handler get handler {
    final r = Router()
      ..get(Protocole.info, _info)
      ..post(Protocole.appairage, _appairer)
      ..get(Protocole.tirer, _tirer)
      ..post(Protocole.pousser, _pousser)
      ..get('${Protocole.plans}/<id>', _plan)
      ..post('${Protocole.bureau}/session', _bureauSession)
      ..get('${Protocole.bureau}/<ecran>', _bureauVue)
      ..post('${Protocole.bureau}/action/<action>', _bureauAction)
      ..post('${Protocole.bureau}/photo/<ecran>/<piece>', _bureauPhoto);
    return const Pipeline().addMiddleware(_erreurs()).addHandler(r.call);
  }

  Future<void> demarrer({int port = AppConfig.portServeur, InternetAddress? adresse}) async {
    if (_http != null) return;
    _http = await io.serve(handler, adresse ?? InternetAddress.anyIPv4, port, shared: false);
  }

  Future<void> arreter() async {
    await _http?.close(force: true);
    _http = null;
  }

  /// Adresses IPv4 de ce PC sur le réseau local (affichées pour configurer les appareils).
  /// Adresse d'un réseau privé à distance (NetBird, Tailscale : plage 100.64.0.0/10).
  static bool estAdresseDistante(String ip) {
    final p = ip.split('.');
    if (p.length != 4 || p[0] != '100') return false;
    final b = int.tryParse(p[1]) ?? 0;
    return b >= 64 && b <= 127;
  }

  static Future<List<String>> adressesLocales() async {
    final ifs = await NetworkInterface.list(type: InternetAddressType.IPv4, includeLoopback: false);
    return [
      for (final i in ifs)
        for (final a in i.addresses)
          if (estAdresseUtile(a.address)) a.address,
    ];
  }

  /// Écarte 169.254.x.x : adresse automatique d'une carte sans réseau (câble débranché), injoignable.
  static bool estAdresseUtile(String ip) => !ip.startsWith('169.254.');

  // ------------------------------------------------------------------ routes
  Future<Response> _info(Request req) async => _json({
    'produit': AppConfig.nomProduit,
    'nomAtelier': await parametres.lire<String>('nom_atelier') ?? '',
    'versionProtocole': AppConfig.versionProtocole,
    'versionSchema': db.schemaVersion,
    'versionApp': versionApp,
    'serveurId': appareilServeurId,
    'heure': horloge.maintenant().toIso8601String(),
  });

  Future<Response> _appairer(Request req) async {
    final Map<String, dynamic> corps;
    try {
      corps = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    } catch (_) {
      return _erreur(400, Protocole.erreurRequete);
    }
    final code = corps['code'] as String?;
    final appareilId = corps['appareilId'] as String?;
    final type = corps['type'] as String?;
    final nom = (corps['nom'] as String?)?.trim();
    if (code == null || appareilId == null || type == null || nom == null || nom.isEmpty) {
      return _erreur(400, Protocole.erreurRequete);
    }
    if (!const {'telephone', 'poste_client'}.contains(type)) return _erreur(400, Protocole.erreurRequete);
    if (corps['versionProtocole'] != AppConfig.versionProtocole || corps['versionSchema'] != db.schemaVersion) {
      return _erreur(409, Protocole.erreurVersion);
    }
    if (!appairage.consommer(code)) return _erreur(403, Protocole.erreurCodeInvalide);
    final jeton = await appareils.appairer(appareilId: appareilId, type: type, nom: nom, version: corps['versionApp'] as String?);
    return _json({'jeton': jeton, 'serveurId': appareilServeurId});
  }

  Future<Response> _tirer(Request req) async {
    final appareil = await _authentifier(req);
    if (appareil == null) return _erreur(401, Protocole.erreurNonAutorise);
    final depuis = int.tryParse(req.url.queryParameters['depuis'] ?? '0') ?? 0;
    final telephone = appareil.type == 'telephone';
    final page = await _lecteur.pageJson(
      depuis: depuis,
      tables: telephone ? tablesReferenceTelephone : tablesSynchronisees,
      limite: AppConfig.tailleLotTirage,
      // Le téléphone ne reçoit jamais les hash de mots de passe PC.
      masquer: telephone
          ? const {
              'utilisateur': {'mot_de_passe_hash', 'identifiant'},
              'piece': {'prix_final'},
            }
          : const {},
      filtres: telephone ? filtresTelephone(horloge.maintenant().subtract(AppConfig.historiqueTelephone)) : const {},
    );
    if (telephone && (page.tables['utilisateur_machine'] != null || page.tables['utilisateur'] != null)) {
      // Tables minuscules : décodées, corrigées, réencodées.
      final utilisateurs = page.tables['utilisateur'] == null
          ? <Map<String, Object?>>[]
          : [for (final u in jsonDecode(page.tables['utilisateur']!) as List) Map<String, Object?>.from(u as Map)];
      if (page.tables['utilisateur_machine'] != null) {
        // Habilitation ajoutée / retirée : la ligne de l'ouvrier repart avec (ou sans) son PIN.
        final ids = {for (final l in jsonDecode(page.tables['utilisateur_machine']!) as List) (l as Map)['utilisateur_id'] as String};
        final deja = {for (final u in utilisateurs) u['id']};
        final manquants = ids.where((i) => !deja.contains(i)).toList();
        if (manquants.isNotEmpty) {
          final rows = await db
              .customSelect(
                'SELECT * FROM utilisateur WHERE id IN (${List.filled(manquants.length, '?').join(', ')})',
                variables: [for (final i in manquants) Variable.withString(i)],
              )
              .get();
          utilisateurs.addAll([
            for (final r in rows) {...r.data}..removeWhere((k, _) => k == 'mot_de_passe_hash' || k == 'identifiant'),
          ]);
        }
      }
      if (utilisateurs.isNotEmpty) {
        // R9 — un téléphone ne reçoit le PIN que des ouvriers (habilités sur une machine) :
        // un téléphone volé ne donne pas le PIN du responsable.
        final ouvriers = {
          for (final r in await db.customSelect('SELECT DISTINCT utilisateur_id AS u FROM utilisateur_machine WHERE supprime = 0').get())
            r.read<String>('u'),
        };
        for (final u in utilisateurs) {
          if (!ouvriers.contains(u['id'])) u['pin_hash'] = null;
        }
        page.tables['utilisateur'] = jsonEncode(utilisateurs);
      }
    }
    await appareils.noterSynchro(appareil.id, version: req.headers['x-version-app']);
    // R1 — l'appareil connaît une rev plus haute que la nôtre : la base a été restaurée.
    final courante = int.tryParse(await db.lireEtat('rev_courante') ?? '0') ?? 0;
    return Response(
      200,
      body: page.corps({
        'heureServeur': horloge.maintenant().toIso8601String(),
        'epoque': await db.epoque(),
        'reinitialiser': depuis > courante,
        'versionSchema': db.schemaVersion,
      }),
      headers: {HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8'},
    );
  }

  late final _lecteur = LecteurRevisions(db);

  Future<Response> _pousser(Request req) async {
    final appareil = await _authentifier(req);
    if (appareil == null) return _erreur(401, Protocole.erreurNonAutorise);
    final List<LigneEnvoyee> lignes;
    final bool renvoi;
    try {
      final corps = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      lignes = [for (final l in corps['lignes'] as List) LigneEnvoyee.fromJson(Map<String, dynamic>.from(l as Map))];
      renvoi = corps['restauration'] == true;
    } catch (_) {
      return _erreur(400, Protocole.erreurRequete);
    }
    if (lignes.length > AppConfig.tailleLotSynchronisation) return _erreur(400, Protocole.erreurRequete);
    // R1 — lignes rendues après une restauration : acceptées seulement peu après celle-ci.
    final depuisEpoque = DateTime.tryParse(await db.lireEtat('epoque_depuis') ?? '');
    final restauration =
        renvoi && depuisEpoque != null && horloge.maintenant().difference(depuisEpoque) < AppConfig.dureeRenvoiRestauration;
    final r = await _recepteur.appliquer(lignes, appareilId: appareil.id, typeAppareil: appareil.type, restauration: restauration);
    await appareils.noterSynchro(appareil.id, version: req.headers['x-version-app']);
    return _json(r.toJson());
  }

  late final _recepteur = RecepteurEnvois(db, horloge: horloge);

  Future<Response> _plan(Request req, String id) async {
    final appareil = await _authentifier(req);
    if (appareil == null) return _erreur(401, Protocole.erreurNonAutorise);
    final plan = await (db.select(db.plans)..where((p) => p.id.equals(id) & p.supprime.equals(false))).getSingleOrNull();
    final dossier = dossierPlans;
    // Le nom vient de la base : jamais de chemin fourni par l'appareil.
    if (plan == null || dossier == null || plan.fichier.contains('/') || plan.fichier.contains('\\')) {
      return _erreur(404, Protocole.erreurIntrouvable);
    }
    final f = File('${dossier.path}${Platform.pathSeparator}${plan.fichier}');
    if (!await f.exists()) return _erreur(404, Protocole.erreurIntrouvable);
    return Response.ok(
      f.openRead(),
      headers: {
        HttpHeaders.contentTypeHeader: plan.typeFichier == 'pdf' ? 'application/pdf' : 'application/octet-stream',
        HttpHeaders.contentLengthHeader: '${await f.length()}',
      },
    );
  }

  // ------------------------------------------------------------------ bureau sur téléphone
  late final _bureau = BureauTelephone(db, dossierPlans: dossierPlans, horloge: horloge);

  /// Sessions ouvertes sur téléphone avec un PIN vérifié ICI (le PIN d'un compte du bureau ne
  /// quitte jamais le Serveur, règle R9). En mémoire : perdues à l'arrêt du PC, le téléphone
  /// en rouvre une tout seul.
  final _sessions = <String, _SessionBureau>{};

  /// Ouvre une session du bureau : PIN vérifié par le Serveur, verrouillage après 5 échecs.
  Future<Response> _bureauSession(Request req) async {
    final appareil = await _authentifier(req);
    if (appareil == null) return _erreur(401, Protocole.erreurNonAutorise);
    if (appareil.type != 'telephone') return _erreur(403, BureauException.droit.code);
    final Object? corps;
    try {
      corps = jsonDecode(await req.readAsString());
    } on FormatException {
      return _erreur(400, Protocole.erreurRequete);
    }
    if (corps is! Map || corps['utilisateur'] is! String || corps['pin'] is! String) return _erreur(400, Protocole.erreurRequete);
    final id = corps['utilisateur'] as String;
    final u = await (db.select(db.utilisateurs)..where((x) => x.id.equals(id))).getSingleOrNull();
    if (u != null && u.actif && !u.supprime && u.pinHash == null) return _json({'etat': 'sans_pin'});
    final r = await _bureau.auth.connexionPin(id, corps['pin'] as String, appareilId: appareil.id);
    switch (r) {
      case ConnexionReussie(:final session):
        final now = horloge.maintenant();
        _sessions.removeWhere((_, s) => !s.expire.isAfter(now));
        final jeton = const Uuid().v4() + const Uuid().v4();
        _sessions[jeton] = _SessionBureau(id, appareil.id, session.utilisateur.pinHash, now.add(_dureeSession));
        return _json({'etat': 'ok', 'jeton': jeton});
      case ConnexionRefusee(:final essaisRestants):
        return _json({'etat': 'refuse', 'restants': essaisRestants});
      case CompteVerrouille(:final minutesRestantes):
        return _json({'etat': 'verrouille', 'minutes': minutesRestantes});
      case CompteArchive():
        return _json({'etat': 'archive'});
    }
  }

  static const _dureeSession = Duration(hours: 12);

  /// Appareil appairé + session ouverte ; les droits de la personne sont relus à chaque fois.
  Future<Response> _avecPersonne(Request req, Future<Map<String, Object?>> Function(String utilisateurId, String appareilId) f) async {
    final appareil = await _authentifier(req);
    if (appareil == null) return _erreur(401, Protocole.erreurNonAutorise);
    final jeton = req.headers[Protocole.enteteSession];
    final s = jeton == null ? null : _sessions[jeton];
    final now = horloge.maintenant();
    final u = s == null ? null : await (db.select(db.utilisateurs)..where((x) => x.id.equals(s.utilisateurId))).getSingleOrNull();
    // PIN changé ou compte désactivé : la session ne vaut plus rien.
    if (s == null || s.appareilId != appareil.id || !s.expire.isAfter(now) || u == null || !u.actif || u.pinHash != s.pinHash) {
      _sessions.remove(jeton);
      return _erreur(403, Protocole.erreurSession);
    }
    s.expire = now.add(_dureeSession);
    try {
      return _json(await f(s.utilisateurId, appareil.id));
    } on BureauException catch (e) {
      return _erreur(e.code == BureauException.droit.code ? 403 : 409, e.code);
    } on FluxException catch (e) {
      return _erreur(409, '${Protocole.prefixeFlux}${e.erreur.name}');
    } on PlanException catch (e) {
      return _erreur(409, '${Protocole.prefixePlan}${e.erreur.name}');
    } on Exception catch (e) {
      final code = codeErreurMetier(e);
      if (code == null) rethrow;
      return _erreur(409, code);
    }
  }

  Future<Response> _bureauVue(Request req, String ecran) => _avecPersonne(req, (id, _) {
    if (ecran == Protocole.bureauAccueil) return _bureau.accueil(id);
    final e = EcranTelephone.depuisCode(ecran);
    if (e == null) throw BureauException.requete;
    return _bureau.vue(e, id, recherche: req.url.queryParameters['q'] ?? '');
  });

  Future<Response> _bureauAction(Request req, String action) => _avecPersonne(req, (id, appareil) async {
    final Object? corps;
    try {
      corps = jsonDecode(await req.readAsString());
    } on FormatException {
      throw BureauException.requete;
    }
    if (corps is! Map<String, dynamic>) throw BureauException.requete;
    return _bureau.agir(action, corps, utilisateurId: id, appareilId: appareil);
  });

  Future<Response> _bureauPhoto(Request req, String ecran, String piece) => _avecPersonne(req, (id, appareil) async {
    final e = EcranTelephone.depuisCode(ecran);
    if (e == null || (req.contentLength ?? 0) > PlansRepository.tailleMax) throw BureauException.requete;
    final octets = BytesBuilder(copy: false);
    await for (final bloc in req.read()) {
      octets.add(bloc);
      if (octets.length > PlansRepository.tailleMax) throw BureauException.requete;
    }
    final nom = Uri.decodeComponent(req.headers[Protocole.enteteNomFichier] ?? 'photo.jpg');
    return {
      'id': await _bureau.photo(
        e,
        piece,
        nom,
        octets.takeBytes(),
        utilisateurId: id,
        appareilId: appareil,
        plan: req.url.queryParameters['plan'] == '1',
      ),
    };
  });

  Future<Appareil?> _authentifier(Request req) async {
    final id = req.headers[Protocole.enteteAppareil];
    final auth = req.headers[HttpHeaders.authorizationHeader];
    if (id == null || auth == null || !auth.startsWith('Bearer ')) return null;
    return appareils.authentifier(id, auth.substring(7));
  }

  Middleware _erreurs() =>
      (inner) => (req) async {
        try {
          return await inner(req);
        } catch (e, pile) {
          journalErreurs.noter('serveur', e, pile);
          return _erreur(500, 'erreur_serveur');
        }
      };

  static Response _json(Object body, {int status = 200}) =>
      Response(status, body: jsonEncode(body), headers: {HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8'});

  static Response _erreur(int status, String code) => _json({'erreur': code}, status: status);
}

/// Une page de synchronisation : lignes dont rev ∈ ]depuis, jusqua].
class PageRevisions {
  const PageRevisions({required this.jusqua, required this.complet, required this.tables});
  final int jusqua;
  final bool complet;
  final Map<String, List<Map<String, Object?>>> tables;

  int get nombreLignes => tables.values.fold(0, (a, l) => a + l.length);

  Map<String, Object?> toJson() => {'jusqua': jusqua, 'complet': complet, 'tables': tables};

  factory PageRevisions.fromJson(Map<String, dynamic> j) => PageRevisions(
    jusqua: j['jusqua'] as int,
    complet: j['complet'] as bool,
    tables: {
      for (final e in (j['tables'] as Map<String, dynamic>).entries)
        e.key: [for (final r in e.value as List) Map<String, Object?>.from(r as Map)],
    },
  );
}

/// Page déjà sérialisée : le JSON de chaque table est fabriqué par SQLite (json_object),
/// dans l'isolate de la base. L'isolate de l'écran ne fait que coller des chaînes :
/// pas de conversion ligne par ligne (≈ 50 µs par ligne avant, soit 1 min 30 pour la
/// 1ère synchro d'un poste sur un an de travail).
class PageRevisionsJson {
  const PageRevisionsJson({required this.jusqua, required this.complet, required this.tables});
  final int jusqua;
  final bool complet;

  /// Table → tableau JSON des lignes (texte), tables vides absentes.
  final Map<String, String> tables;

  /// Corps `{"jusqua":…,"complet":…,"tables":{…}}` + [extra] (déjà encodé, sans accolades).
  String corps(Map<String, Object?> extra) {
    final b = StringBuffer('{"jusqua":$jusqua,"complet":$complet,"tables":{');
    var premier = true;
    for (final e in tables.entries) {
      if (!premier) b.write(',');
      premier = false;
      b
        ..write(jsonEncode(e.key))
        ..write(':')
        ..write(e.value);
    }
    b.write('}');
    for (final e in extra.entries) {
      b
        ..write(',')
        ..write(jsonEncode(e.key))
        ..write(':')
        ..write(jsonEncode(e.value));
    }
    b.write('}');
    return b.toString();
  }

  PageRevisions decoder() => PageRevisions(
    jusqua: jusqua,
    complet: complet,
    tables: {
      for (final e in tables.entries) e.key: [for (final r in jsonDecode(e.value) as List) Map<String, Object?>.from(r as Map)],
    },
  );
}

/// Lit les lignes modifiées par ordre de révision, table par table.
///
/// Chaque ligne a une rev UNIQUE (compteur global). Si une table dépasse la
/// limite, on coupe à la plus petite « dernière rev » des tables tronquées :
/// aucune ligne ne peut être sautée, et la page suivante reprend exactement là.
class LecteurRevisions {
  LecteurRevisions(this.db);
  final AppDatabase db;
  final _colonnes = <String, List<String>>{};

  Future<PageRevisions> page({
    required int depuis,
    required List<String> tables,
    required int limite,
    Map<String, Set<String>> masquer = const {},
    Map<String, String> filtres = const {},
  }) async => (await pageJson(depuis: depuis, tables: tables, limite: limite, masquer: masquer, filtres: filtres)).decoder();

  Future<List<String>> _colonnesDe(String t) async =>
      _colonnes[t] ??= [for (final r in await db.customSelect('PRAGMA table_info($t)').get()) r.read<String>('name')];

  Future<PageRevisionsJson> pageJson({
    required int depuis,
    required List<String> tables,
    required int limite,
    Map<String, Set<String>> masquer = const {},

    /// Condition SQL supplémentaire par table (J4 : le téléphone ne reçoit pas l'archive).
    Map<String, String> filtres = const {},
  }) async {
    for (final t in tables) {
      await _colonnesDe(t);
    }
    return db.transaction(() async {
      final courante = int.tryParse(await db.lireEtat('rev_courante') ?? '0') ?? 0;
      String ou(String t) => 'rev > ?1 AND rev <= ?2${filtres[t] == null ? '' : ' AND (${filtres[t]})'}';
      // 1er passage (index seul) : quelles tables dépassent la limite, et où couper.
      var coupure = courante;
      var complet = true;
      final presentes = <String>[];
      for (final t in tables) {
        final r = await db
            .customSelect(
              'SELECT COUNT(*) AS n, MAX(rev) AS m FROM (SELECT rev FROM $t WHERE ${ou(t)} ORDER BY rev LIMIT ?3)',
              variables: [Variable.withInt(depuis), Variable.withInt(courante), Variable.withInt(limite)],
            )
            .getSingle();
        final n = r.read<int>('n');
        if (n == 0) continue;
        presentes.add(t);
        if (n == limite) {
          complet = false;
          final derniere = r.read<int>('m');
          if (derniere < coupure) coupure = derniere;
        }
      }
      // 2e passage : le JSON des lignes jusqu'à la coupure, fabriqué par SQLite.
      final json = <String, String>{};
      for (final t in presentes) {
        final cols = _colonnes[t]!.where((c) => !(masquer[t]?.contains(c) ?? false)).toList();
        // SQLite limite une fonction à 127 arguments (2 par colonne) : une table de plus de
        // 63 colonnes doit être découpée autrement (json_patch effacerait les valeurs nulles).
        if (cols.length > 63) throw StateError('Table $t : trop de colonnes pour json_object');
        final objet = 'json_object(${cols.map((c) => "'$c', \"$c\"").join(', ')})';
        final r = await db
            .customSelect(
              'SELECT COUNT(*) AS n, json_group_array(json(o)) AS j FROM '
              '(SELECT $objet AS o FROM $t WHERE ${ou(t)} ORDER BY rev LIMIT ?3)',
              variables: [Variable.withInt(depuis), Variable.withInt(coupure), Variable.withInt(limite)],
            )
            .getSingle();
        if (r.read<int>('n') > 0) json[t] = r.read<String>('j');
      }
      return PageRevisionsJson(jusqua: coupure, complet: complet, tables: json);
    });
  }
}

/// J4 — un téléphone n'a besoin que du travail en cours : les pièces archivées depuis
/// plus de [AppConfig.historiqueTelephone] (et tout ce qui en dépend) ne lui sont pas
/// envoyées. Une ligne modifiée depuis repart normalement (sa date est récente).
Map<String, String> filtresTelephone(DateTime avant) {
  final d = "julianday('${avant.toUtc().toIso8601String()}')";
  // Pièces sorties de l'atelier (Tarification et après) sans changement depuis 30 jours.
  final anciennes =
      "SELECT id FROM piece WHERE etape_actuelle IN ('tarification','livraison','paiement','archive') AND julianday(updated_at) < $d";
  final ops = 'SELECT id FROM operation WHERE piece_id IN ($anciennes)';
  final affs = 'SELECT id FROM affectation WHERE operation_id IN ($ops)';
  return {
    'commande':
        "julianday(updated_at) >= $d OR EXISTS (SELECT 1 FROM piece p WHERE p.commande_id = commande.id AND p.id NOT IN ($anciennes)) "
        'OR NOT EXISTS (SELECT 1 FROM piece p WHERE p.commande_id = commande.id)',
    'piece': 'id NOT IN ($anciennes)',
    'plan': 'piece_id IS NULL OR piece_id NOT IN ($anciennes)',
    // Une ligne changée récemment part toujours : un FIN corrigé sur une vieille pièce doit arriver partout.
    'operation': "julianday(updated_at) >= $d OR piece_id NOT IN ($anciennes)",
    'affectation': "julianday(updated_at) >= $d OR operation_id NOT IN ($ops)",
    'pointage': "julianday(updated_at) >= $d OR affectation_id NOT IN ($affs)",
    'transfert_operation': "julianday(updated_at) >= $d OR affectation_id NOT IN ($affs)",
    'notification': "julianday(date) >= $d",
  };
}

class _SessionBureau {
  _SessionBureau(this.utilisateurId, this.appareilId, this.pinHash, this.expire);
  final String utilisateurId, appareilId;
  final String? pinHash;
  DateTime expire;
}
