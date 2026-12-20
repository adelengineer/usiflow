/// Horaires de travail de l'atelier (Paramètres → Atelier → Horaires).
///
/// Sert à repérer les pointages oubliés : un temps qui sort des horaires (ex. FIN
/// oubliée le soir, DÉBUT la veille, travail un jour de repos) est marqué
/// « à vérifier » et apparaît dans « À faire maintenant ». Rien n'est corrigé tout
/// seul : le responsable valide ou corrige.
///
/// Heures en temps LOCAL de l'atelier, minutes depuis minuit.
class HorairesTravail {
  const HorairesTravail({
    this.debutMinutes = 8 * 60,
    this.finMinutes = 17 * 60,
    this.pauseDebutMinutes,
    this.pauseFinMinutes,
    this.joursRepos = const {DateTime.friday},
    this.toleranceMinutes = 30,
  });

  /// Paramètres par défaut : 08:00 – 17:00, repos le vendredi, tolérance 30 min, pas
  /// de pause déjeuner imposée (beaucoup d'ateliers laissent tourner la machine).
  static const defaut = HorairesTravail();

  final int debutMinutes;
  final int finMinutes;

  /// Pause déjeuner (optionnelle) : un temps qui la traverse entièrement sans PAUSE
  /// est « à vérifier ».
  final int? pauseDebutMinutes;
  final int? pauseFinMinutes;

  /// Jours de repos (DateTime.monday = 1 … DateTime.sunday = 7).
  final Set<int> joursRepos;
  final int toleranceMinutes;

  /// Clé du paramètre (JSON).
  static const cle = 'horaires_travail';

  Map<String, Object?> toJson() => {
    'debut': _hhmm(debutMinutes),
    'fin': _hhmm(finMinutes),
    'pause_debut': pauseDebutMinutes == null ? null : _hhmm(pauseDebutMinutes!),
    'pause_fin': pauseFinMinutes == null ? null : _hhmm(pauseFinMinutes!),
    'repos': joursRepos.toList()..sort(),
    'tolerance': toleranceMinutes,
  };

  static HorairesTravail depuisJson(Object? j) {
    if (j is! Map) return defaut;
    return HorairesTravail(
      debutMinutes: lireHeure(j['debut']) ?? defaut.debutMinutes,
      finMinutes: lireHeure(j['fin']) ?? defaut.finMinutes,
      pauseDebutMinutes: lireHeure(j['pause_debut']),
      pauseFinMinutes: lireHeure(j['pause_fin']),
      joursRepos: {
        for (final x in (j['repos'] as List? ?? const [DateTime.friday])) (x as num).toInt(),
      },
      toleranceMinutes: (j['tolerance'] as num?)?.toInt() ?? defaut.toleranceMinutes,
    );
  }

  /// « 08:30 » → 510 ; null si invalide.
  static int? lireHeure(Object? v) {
    if (v is! String) return null;
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(v.trim());
    if (m == null) return null;
    final h = int.parse(m.group(1)!), mi = int.parse(m.group(2)!);
    if (h > 23 || mi > 59) return null;
    return h * 60 + mi;
  }

  static String _hhmm(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
  static String formater(int minutes) => _hhmm(minutes);

  int _min(DateTime t) => t.hour * 60 + t.minute;

  /// Un instant (local) est-il dans les horaires (± tolérance) ?
  bool dansHoraires(DateTime local) {
    if (joursRepos.contains(local.weekday)) return false;
    final m = _min(local);
    return m >= debutMinutes - toleranceMinutes && m <= finMinutes + toleranceMinutes;
  }

  /// Intervalle de travail [debut, fin] (local) à vérifier ? Vrai si : jours
  /// différents, jour de repos, début ou fin hors horaires, ou s'il couvre toute la
  /// pause déjeuner (pause oubliée).
  bool aVerifier(DateTime debut, DateTime fin) {
    if (!fin.isAfter(debut)) return false;
    if (debut.year != fin.year || debut.month != fin.month || debut.day != fin.day) return true;
    if (!dansHoraires(debut) || !dansHoraires(fin)) return true;
    final pd = pauseDebutMinutes, pf = pauseFinMinutes;
    if (pd != null && pf != null && pf > pd) {
      if (_min(debut) <= pd && _min(fin) >= pf) return true;
    }
    return false;
  }

  /// Un travail encore ouvert à [maintenant] (local), commencé à [debut] : FIN ou
  /// PAUSE probablement oubliée (commencé un autre jour, ou la journée est finie).
  bool ouvertTropLongtemps(DateTime debut, DateTime maintenant) =>
      debut.year != maintenant.year ||
      debut.month != maintenant.month ||
      debut.day != maintenant.day ||
      _min(maintenant) > finMinutes + toleranceMinutes;
}
