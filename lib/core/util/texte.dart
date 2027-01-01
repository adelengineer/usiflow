/// Lettres (minuscules) ramenées à leur lettre simple. Le signe de diamètre compte comme un « o » :
/// « Ø20 », « ø20 », « ⌀20 » et « o20 » trouvent la même pièce.
const lettresAccentuees = {'a': 'àâäáãå', 'e': 'éèêë', 'i': 'íìîï', 'o': 'óòôöõø⌀', 'u': 'úùûü', 'c': 'ç', 'n': 'ñ'};

final _simple = {
  for (final e in lettresAccentuees.entries)
    for (final c in e.value.split('')) c: e.key,
};

String normaliser(String s) => s.toLowerCase().split('').map((c) => _simple[c] ?? c).join();

/// Recherche en mémoire : chaque mot de [texte] est présent dans l'un des [champs].
bool correspond(String texte, List<String?> champs) {
  final mots = normaliser(texte).split(RegExp(r'\s+')).where((m) => m.isNotEmpty);
  if (mots.isEmpty) return true;
  final tout = normaliser(champs.whereType<String>().join(' '));
  return mots.every(tout.contains);
}
