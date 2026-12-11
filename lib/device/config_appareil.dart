import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../core/util/ids.dart';

/// Rôle de CET appareil dans l'atelier (§ 7 « Serveur / Poste client »).
enum ModeAppareil {
  /// PC principal : base de référence, licence, serveur réseau local.
  serveur,

  /// Autre PC du bureau : copie locale + synchronisation avec le Serveur.
  posteClient,

  /// Téléphone/tablette d'atelier : connexion PIN, interface ouvrier.
  telephone;

  bool get estPc => this != telephone;

  /// Code stocké dans `appareil.type`.
  String get typeAppareil => switch (this) {
        serveur => 'serveur',
        posteClient => 'poste_client',
        telephone => 'telephone',
      };
}

/// Configuration locale de l'appareil (hors base : connue avant d'ouvrir la base).
class ConfigAppareil {
  const ConfigAppareil({
    required this.appareilId,
    this.mode,
    this.hoteServeur,
    this.portServeur = AppConfig.portServeur,
    this.jeton,
    this.nomAppareil,
    this.langue,
    this.dernierUtilisateurId,
  });

  /// Identifiant unique de l'appareil, créé au premier lancement.
  final String appareilId;
  final ModeAppareil? mode;
  final String? hoteServeur;
  final int portServeur;

  /// Jeton remis par le Serveur à l'appairage (appareils clients uniquement).
  final String? jeton;
  final String? nomAppareil;

  /// Langue avant connexion (ensuite : langue de l'utilisateur).
  final String? langue;

  /// Téléphone : se souvient du dernier ouvrier (§ 5).
  final String? dernierUtilisateurId;

  bool get estConfigure => mode != null;
  bool get estAppaire => mode == ModeAppareil.serveur || (hoteServeur != null && jeton != null);

  ConfigAppareil copyWith({
    ModeAppareil? mode,
    String? hoteServeur,
    int? portServeur,
    String? jeton,
    String? nomAppareil,
    String? langue,
    String? dernierUtilisateurId,
  }) =>
      ConfigAppareil(
        appareilId: appareilId,
        mode: mode ?? this.mode,
        hoteServeur: hoteServeur ?? this.hoteServeur,
        portServeur: portServeur ?? this.portServeur,
        jeton: jeton ?? this.jeton,
        nomAppareil: nomAppareil ?? this.nomAppareil,
        langue: langue ?? this.langue,
        dernierUtilisateurId: dernierUtilisateurId ?? this.dernierUtilisateurId,
      );

  Map<String, Object?> toJson() => {
        'appareilId': appareilId,
        'mode': mode?.name,
        'hoteServeur': hoteServeur,
        'portServeur': portServeur,
        'jeton': jeton,
        'nomAppareil': nomAppareil,
        'langue': langue,
        'dernierUtilisateurId': dernierUtilisateurId,
      };

  factory ConfigAppareil.fromJson(Map<String, Object?> j) => ConfigAppareil(
        appareilId: j['appareilId'] as String,
        mode: ModeAppareil.values.where((m) => m.name == j['mode']).firstOrNull,
        hoteServeur: j['hoteServeur'] as String?,
        portServeur: (j['portServeur'] as int?) ?? AppConfig.portServeur,
        jeton: j['jeton'] as String?,
        nomAppareil: j['nomAppareil'] as String?,
        langue: j['langue'] as String?,
        dernierUtilisateurId: j['dernierUtilisateurId'] as String?,
      );
}

/// Lecture/écriture de la configuration de l'appareil.
abstract interface class StockageConfigAppareil {
  Future<ConfigAppareil> charger();
  Future<void> enregistrer(ConfigAppareil config);
}

class StockageConfigPreferences implements StockageConfigAppareil {
  static const _cle = 'usiflow.config_appareil.v1';

  @override
  Future<ConfigAppareil> charger() async {
    final prefs = await SharedPreferences.getInstance();
    final brut = prefs.getString(_cle);
    if (brut == null) {
      final c = ConfigAppareil(appareilId: nouvelId());
      await enregistrer(c);
      return c;
    }
    return ConfigAppareil.fromJson(jsonDecode(brut) as Map<String, Object?>);
  }

  @override
  Future<void> enregistrer(ConfigAppareil config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cle, jsonEncode(config.toJson()));
  }
}

class StockageConfigMemoire implements StockageConfigAppareil {
  StockageConfigMemoire([ConfigAppareil? initiale]) : _c = initiale ?? ConfigAppareil(appareilId: nouvelId());
  ConfigAppareil _c;
  @override
  Future<ConfigAppareil> charger() async => _c;
  @override
  Future<void> enregistrer(ConfigAppareil config) async => _c = config;
}
