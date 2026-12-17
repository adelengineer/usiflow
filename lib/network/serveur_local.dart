import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

import '../core/config/app_config.dart';
import '../core/util/horloge.dart';
import '../data/db/database.dart';
import '../data/repositories/appareils_repository.dart';
import '../data/repositories/parametres_repository.dart';
import 'appairage.dart';
import 'envoi.dart';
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
      ..get('${Protocole.plans}/<id>', _plan);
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
    final page = await LecteurRevisions(db).page(
      depuis: depuis,
      tables: telephone ? tablesReferenceTelephone : tablesSynchronisees,
      limite: AppConfig.tailleLotSynchronisation,
      // Le téléphone ne reçoit jamais les hash de mots de passe PC.
      masquer: telephone
          ? const {
              'utilisateur': {'mot_de_passe_hash', 'identifiant'},
              'piece': {'prix_final'},
            }
          : const {},
      filtres: telephone ? filtresTelephone(horloge.maintenant().subtract(AppConfig.historiqueTelephone)) : const {},
    );
    if (telephone && page.tables['utilisateur_machine'] != null) {
      // Habilitation ajoutée / retirée : la ligne de l'ouvrier repart avec (ou sans) son PIN.
      final ids = {for (final l in page.tables['utilisateur_machine']!) l['utilisateur_id'] as String};
      final deja = {for (final u in page.tables['utilisateur'] ?? const <Map<String, Object?>>[]) u['id']};
      final manquants = ids.where((i) => !deja.contains(i)).toList();
      if (manquants.isNotEmpty) {
        final rows = await db
            .customSelect(
              'SELECT * FROM utilisateur WHERE id IN (${List.filled(manquants.length, '?').join(', ')})',
              variables: [for (final i in manquants) Variable.withString(i)],
            )
            .get();
        (page.tables['utilisateur'] ??= []).addAll([
          for (final r in rows) {...r.data}..removeWhere((k, _) => k == 'mot_de_passe_hash' || k == 'identifiant'),
        ]);
      }
    }
    if (telephone && page.tables['utilisateur'] != null) {
      // R9 — un téléphone ne reçoit le PIN que des ouvriers (habilités sur une machine) :
      // un téléphone volé ne donne pas le PIN du responsable.
      final ouvriers = {
        for (final r in await db.customSelect('SELECT DISTINCT utilisateur_id AS u FROM utilisateur_machine WHERE supprime = 0').get())
          r.read<String>('u'),
      };
      for (final u in page.tables['utilisateur']!) {
        if (!ouvriers.contains(u['id'])) u['pin_hash'] = null;
      }
    }
    await appareils.noterSynchro(appareil.id, version: req.headers['x-version-app']);
    // R1 — l'appareil connaît une rev plus haute que la nôtre : la base a été restaurée.
    final courante = int.tryParse(await db.lireEtat('rev_courante') ?? '0') ?? 0;
    return _json({
      ...page.toJson(),
      'heureServeur': horloge.maintenant().toIso8601String(),
      'epoque': await db.epoque(),
      'reinitialiser': depuis > courante,
      'versionSchema': db.schemaVersion,
    });
  }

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
        } catch (e) {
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

/// Lit les lignes modifiées par ordre de révision, table par table.
///
/// Chaque ligne a une rev UNIQUE (compteur global). Si une table dépasse la
/// limite, on coupe à la plus petite « dernière rev » des tables tronquées :
/// aucune ligne ne peut être sautée, et la page suivante reprend exactement là.
class LecteurRevisions {
  LecteurRevisions(this.db);
  final AppDatabase db;

  Future<PageRevisions> page({
    required int depuis,
    required List<String> tables,
    required int limite,
    Map<String, Set<String>> masquer = const {},

    /// Condition SQL supplémentaire par table (J4 : le téléphone ne reçoit pas l'archive).
    Map<String, String> filtres = const {},
  }) async {
    return db.transaction(() async {
      final courante = int.tryParse(await db.lireEtat('rev_courante') ?? '0') ?? 0;
      final brut = <String, List<Map<String, Object?>>>{};
      var coupure = courante;
      var complet = true;
      for (final t in tables) {
        final rows = await db
            .customSelect(
              'SELECT * FROM $t WHERE rev > ? AND rev <= ?${filtres[t] == null ? '' : ' AND (${filtres[t]})'} ORDER BY rev LIMIT ?',
              variables: [Variable.withInt(depuis), Variable.withInt(courante), Variable.withInt(limite)],
            )
            .get();
        final lignes = [for (final r in rows) Map<String, Object?>.from(r.data)..removeWhere((k, _) => masquer[t]?.contains(k) ?? false)];
        if (rows.length == limite) {
          complet = false;
          final derniere = lignes.last['rev'] as int;
          if (derniere < coupure) coupure = derniere;
        }
        brut[t] = lignes;
      }
      final tablesFinales = <String, List<Map<String, Object?>>>{};
      for (final e in brut.entries) {
        final l = e.value.where((r) => (r['rev'] as int) <= coupure).toList();
        if (l.isNotEmpty) tablesFinales[e.key] = l;
      }
      return PageRevisions(jusqua: coupure, complet: complet, tables: tablesFinales);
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
    'commande': "julianday(updated_at) >= $d OR EXISTS (SELECT 1 FROM piece p WHERE p.commande_id = commande.id AND p.id NOT IN ($anciennes)) "
        'OR NOT EXISTS (SELECT 1 FROM piece p WHERE p.commande_id = commande.id)',
    'piece': 'id NOT IN ($anciennes)',
    'plan': 'piece_id IS NULL OR piece_id NOT IN ($anciennes)',
    'operation': 'piece_id NOT IN ($anciennes)',
    'affectation': 'operation_id NOT IN ($ops)',
    'pointage': 'affectation_id NOT IN ($affs)',
    'transfert_operation': 'affectation_id NOT IN ($affs)',
    'notification': "julianday(date) >= $d",
  };
}
