/// Contrat réseau Serveur ↔ appareils (version [AppConfig.versionProtocole]).
///
/// Toutes les routes sont sous `/v1`. Réponses JSON UTF-8.
///
/// | Méthode | Route            | Auth            | Rôle                                   |
/// |---------|------------------|-----------------|----------------------------------------|
/// | GET     | /v1/info         | aucune          | nom de l'atelier, versions, heure      |
/// | POST    | /v1/appairage    | code à 6 chiffres | enregistre l'appareil, rend un jeton |
/// | GET     | /v1/sync/tirer   | jeton           | lignes modifiées depuis `depuis` (rev) |
/// | POST    | /v1/sync/pousser | jeton           | écritures locales de l'appareil        |
/// | GET     | `/v1/plans/:id`  | jeton           | fichier du plan (PDF ou image)         |
///
/// En-têtes d'authentification : `X-Appareil-Id` et `Authorization: Bearer <jeton>`.
abstract final class Protocole {
  static const info = '/v1/info';
  static const appairage = '/v1/appairage';
  static const tirer = '/v1/sync/tirer';
  static const pousser = '/v1/sync/pousser';
  static const plans = '/v1/plans';

  static const enteteAppareil = 'x-appareil-id';

  // Codes d'erreur renvoyés dans {"erreur": "..."}
  static const erreurCodeInvalide = 'code_invalide';
  static const erreurVersion = 'version_incompatible';
  static const erreurNonAutorise = 'non_autorise';
  static const erreurRequete = 'requete_invalide';
  static const erreurIntrouvable = 'introuvable';
}
