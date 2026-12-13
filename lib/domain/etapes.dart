/// Codes stables des étapes du flux de la pièce (cahier des charges § 3).
///
/// Le NOM affiché, l'ordre et la visibilité d'une étape se modifient dans
/// Paramètres (table `etape`) ; le CODE ne change jamais, car les permissions,
/// l'historique et la synchronisation s'y réfèrent.
enum EtapeCode {
  commande,
  ingenieur,
  achats,
  fabrication,
  controle,
  tarification,
  livraison,
  paiement,
  archive;

  /// Étapes qui ne peuvent être ni supprimées ni masquées : le suivi repose sur elles
  /// (§ 4 : « المراحل 1، 4، 5 لا تُلغى »).
  bool get verrouillee => this == commande || this == fabrication || this == controle;

  static EtapeCode? depuisCode(String code) {
    for (final e in values) {
      if (e.name == code) return e;
    }
    return null;
  }
}
