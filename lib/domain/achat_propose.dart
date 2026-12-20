/// Quantité de matière proposée aux Achats, calculée seulement quand le brut
/// donne une longueur sans ambiguïté (jamais de densité ni de chute inventée) :
/// - « L120 », « L = 120 » : longueur 120 mm par pièce ;
/// - barre ronde « Ø60 × 30 » (ou « D60 x 30 ») : le dernier nombre = longueur en mm.
/// Total en mètres = quantité × longueur (mm) / 1000, SANS chute de coupe ni surlongueur.
/// En « pièce » : une pièce brute par pièce finie.
class AchatPropose {
  const AchatPropose(this.quantite, this.unite, this.longueurMm);
  final double quantite;
  final String unite;
  final double? longueurMm;

  static double? longueurDuBrut(String? brut) {
    if (brut == null) return null;
    final b = brut.trim();
    double? n(String s) => double.tryParse(s.replaceAll(',', '.'));
    final l = RegExp(r'\bL\s*=?\s*(\d+(?:[.,]\d+)?)', caseSensitive: false).firstMatch(b);
    if (l != null) return n(l.group(1)!);
    if (RegExp(r'^\s*(Ø|ø|D\s*\d)', caseSensitive: false).hasMatch(b) && RegExp(r'[×xX*]').hasMatch(b)) {
      final tous = RegExp(r'(\d+(?:[.,]\d+)?)').allMatches(b).toList();
      if (tous.length >= 2) return n(tous.last.group(1)!);
    }
    return null;
  }

  /// null si rien ne peut être proposé honnêtement pour cette unité.
  static AchatPropose? calculer({required int quantitePieces, required String unite, String? brut}) {
    if (quantitePieces <= 0) return null;
    if (unite == 'piece') return AchatPropose(quantitePieces.toDouble(), unite, null);
    if (unite == 'm') {
      final l = longueurDuBrut(brut);
      if (l == null || l <= 0) return null;
      return AchatPropose(quantitePieces * l / 1000, unite, l);
    }
    return null; // kg : il faudrait la masse volumique et la section, non saisies.
  }
}
