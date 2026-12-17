import 'dart:math';

import '../core/config/app_config.dart';
import '../core/util/horloge.dart';

/// Code d'appairage à usage unique affiché sur le Serveur (6 chiffres, 10 min).
///
/// Sans ce code, un appareil du Wi-Fi ne peut pas s'enregistrer : personne ne
/// peut récupérer les données de l'atelier juste en étant sur le réseau.
class GestionAppairage {
  GestionAppairage({Horloge? horloge, Random? random}) : _horloge = horloge ?? const HorlogeSysteme(), _random = random ?? Random.secure();

  final Horloge _horloge;
  final Random _random;
  String? _code;
  DateTime? _expire;
  int _echecs = 0;

  /// R8 — essais de codes au hasard depuis le Wi-Fi : après [essaisMax] erreurs le code
  /// en cours est annulé (le responsable en affiche un nouveau).
  static const essaisMax = 5;

  /// Codes faux reçus depuis le dernier code affiché (le PC peut le signaler).
  int get echecs => _echecs;

  ({String code, DateTime expire}) generer() {
    _code = List.generate(6, (_) => _random.nextInt(10)).join();
    _expire = _horloge.maintenant().add(AppConfig.validiteCodeAppairage);
    _echecs = 0;
    return (code: _code!, expire: _expire!);
  }

  ({String code, DateTime expire})? get actuel {
    if (_code == null || _expire == null || !_expire!.isAfter(_horloge.maintenant())) return null;
    return (code: _code!, expire: _expire!);
  }

  /// Consomme le code s'il est valide (usage unique).
  bool consommer(String code) {
    final a = actuel;
    if (a == null) return false;
    if (a.code != code.trim()) {
      if (++_echecs >= essaisMax) {
        _code = null;
        _expire = null;
      }
      return false;
    }
    _code = null;
    _expire = null;
    return true;
  }
}
