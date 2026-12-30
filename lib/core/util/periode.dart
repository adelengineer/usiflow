/// Période d'une recherche par date : un mois, une année ou « du … au … » (jours locaux).
class Periode {
  const Periode._(this.debut, this.finExclue, this.genre);

  Periode.mois(int annee, int mois) : this._(DateTime(annee, mois), DateTime(annee, mois + 1), GenrePeriode.mois);
  Periode.annee(int annee) : this._(DateTime(annee), DateTime(annee + 1), GenrePeriode.annee);

  /// Du [premier] au [dernier] jour compris.
  Periode.jours(DateTime premier, DateTime dernier)
    : this._(
        DateTime(premier.year, premier.month, premier.day),
        DateTime(dernier.year, dernier.month, dernier.day + 1),
        GenrePeriode.jours,
      );

  /// Minuit local du premier jour.
  final DateTime debut;

  /// Minuit local du lendemain du dernier jour.
  final DateTime finExclue;
  final GenrePeriode genre;

  DateTime get dernierJour => DateTime(finExclue.year, finExclue.month, finExclue.day - 1);

  /// Bornes telles que les dates sont enregistrées (texte ISO, UTC).
  String get sqlDebut => debut.toUtc().toIso8601String();
  String get sqlFin => finExclue.toUtc().toIso8601String();

  bool contient(DateTime d) {
    final l = d.toLocal();
    return !l.isBefore(debut) && l.isBefore(finExclue);
  }

  @override
  bool operator ==(Object other) => other is Periode && other.debut == debut && other.finExclue == finExclue && other.genre == genre;

  @override
  int get hashCode => Object.hash(debut, finExclue, genre);
}

enum GenrePeriode { mois, annee, jours }
