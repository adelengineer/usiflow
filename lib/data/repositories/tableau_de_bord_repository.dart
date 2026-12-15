import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import '../../core/util/delais.dart';

/// Compteurs de l'écran « À faire maintenant ».
class CompteursAFaire {
  const CompteursAFaire({
    this.aAffecter = 0,
    this.rejetees = 0,
    this.enRetard = 0,
    this.tempsAVerifier = 0,
    this.matiereNonAchetee = 0,
    this.fichesNonRendues = 0,
  });
  final int aAffecter;
  final int rejetees;
  final int enRetard;
  final int tempsAVerifier;
  final int matiereNonAchetee;
  final int fichesNonRendues;
}

/// Requêtes du tableau de bord, limitées aux pièces ACTIVES (index sur statut et étape).
class TableauDeBordRepository {
  TableauDeBordRepository(this.db, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final Horloge horloge;

  Stream<CompteursAFaire> surveillerCompteurs() {
    // En retard = la journée du délai est terminée (heure locale).
    final maintenant = debutJourLocal(horloge.maintenant()).toIso8601String();
    return db.customSelect(
      '''
SELECT
  -- En Fabrication, sans aucune affectation en file ou en cours
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'fabrication'
     AND NOT EXISTS (SELECT 1 FROM operation o JOIN affectation a ON a.operation_id = o.id
                     WHERE o.piece_id = p.id AND a.supprime = 0 AND a.statut IN ('en_file','en_cours'))) AS a_affecter,
  -- Dernier contrôle non conforme, pas encore réaffectée
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active'
     AND (SELECT c.resultat FROM controle c WHERE c.piece_id = p.id AND c.supprime = 0 AND c.type = 'final' ORDER BY c.date DESC LIMIT 1) = 'non_conforme'
     AND NOT EXISTS (SELECT 1 FROM operation o JOIN affectation a ON a.operation_id = o.id
                     WHERE o.piece_id = p.id AND a.retouche = 1 AND a.supprime = 0 AND a.statut IN ('en_file','en_cours'))) AS rejetees,
  -- Délai dépassé et pas encore livrée
  (SELECT COUNT(*) FROM piece p JOIN commande c ON c.id = p.commande_id
     WHERE p.supprime = 0 AND p.statut = 'active' AND c.delai < ?1
       AND p.etape_actuelle NOT IN ('livraison','paiement','archive')) AS en_retard,
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.temps_non_saisi = 1)
   + (SELECT COUNT(*) FROM pointage pt WHERE pt.supprime = 0 AND pt.a_verifier = 1) AS temps_a_verifier,
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'achats') AS matiere,
  (SELECT COUNT(*) FROM fiche_imprimee f WHERE f.supprime = 0 AND f.statut = 'en_attente') AS fiches''',
      variables: [Variable.withString(maintenant)],
      readsFrom: {db.pieces, db.commandes, db.operations, db.affectations, db.controles, db.pointages, db.fichesImprimees},
    ).watchSingle().map((r) => CompteursAFaire(
          aAffecter: r.read<int>('a_affecter'),
          rejetees: r.read<int>('rejetees'),
          enRetard: r.read<int>('en_retard'),
          tempsAVerifier: r.read<int>('temps_a_verifier'),
          matiereNonAchetee: r.read<int>('matiere'),
          fichesNonRendues: r.read<int>('fiches'),
        ));
  }

  Stream<List<Machine>> surveillerMachines() => (db.select(db.machines)
        ..where((m) => m.supprime.equals(false) & m.actif.equals(true))
        ..orderBy([(m) => OrderingTerm.asc(m.nom)]))
      .watch();
}
