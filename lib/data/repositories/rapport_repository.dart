import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import 'historique_repository.dart';
import 'journee_repository.dart';
import 'performance_repository.dart';
import 'suivi_repository.dart';

/// Contenu du rapport hebdomadaire du patron (une semaine, du lundi au dimanche).
class RapportSemaine {
  const RapportSemaine({
    required this.debut,
    required this.fin,
    required this.commandesRecues,
    required this.piecesCommandees,
    required this.blEmis,
    required this.piecesLivrees,
    required this.montantLivreHt,
    required this.encaisse,
    required this.piecesControlees,
    required this.piecesRejetees,
    required this.enRetard,
    required this.arrets,
    required this.trs,
  });
  final DateTime debut;
  final DateTime fin;
  final int commandesRecues;
  final int piecesCommandees;
  final int blEmis;
  final int piecesLivrees;

  /// DA HT, prix figés sur les BL de la semaine.
  final double montantLivreHt;

  /// DA, paiements valides enregistrés dans la semaine.
  final double encaisse;
  final int piecesControlees;
  final int piecesRejetees;

  /// Pièces en retard à la fin de la période (ou maintenant si la semaine est en cours).
  final List<PieceSuivi> enRetard;
  final ArretsDuJour arrets;
  final List<TrsMachine> trs;
}

class RapportRepository {
  RapportRepository(this.db, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final Horloge horloge;

  /// Lundi 00:00 (heure locale) de la semaine qui contient [jour].
  static DateTime lundi(DateTime jour) {
    final l = jour.toLocal();
    return DateTime(l.year, l.month, l.day - (l.weekday - DateTime.monday));
  }

  Future<RapportSemaine> semaine(DateTime jour) async {
    final lun = lundi(jour);
    final d = lun.toUtc();
    final f = DateTime(lun.year, lun.month, lun.day + 7).toUtc();
    final vd = Variable.withString(d.toIso8601String());
    final vf = Variable.withString(f.toIso8601String());
    Future<QueryRow> une(String sql) => db.customSelect(sql, variables: [vd, vf]).getSingle();

    final cmd = await une('''
SELECT COUNT(DISTINCT c.id) AS n, COUNT(p.id) AS p FROM commande c LEFT JOIN piece p ON p.commande_id = c.id AND p.supprime = 0
WHERE c.supprime = 0 AND c.date_commande >= ?1 AND c.date_commande < ?2''');
    final liv = await une('''
SELECT COUNT(DISTINCT l.id) AS n, IFNULL(SUM(ll.quantite), 0) AS q, CAST(IFNULL(SUM(ll.quantite * IFNULL(ll.prix_unitaire, 0)), 0)
  - (SELECT IFNULL(SUM(l2.remise), 0) FROM livraison l2 WHERE l2.supprime = 0 AND l2.statut = 'valide' AND l2.date >= ?1 AND l2.date < ?2) AS REAL) AS m
FROM livraison l LEFT JOIN livraison_ligne ll ON ll.livraison_id = l.id AND ll.supprime = 0
WHERE l.supprime = 0 AND l.statut = 'valide' AND l.date >= ?1 AND l.date < ?2''');
    final pay = await une('''
SELECT CAST(IFNULL(SUM(montant), 0) AS REAL) AS m FROM paiement WHERE supprime = 0 AND statut = 'valide'
  AND mode NOT IN ('credit', 'avoir', 'perte') AND date >= ?1 AND date < ?2''');
    final ctl = await une('''
SELECT IFNULL(SUM(quantite_controlee), 0) AS c, IFNULL(SUM(quantite_rejetee), 0) AS r FROM controle
WHERE supprime = 0 AND date >= ?1 AND date < ?2''');

    final maintenant = horloge.maintenant();
    final finEffective = maintenant.isBefore(f) ? maintenant : f;
    final suivi = SuiviRepository(db, horloge: HorlogeFixe(finEffective));
    final retards = (await suivi.surveillerAlertesDelai(joursAvant: 0).first).where((p) => p.delai.isBefore(finEffective)).toList();

    return RapportSemaine(
      debut: d,
      fin: f,
      commandesRecues: cmd.read<int>('n'),
      piecesCommandees: cmd.read<int>('p'),
      blEmis: liv.read<int>('n'),
      piecesLivrees: liv.read<int>('q'),
      montantLivreHt: liv.read<double>('m'),
      encaisse: pay.read<double>('m'),
      piecesControlees: ctl.read<int>('c'),
      piecesRejetees: ctl.read<int>('r'),
      enRetard: retards,
      arrets: await JourneeRepository(db, HistoriqueRepository(db), horloge: horloge).arretsEntre(d, f),
      trs: await PerformanceRepository(db, horloge: horloge).trs(d, f),
    );
  }
}
