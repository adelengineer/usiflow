/// Source de l'heure, remplaçable dans les tests.
///
/// Toutes les dates enregistrées sont en UTC ; l'affichage convertit en heure locale.
abstract interface class Horloge {
  DateTime maintenant();
}

class HorlogeSysteme implements Horloge {
  const HorlogeSysteme();
  @override
  DateTime maintenant() => DateTime.now().toUtc();
}

class HorlogeFixe implements Horloge {
  HorlogeFixe(this.valeur);
  DateTime valeur;
  @override
  DateTime maintenant() => valeur;
  void avancer(Duration d) => valeur = valeur.add(d);
}
