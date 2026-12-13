/// Liens WhatsApp « click to chat » (`https://wa.me/<numéro>?text=…`), sans API ni compte.
///
/// Le numéro doit être au format international, chiffres seulement, sans « + » ni « 00 ».
abstract final class WhatsApp {
  /// Indicatif de l'Algérie, utilisé pour les numéros nationaux (0XXXXXXXXX).
  static const indicatifParDefaut = '213';

  /// « 0555 12 34 56 » → « 213555123456 » ; « +33 6 12… » → « 336 12… » ;
  /// null si le numéro est vide ou trop court pour être un numéro de téléphone.
  static String? numeroInternational(String? saisi, {String indicatif = indicatifParDefaut}) {
    if (saisi == null) return null;
    final plus = saisi.trim().startsWith('+');
    var n = saisi.replaceAll(RegExp(r'[^0-9]'), '');
    if (n.isEmpty) return null;
    if (plus) return n.length >= 8 ? n : null;
    if (n.startsWith('00')) {
      n = n.substring(2);
      return n.length >= 8 ? n : null;
    }
    if (n.startsWith(indicatif) && n.length > indicatif.length + 7) return n;
    if (n.startsWith('0')) n = n.substring(1);
    if (n.length < 8) return null;
    return '$indicatif$n';
  }

  /// Remplace [client], [pieces], [atelier]… dans le modèle (champ inconnu laissé tel quel).
  static String remplir(String modele, Map<String, String> valeurs) =>
      modele.replaceAllMapped(RegExp(r'\[(\w+)\]'), (m) => valeurs[m.group(1)] ?? m.group(0)!);

  static Uri lien(String numeroInternational, String texte) =>
      Uri.https('wa.me', '/$numeroInternational', {'text': texte});
}
