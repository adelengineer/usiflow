import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../config/app_config.dart';

/// Hachage des mots de passe et PIN : PBKDF2-HMAC-SHA256 avec sel aléatoire.
///
/// Format stocké : `pbkdf2-sha256$<itérations>$<sel base64>$<hash base64>`.
/// Rien n'est jamais stocké en clair (cahier des charges § 7, Sécurité).
class Hachage {
  const Hachage({
    this.iterationsMotDePasse = AppConfig.iterationsMotDePasse,
    this.iterationsPin = AppConfig.iterationsPin,
    this.isolat = true,
  });

  /// Version rapide pour les tests uniquement (peu d'itérations, sans isolat).
  const Hachage.rapide() : iterationsMotDePasse = 1000, iterationsPin = 1000, isolat = false;

  final int iterationsMotDePasse;
  final int iterationsPin;

  /// Calcul dans un isolat séparé : l'interface ne se fige pas pendant le hachage.
  final bool isolat;

  Future<Uint8List> _calculer(List<int> secret, List<int> sel, int iterations, int longueur) =>
      isolat ? Isolate.run(() => pbkdf2(secret, sel, iterations, longueur)) : Future.value(pbkdf2(secret, sel, iterations, longueur));

  static const _prefixe = 'pbkdf2-sha256';
  static const _longueurCle = 32;

  Future<String> hacherMotDePasse(String motDePasse) => _hacher(motDePasse, iterationsMotDePasse);
  Future<String> hacherPin(String pin) => _hacher(pin, iterationsPin);

  /// Vérifie un secret contre un hash stocké (comparaison en temps constant).
  Future<bool> verifier(String secret, String? stocke) async {
    if (stocke == null) return false;
    final parts = stocke.split(r'$');
    if (parts.length != 4 || parts[0] != _prefixe) return false;
    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations < 1) return false;
    final sel = base64.decode(parts[2]);
    final attendu = base64.decode(parts[3]);
    final calcule = await _calculer(utf8.encode(secret), sel, iterations, attendu.length);
    return _egalTempsConstant(calcule, attendu);
  }

  Future<String> _hacher(String secret, int iterations) async {
    final rnd = Random.secure();
    final sel = Uint8List.fromList(List.generate(16, (_) => rnd.nextInt(256)));
    final cle = await _calculer(utf8.encode(secret), sel, iterations, _longueurCle);
    return '$_prefixe\$$iterations\$${base64.encode(sel)}\$${base64.encode(cle)}';
  }

  static bool _egalTempsConstant(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  /// PBKDF2 (RFC 8018) avec HMAC-SHA256.
  static Uint8List pbkdf2(List<int> secret, List<int> sel, int iterations, int longueur) {
    final hmac = Hmac(sha256, secret);
    final blocs = (longueur / 32).ceil();
    final sortie = BytesBuilder(copy: false);
    for (var i = 1; i <= blocs; i++) {
      final bloc = Uint8List(4)..buffer.asByteData().setUint32(0, i);
      var u = hmac.convert([...sel, ...bloc]).bytes;
      final t = Uint8List.fromList(u);
      for (var j = 1; j < iterations; j++) {
        u = hmac.convert(u).bytes;
        for (var k = 0; k < t.length; k++) {
          t[k] ^= u[k];
        }
      }
      sortie.add(t);
    }
    return Uint8List.sublistView(sortie.toBytes(), 0, longueur);
  }
}

/// Règles de format (validation côté interface et service).
abstract final class ReglesSecrets {
  static final _pin = RegExp('^\\d{${AppConfig.longueurPin}}\$');
  static bool pinValide(String pin) => _pin.hasMatch(pin);
  static bool motDePasseValide(String mdp) => mdp.length >= AppConfig.longueurMinMotDePasse;
}
