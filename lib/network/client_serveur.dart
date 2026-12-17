import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import 'envoi.dart';
import 'protocole.dart';
import 'serveur_local.dart';

class InfoServeur {
  const InfoServeur({
    required this.nomAtelier,
    required this.versionProtocole,
    required this.versionSchema,
    required this.versionApp,
    required this.serveurId,
    required this.heure,
  });
  final String nomAtelier;
  final int versionProtocole;
  final int versionSchema;
  final String versionApp;
  final String serveurId;
  final DateTime heure;

  factory InfoServeur.fromJson(Map<String, dynamic> j) => InfoServeur(
    nomAtelier: j['nomAtelier'] as String? ?? '',
    versionProtocole: j['versionProtocole'] as int,
    versionSchema: j['versionSchema'] as int,
    versionApp: j['versionApp'] as String? ?? '',
    serveurId: j['serveurId'] as String,
    heure: DateTime.parse(j['heure'] as String),
  );
}

enum ErreurReseau { injoignable, codeInvalide, versionIncompatible, nonAutorise, reponseInvalide }

class ReseauException implements Exception {
  const ReseauException(this.erreur, [this.detail]);
  final ErreurReseau erreur;
  final String? detail;
  @override
  String toString() => 'ReseauException(${erreur.name}${detail == null ? '' : ': $detail'})';
}

/// Client HTTP vers le Serveur de l'atelier.
class ClientServeur {
  ClientServeur({required this.hote, this.port = AppConfig.portServeur, http.Client? client}) : _client = client ?? http.Client();

  final String hote;
  final int port;
  final http.Client _client;

  /// [hote] est une IP/nom (LAN, NetBird) ou une adresse web complète
  /// `https://atelier.exemple.dz` (tunnel) : dans ce cas son port par défaut est utilisé.
  Uri _uri(String chemin, [Map<String, String>? q]) {
    final h = hote.trim();
    if (h.startsWith('http://') || h.startsWith('https://')) {
      final base = Uri.parse(h);
      final prefixe = base.path.endsWith('/') ? base.path.substring(0, base.path.length - 1) : base.path;
      return base.replace(path: '$prefixe$chemin', queryParameters: q);
    }
    return Uri(scheme: 'http', host: h, port: port, path: chemin, queryParameters: q);
  }

  /// Adresse utilisée pour joindre le Serveur (affichage, tests).
  Uri get adresse => _uri('');

  Future<InfoServeur> info() async => InfoServeur.fromJson(await _envoyer(() => _client.get(_uri(Protocole.info))));

  /// Appaire cet appareil ; renvoie le jeton d'accès.
  Future<String> appairer({
    required String code,
    required String appareilId,
    required String type,
    required String nom,
    required int versionSchema,
    required String versionApp,
    bool restauration = false,
  }) async {
    final j = await _envoyer(
      () => _client.post(
        _uri(Protocole.appairage),
        headers: {HttpHeaders.contentTypeHeader: 'application/json'},
        body: jsonEncode({
          'code': code,
          'appareilId': appareilId,
          'type': type,
          'nom': nom,
          'versionProtocole': AppConfig.versionProtocole,
          'versionSchema': versionSchema,
          'versionApp': versionApp,
        }),
      ),
    );
    return j['jeton'] as String;
  }

  Future<({PageRevisions page, DateTime heureServeur, String? epoque, bool reinitialiser, int? versionSchema})> tirer({
    required int depuis,
    required String appareilId,
    required String jeton,
    required String versionApp,
  }) async {
    final j = await _envoyer(
      () => _client.get(
        _uri(Protocole.tirer, {'depuis': '$depuis'}),
        headers: {Protocole.enteteAppareil: appareilId, HttpHeaders.authorizationHeader: 'Bearer $jeton', 'x-version-app': versionApp},
      ),
    );
    return (
      page: PageRevisions.fromJson(j),
      heureServeur: DateTime.parse(j['heureServeur'] as String),
      epoque: j['epoque'] as String?,
      reinitialiser: j['reinitialiser'] == true,
      versionSchema: j['versionSchema'] as int?,
    );
  }

  Future<ResultatEnvoi> pousser({
    required List<LigneEnvoyee> lignes,
    required String appareilId,
    required String jeton,
    required String versionApp,
    bool restauration = false,
  }) async {
    final j = await _envoyer(
      () => _client.post(
        _uri(Protocole.pousser),
        headers: {
          Protocole.enteteAppareil: appareilId,
          HttpHeaders.authorizationHeader: 'Bearer $jeton',
          HttpHeaders.contentTypeHeader: 'application/json',
          'x-version-app': versionApp,
        },
        body: jsonEncode({
          'lignes': [for (final l in lignes) l.toJson()],
          if (restauration) 'restauration': true,
        }),
      ),
    );
    return ResultatEnvoi.fromJson(j);
  }

  /// Télécharge le fichier d'un plan (PDF ou image).
  Future<List<int>> telechargerPlan({required String planId, required String appareilId, required String jeton}) async {
    final http.Response r;
    try {
      r = await _client
          .get(
            _uri('${Protocole.plans}/$planId'),
            headers: {Protocole.enteteAppareil: appareilId, HttpHeaders.authorizationHeader: 'Bearer $jeton'},
          )
          .timeout(AppConfig.delaiTelechargement);
    } on Exception catch (e) {
      throw ReseauException(ErreurReseau.injoignable, '$e');
    }
    if (r.statusCode == 401) throw const ReseauException(ErreurReseau.nonAutorise);
    if (r.statusCode != 200) throw ReseauException(ErreurReseau.reponseInvalide, '${r.statusCode}');
    return r.bodyBytes;
  }

  Future<Map<String, dynamic>> _envoyer(Future<http.Response> Function() f) async {
    final http.Response r;
    try {
      r = await f().timeout(AppConfig.delaiRequete);
    } on Exception catch (e) {
      throw ReseauException(ErreurReseau.injoignable, '$e');
    }
    Map<String, dynamic> corps;
    try {
      corps = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw const ReseauException(ErreurReseau.reponseInvalide);
    }
    if (r.statusCode == 200) return corps;
    throw ReseauException(switch (corps['erreur']) {
      Protocole.erreurCodeInvalide => ErreurReseau.codeInvalide,
      Protocole.erreurVersion => ErreurReseau.versionIncompatible,
      Protocole.erreurNonAutorise => ErreurReseau.nonAutorise,
      _ => ErreurReseau.reponseInvalide,
    }, corps['erreur'] as String?);
  }

  void fermer() => _client.close();
}
