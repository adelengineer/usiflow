/// Délais de commande : un délai porte sur une JOURNÉE (heure locale de l'atelier).
/// La pièce est « en retard » à partir du lendemain du délai, pas dès l'heure enregistrée.
library;

/// Minuit (heure locale) du jour de [maintenant], en UTC.
DateTime debutJourLocal(DateTime maintenant) {
  final l = maintenant.toLocal();
  return DateTime(l.year, l.month, l.day).toUtc();
}

/// Délai dépassé : la journée du délai est terminée (heure locale).
bool delaiDepasse(DateTime delai, DateTime maintenant) => delai.isBefore(debutJourLocal(maintenant));

/// Délai choisi dans un calendrier (jour local) → fin de cette journée locale, en UTC.
DateTime delaiDuJour(DateTime jour) => DateTime(jour.year, jour.month, jour.day, 23, 59).toUtc();

/// Le délai ne compte que tant que la pièce n'est pas fabriquée et livrée.
bool delaiSuivi({required String statut, required String etape}) =>
    statut == 'active' && !const {'livraison', 'paiement', 'archive'}.contains(etape);

/// Jours de calendrier entre aujourd'hui et le délai (heure locale) : 0 = aujourd'hui, -3 = trois jours de retard.
int joursAvant(DateTime delai, DateTime maintenant) {
  final d = delai.toLocal(), n = maintenant.toLocal();
  return DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
}
