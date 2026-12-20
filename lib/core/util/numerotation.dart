import '../config/app_config.dart';

/// Formats des numéros lisibles (cahier des charges § Numérotation).
///
/// * Commande : `CMD-2026-00123`
/// * Pièce    : `CMD-2026-00123-02` (numéro de commande + ligne)
/// * BL       : `BL-2026-00045`
abstract final class Numerotation {
  static String serie(String prefixe, int annee, int sequence) {
    if (sequence < 1) throw ArgumentError.value(sequence, 'sequence', 'doit être ≥ 1');
    return '$prefixe-$annee-${sequence.toString().padLeft(AppConfig.chiffresSequence, '0')}';
  }

  static String piece(String numeroCommande, int ligne) {
    if (ligne < 1) throw ArgumentError.value(ligne, 'ligne', 'doit être ≥ 1');
    return '$numeroCommande-${ligne.toString().padLeft(AppConfig.chiffresLignePiece, '0')}';
  }

  /// Numéro provisoire d'une commande créée hors ligne (jamais imprimé sur un BL) :
  /// le Serveur attribue le numéro définitif à la synchronisation.
  static String provisoire(String prefixe, String appareilCourt, int compteurLocal) =>
      '$prefixe-PROV-$appareilCourt-$compteurLocal';
}
