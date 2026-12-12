import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../core/config/app_config.dart';
import 'serveur_local.dart';

/// Contenu du QR d'appairage affiché sur le Serveur :
/// `usiflow://appairer?h=192.168.1.10,100.80.1.2&p=8742&c=123456`.
/// Plusieurs adresses : le téléphone garde la première qui répond.
class LienAppairage {
  const LienAppairage({required this.hotes, required this.port, this.code});
  final List<String> hotes;
  final int port;
  final String? code;

  static const schema = 'usiflow';

  String encoder() => Uri(scheme: schema, host: 'appairer', queryParameters: {
        'h': hotes.join(','),
        'p': '$port',
        'c': ?code,
      }).toString();

  static LienAppairage? decoder(String texte) {
    final u = Uri.tryParse(texte.trim());
    if (u == null || u.scheme != schema || u.host != 'appairer') return null;
    final hotes = (u.queryParameters['h'] ?? '').split(',').map((h) => h.trim()).where((h) => h.isNotEmpty).toList();
    if (hotes.isEmpty) return null;
    final code = u.queryParameters['c'];
    return LienAppairage(
      hotes: hotes,
      port: int.tryParse(u.queryParameters['p'] ?? '') ?? AppConfig.portServeur,
      code: code != null && RegExp(r'^[0-9]{6}$').hasMatch(code) ? code : null,
    );
  }
}

class ServeurTrouve {
  const ServeurTrouve({required this.hote, required this.port, required this.nomAtelier, required this.serveurId});
  final String hote;
  final int port;
  final String nomAtelier;
  final String serveurId;
}

/// Recherche automatique du Serveur sur le Wi-Fi de l'atelier (diffusion UDP).
///
/// Le téléphone envoie [question] en diffusion sur le port [AppConfig.portDecouverte] ;
/// le Serveur répond directement avec le nom de l'atelier et le port HTTP. L'adresse
/// est celle d'où vient la réponse : l'utilisateur n'a rien à taper.
abstract final class Decouverte {
  static const question = 'USIFLOW?1';

  /// Adresses de diffusion : générale + /24 de chaque carte réseau (certains
  /// téléphones en point d'accès n'acheminent pas 255.255.255.255).
  static Future<Set<InternetAddress>> _diffusions() async {
    final r = <InternetAddress>{InternetAddress('255.255.255.255')};
    try {
      for (final i in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
        for (final a in i.addresses) {
          final p = a.address.split('.');
          if (p.length == 4 && ServeurLocal.estAdresseUtile(a.address) && !a.isLoopback) {
            r.add(InternetAddress('${p[0]}.${p[1]}.${p[2]}.255'));
          }
        }
      }
    } on SocketException {
      // Liste des cartes indisponible : la diffusion générale suffit.
    }
    return r;
  }

  static Future<List<ServeurTrouve>> chercher({
    Duration attente = const Duration(seconds: 3),
    int port = AppConfig.portDecouverte,
    Iterable<InternetAddress>? cibles,
  }) async {
    final RawDatagramSocket s;
    try {
      s = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    } on SocketException {
      return const [];
    }
    s.broadcastEnabled = true;
    final trouves = <String, ServeurTrouve>{};
    final sub = s.listen((e) {
      if (e != RawSocketEvent.read) return;
      final d = s.receive();
      if (d == null) return;
      try {
        final j = jsonDecode(utf8.decode(d.data)) as Map<String, dynamic>;
        if (j['produit'] != AppConfig.nomProduit) return;
        final id = j['serveurId'] as String;
        trouves[id] = ServeurTrouve(
          hote: d.address.address,
          port: j['port'] as int,
          nomAtelier: j['nomAtelier'] as String? ?? '',
          serveurId: id,
        );
      } catch (_) {
        // Paquet étranger : ignoré.
      }
    });
    final octets = utf8.encode(question);
    final adresses = cibles ?? await _diffusions();
    // Trois envois : un paquet UDP peut se perdre sur un Wi-Fi chargé.
    for (var i = 0; i < 3 && trouves.isEmpty; i++) {
      for (final a in adresses) {
        try {
          s.send(octets, a, port);
        } on SocketException {
          // Réseau absent sur cette carte.
        }
      }
      await Future<void>.delayed(attente ~/ 3);
    }
    await sub.cancel();
    s.close();
    return trouves.values.toList();
  }
}

/// Côté Serveur : répond aux recherches des appareils.
class RepondeurDecouverte {
  RepondeurDecouverte({required this.nomAtelier, required this.portHttp, required this.serveurId});

  final Future<String> Function() nomAtelier;
  final int portHttp;
  final String serveurId;
  RawDatagramSocket? _s;

  int? get port => _s?.port;

  Future<bool> demarrer({int port = AppConfig.portDecouverte, InternetAddress? adresse}) async {
    try {
      final s = await RawDatagramSocket.bind(adresse ?? InternetAddress.anyIPv4, port, reuseAddress: true);
      _s = s;
      s.listen((e) async {
        if (e != RawSocketEvent.read) return;
        final d = s.receive();
        if (d == null || utf8.decode(d.data, allowMalformed: true) != Decouverte.question) return;
        final reponse = jsonEncode({
          'produit': AppConfig.nomProduit,
          'nomAtelier': await nomAtelier(),
          'port': portHttp,
          'serveurId': serveurId,
        });
        try {
          s.send(utf8.encode(reponse), d.address, d.port);
        } on SocketException {
          // Appareil parti entre-temps.
        }
      });
      return true;
    } on SocketException {
      return false;
    }
  }

  void arreter() {
    _s?.close();
    _s = null;
  }
}
