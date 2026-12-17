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

  // ---------------------------------------------------------------- Arabe (R10)
  // Forme d'usage des factures algériennes : nombre au nominatif, « و » entre les
  // parties, 3 à 10 au féminin devant un nom masculin (ثلاثة آلاف), pluriel
  // (آلاف / ملايين / ملايير) de 3 à 10, duel (ألفان / مليونان) pour 2.
  static const _unitesAr = [
    'صفر', 'واحد', 'اثنان', 'ثلاثة', 'أربعة', 'خمسة', 'ستة', 'سبعة', 'ثمانية', 'تسعة', 'عشرة', //
  ];
  static const _dizainesAr = ['', 'عشرة', 'عشرون', 'ثلاثون', 'أربعون', 'خمسون', 'ستون', 'سبعون', 'ثمانون', 'تسعون'];
  static const _centainesAr = ['', 'مائة', 'مائتان', 'ثلاثمائة', 'أربعمائة', 'خمسمائة', 'ستمائة', 'سبعمائة', 'ثمانمائة', 'تسعمائة'];

  /// 0 < n < 100
  static String _moinsDeCentAr(int n) {
    if (n <= 10) return _unitesAr[n];
    if (n == 11) return 'أحد عشر';
    if (n == 12) return 'اثنا عشر';
    if (n < 20) return '${_unitesAr[n - 10]} عشر';
    final d = n ~/ 10, u = n % 10;
    return u == 0 ? _dizainesAr[d] : '${_unitesAr[u]} و${_dizainesAr[d]}';
  }

  /// 0 < n < 1000
  static String _moinsDeMilleAr(int n) {
    final c = n ~/ 100, r = n % 100;
    if (c == 0) return _moinsDeCentAr(r);
    if (r == 0) return _centainesAr[c];
    return '${_centainesAr[c]} و${_moinsDeCentAr(r)}';
  }

  /// n × (ألف | مليون | مليار), 0 < n < 1000.
  static String _groupeAr(int n, String un, String deux, String pluriel) {
    final c = n ~/ 100, r = n % 100;
    final avant = c == 0 ? '' : '${_centainesAr[c]} و';
    if (r == 0) return '${c == 2 ? 'مائتا' : _centainesAr[c]} $un';
    if (r == 1) return '$avant$un';
    if (r == 2) return '$avant$deux';
    if (r <= 10) return '$avant${_unitesAr[r]} $pluriel';
    return '${_moinsDeMilleAr(n)} $un';
  }

  /// Entier positif en lettres arabes.
  static String entierAr(int n) {
    if (n < 0) return 'ناقص ${entierAr(-n)}';
    if (n == 0) return _unitesAr[0];
    final parts = <String>[];
    final milliards = n ~/ 1000000000;
    final millions = (n ~/ 1000000) % 1000;
    final milliers = (n ~/ 1000) % 1000;
    final reste = n % 1000;
    if (milliards > 0) parts.add(_groupeAr(milliards, 'مليار', 'ملياران', 'ملايير'));
    if (millions > 0) parts.add(_groupeAr(millions, 'مليون', 'مليونان', 'ملايين'));
    if (milliers > 0) parts.add(_groupeAr(milliers, 'ألف', 'ألفان', 'آلاف'));
    if (reste > 0) parts.add(_moinsDeMilleAr(reste));
    return parts.join(' و');
  }

  /// « مائة وعشرون ألف دينار جزائري وخمسون سنتيما ».
  static String dinarsAr(double montant) {
    final centimesTotal = (montant * 100).round();
    final da = centimesTotal ~/ 100, cts = centimesTotal % 100;
    final txt = '${entierAr(da)} دينار جزائري';
    return cts == 0 ? txt : '$txt و${entierAr(cts)} سنتيم';
  }
}
