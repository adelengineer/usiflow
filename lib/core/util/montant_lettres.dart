/// Montant en toutes lettres (français), pour la mention « Arrêtée la présente
/// facture à la somme de … » des factures.
///
/// Orthographe traditionnelle : traits d'union sous cent ; « et » dans 21, 31… 71 ;
/// « quatre-vingts » et « deux cents » prennent un s seulement en fin de nombre
/// (pas devant « mille ») ; « mille » invariable ; « million(s) », « milliard(s) ».
abstract final class MontantLettres {
  static const _unites = [
    'zéro', 'un', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', 'neuf', 'dix', //
    'onze', 'douze', 'treize', 'quatorze', 'quinze', 'seize',
  ];
  static const _dizaines = ['', 'dix', 'vingt', 'trente', 'quarante', 'cinquante', 'soixante'];

  /// 0 ≤ n < 100
  static String _moinsDeCent(int n, {required bool fin}) {
    if (n <= 16) return _unites[n];
    if (n < 20) return 'dix-${_unites[n - 10]}';
    if (n < 70) {
      final d = n ~/ 10, u = n % 10;
      if (u == 0) return _dizaines[d];
      if (u == 1) return '${_dizaines[d]} et un';
      return '${_dizaines[d]}-${_unites[u]}';
    }
    if (n < 80) {
      if (n == 71) return 'soixante et onze';
      return 'soixante-${_moinsDeCent(n - 60, fin: fin)}';
    }
    if (n == 80) return fin ? 'quatre-vingts' : 'quatre-vingt';
    return 'quatre-vingt-${_moinsDeCent(n - 80, fin: fin)}';
  }

  /// 0 < n < 1000
  static String _moinsDeMille(int n, {required bool fin}) {
    final c = n ~/ 100, r = n % 100;
    final parts = <String>[];
    if (c == 1) {
      parts.add('cent');
    } else if (c > 1) {
      parts.add(r == 0 && fin ? '${_unites[c]} cents' : '${_unites[c]} cent');
    }
    if (r > 0) parts.add(_moinsDeCent(r, fin: fin));
    return parts.join(' ');
  }

  /// Entier positif en lettres.
  static String entier(int n) {
    if (n < 0) return 'moins ${entier(-n)}';
    if (n == 0) return 'zéro';
    final parts = <String>[];
    final milliards = n ~/ 1000000000;
    final millions = (n ~/ 1000000) % 1000;
    final milliers = (n ~/ 1000) % 1000;
    final reste = n % 1000;
    if (milliards > 0) parts.add('${_moinsDeMille(milliards, fin: true)} milliard${milliards > 1 ? 's' : ''}');
    if (millions > 0) parts.add('${_moinsDeMille(millions, fin: true)} million${millions > 1 ? 's' : ''}');
    if (milliers > 0) parts.add(milliers == 1 ? 'mille' : '${_moinsDeMille(milliers, fin: false)} mille');
    if (reste > 0) parts.add(_moinsDeMille(reste, fin: true));
    return parts.join(' ');
  }

  /// « cent vingt mille dinars algériens et cinquante centimes ».
  static String dinars(double montant) {
    final centimesTotal = (montant * 100).round();
    final da = centimesTotal ~/ 100, cts = centimesTotal % 100;
    final txt = '${entier(da)} dinar${da > 1 ? 's' : ''} algérien${da > 1 ? 's' : ''}';
    return cts == 0 ? txt : '$txt et ${entier(cts)} centime${cts > 1 ? 's' : ''}';
  }
}
