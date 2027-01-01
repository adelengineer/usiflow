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

/// Heure du PC Serveur, partagée par tous les appareils : un téléphone ou un poste mal réglé
/// n'enregistre plus ses DÉBUT / FIN (ni ses modifications) à une heure fausse.
/// [ecart] = heure de l'appareil − heure du Serveur, mesuré à chaque synchronisation.
/// Sur le Serveur, l'écart reste nul.
class HorlogePartagee implements Horloge {
  HorlogePartagee([this.source = const HorlogeSysteme()]);

  /// Heure brute de l'appareil (sert à mesurer l'écart).
  final Horloge source;
  Duration _ecart = Duration.zero;
  Duration get ecart => _ecart;

  /// Sous ce seuil, c'est le temps de réponse du réseau, pas un mauvais réglage.
  static const tolerance = Duration(seconds: 2);

  void regler(Duration mesure) {
    if (mesure.abs() < tolerance) {
      _ecart = Duration.zero;
    } else if ((mesure - _ecart).abs() >= tolerance) {
      _ecart = mesure;
    }
  }

  @override
  DateTime maintenant() => source.maintenant().subtract(_ecart);
}
