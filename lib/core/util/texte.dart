const _avecAccents = 'àâäáãéèêëíìîïóòôöõúùûüçñ';
const _sansAccents = 'aaaaaeeeeiiiiooooouuuucn';

String normaliser(String s) {
  final b = StringBuffer();
  for (final c in s.toLowerCase().split('')) {
    final i = _avecAccents.indexOf(c);
    b.write(i < 0 ? c : _sansAccents[i]);
  }
  return b.toString();
}

/// Recherche en mémoire : chaque mot de [texte] est présent dans l'un des [champs].
bool correspond(String texte, List<String?> champs) {
  final mots = normaliser(texte).split(RegExp(r'\s+')).where((m) => m.isNotEmpty);
  if (mots.isEmpty) return true;
  final tout = normaliser(champs.whereType<String>().join(' '));
  return mots.every(tout.contains);
}
