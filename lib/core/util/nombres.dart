/// Chiffres arabes (٠-٩, ۰-۹) et séparateur « ٫ » écrits comme les autres : « ٣٥٫٥ » → « 35,5 ».
String chiffresLatins(String s) {
  if (!_arabes.hasMatch(s)) return s;
  return s.replaceAllMapped(_arabes, (m) {
    final c = m[0]!.codeUnitAt(0);
    if (c == 0x66B) return ',';
    return String.fromCharCode(0x30 + (c - (c < 0x6F0 ? 0x660 : 0x6F0)));
  });
}

final _arabes = RegExp('[\u0660-\u0669\u06F0-\u06F9\u066B]');
final _espaces = RegExp(r'[\s\u00A0\u202F\u066C]');

/// Nombre saisi : « 25 000 », « 12,5 », « ٣٥ ». null si ce n'est pas un nombre (ou s'il est infini).
double? lireNombre(String? s) {
  final v = double.tryParse(chiffresLatins(s ?? '').replaceAll(_espaces, '').replaceAll(',', '.'));
  return v == null || !v.isFinite ? null : v;
}

/// Quantité entière saisie ; null si ce n'en est pas une.
int? lireEntier(String? s) => int.tryParse(chiffresLatins(s ?? '').replaceAll(_espaces, ''));

/// Au-delà, c'est une faute de frappe : rien n'est compté à ce niveau dans un atelier.
const quantiteMax = 9999999;
const montantMax = 1e10;
