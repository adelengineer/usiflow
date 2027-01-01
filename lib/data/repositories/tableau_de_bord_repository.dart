import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import 'flux_repository.dart';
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
    this.messages = 0,
    this.pointagesAVerifier = 0,
    this.sousTraitance = 0,
    this.controlesAtelier = 0,
    this.achatsAlertes = 0,
    this.chequesEchus = 0,
    this.preparation = 0,
    this.controle = 0,
    this.tarification = 0,
    this.livraison = 0,
  });
  final int aAffecter;
  final int rejetees;
  final int enRetard;
  final int tempsAVerifier;
  final int matiereNonAchetee;
  final int fichesNonRendues;

  /// Pointages hors horaires ou déclarés de mémoire (écran Journée).
  final int pointagesAVerifier;

  /// Lots à envoyer chez un sous-traitant + retours en retard.
  final int sousTraitance;

  /// Messages de l'atelier à lire / problèmes ouverts.
  final int messages;

  /// 1ères pièces à valider + contrôles après une opération.
  final int controlesAtelier;

  /// Livraisons fournisseur en retard + machines arrêtées sur « manque matière ».
  final int achatsAlertes;

  /// Y4 — chèques reçus dont l'échéance est arrivée, pas encore encaissés.
  final int chequesEchus;

  /// Pièces qui attendent à ces étapes (pastilles du menu).
  final int preparation, controle, tarification, livraison;

  /// Mêmes nombres que la liste « À affecter » de l'écran Affectation (opérations suivantes
  /// et quantités restantes comprises), au lieu du seul compte des pièces sans machine.
  CompteursAFaire avecListe({required int aAffecter, required int rejetees}) => CompteursAFaire(
    aAffecter: aAffecter,
    rejetees: rejetees,
    enRetard: enRetard,
    tempsAVerifier: tempsAVerifier,
    matiereNonAchetee: matiereNonAchetee,
    fichesNonRendues: fichesNonRendues,
    messages: messages,
    pointagesAVerifier: pointagesAVerifier,
    sousTraitance: sousTraitance,
    controlesAtelier: controlesAtelier,
    achatsAlertes: achatsAlertes,
    chequesEchus: chequesEchus,
    preparation: preparation,
    controle: controle,
    tarification: tarification,
    livraison: livraison,
  );
}

/// Requêtes du tableau de bord, limitées aux pièces ACTIVES (index sur statut et étape).
class TableauDeBordRepository {
  TableauDeBordRepository(this.db, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final Horloge horloge;

  Stream<CompteursAFaire> surveillerCompteurs() {
    // En retard = la journée du délai est terminée (heure locale).
    final maintenant = debutJourLocal(horloge.maintenant()).toIso8601String();
    return db
        .customSelect(
          '''
SELECT
  -- En Fabrication, sans aucune affectation en file ou en cours
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'fabrication'
     AND NOT EXISTS (SELECT 1 FROM operation o JOIN affectation a ON a.operation_id = o.id
                     WHERE o.piece_id = p.id AND a.supprime = 0 AND a.statut IN ('en_file','en_cours'))
     AND NOT EXISTS (SELECT 1 FROM operation oe WHERE oe.piece_id = p.id AND oe.supprime = 0 AND oe.externe = 1
       AND oe.ordre = (SELECT MIN(o3.ordre) FROM operation o3 WHERE o3.piece_id = p.id AND o3.supprime = 0 AND o3.statut <> 'terminee'))) AS a_affecter,
  -- Dernier contrôle non conforme, pas encore réaffectée
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active'
     AND (SELECT c.resultat FROM controle c WHERE c.piece_id = p.id AND c.supprime = 0 AND c.type = 'final' ORDER BY c.date DESC LIMIT 1) = 'non_conforme'
     AND NOT EXISTS (SELECT 1 FROM operation o JOIN affectation a ON a.operation_id = o.id
                     WHERE o.piece_id = p.id AND a.retouche = 1 AND a.supprime = 0 AND a.statut IN ('en_file','en_cours'))) AS rejetees,
  -- Délai dépassé et pas encore livrée
  (SELECT COUNT(*) FROM piece p JOIN commande c ON c.id = p.commande_id
     WHERE p.supprime = 0 AND p.statut = 'active' AND IFNULL(p.delai, c.delai) < ?1
       AND p.etape_actuelle NOT IN ('livraison','paiement','archive')) AS en_retard,
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.temps_non_saisi = 1) AS temps_a_verifier,
  (SELECT COUNT(*) FROM pointage pt WHERE pt.supprime = 0 AND pt.a_verifier = 1) AS pointages_a_verifier,
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'achats') AS matiere,
  (SELECT COUNT(*) FROM fiche_imprimee f JOIN piece p ON p.id = f.piece_id
     WHERE f.supprime = 0 AND f.statut = 'en_attente' AND p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'fabrication'
       -- Comme l'écran Saisie : seulement les travaux encore en file ou en cours sur une machine active.
       AND EXISTS (SELECT 1 FROM affectation a JOIN machine m ON m.id = a.machine_id
         WHERE a.id = f.affectation_id AND a.supprime = 0 AND a.statut IN ('en_file','en_cours') AND m.supprime = 0 AND m.actif = 1)) AS fiches,
  -- Sous-traitance : opération externe en cours avec des pièces à envoyer, + retours en retard
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'fabrication'
     AND EXISTS (SELECT 1 FROM operation oe WHERE oe.piece_id = p.id AND oe.supprime = 0 AND oe.externe = 1
       AND oe.ordre = (SELECT MIN(o3.ordre) FROM operation o3 WHERE o3.piece_id = p.id AND o3.supprime = 0 AND o3.statut <> 'terminee'))
     -- Parties (sauf refusées) : il en reste à envoyer après un envoi partiel.
     AND (SELECT IFNULL(SUM(st.quantite - st.quantite_rejetee), 0) FROM sous_traitance st JOIN operation oe ON oe.id = st.operation_id
          WHERE oe.piece_id = p.id AND st.supprime = 0 AND st.statut <> 'annule' AND oe.externe = 1
            AND oe.ordre = (SELECT MIN(o3.ordre) FROM operation o3 WHERE o3.piece_id = p.id AND o3.supprime = 0 AND o3.statut <> 'terminee'))
         < IFNULL(p.quantite_lancee, p.quantite) + p.quantite_a_refaire)
   + (SELECT COUNT(*) FROM sous_traitance st WHERE st.supprime = 0 AND st.statut = 'envoye' AND st.retour_prevu IS NOT NULL
       AND julianday(st.retour_prevu) < julianday(?1)) AS sous_traitance,
  (SELECT COUNT(*) FROM notification n WHERE n.supprime = 0 AND n.destinataire_id IS NULL
     AND ((n.type = 'probleme' AND n.statut = 'ouvert') OR (n.type <> 'probleme' AND n.lu = 0))) AS messages,
  (SELECT COUNT(*) FROM affectation a WHERE a.supprime = 0 AND a.premiere_statut = 'attente' AND a.statut IN ('en_file','en_cours'))
   + (SELECT COUNT(*) ${FluxRepository.sqlFromControlesIntermediaires}) AS controles_atelier,
  (SELECT COUNT(*) FROM achat ac WHERE ac.supprime = 0 AND ac.statut = 'commande' AND ac.date_livraison_prevue IS NOT NULL
     AND julianday(ac.date_livraison_prevue) < julianday(?1))
   + (SELECT COUNT(*) FROM affectation a
     JOIN pointage pt ON pt.id = (SELECT x.id FROM pointage x WHERE x.affectation_id = a.id AND x.supprime = 0 ORDER BY x.horodatage DESC LIMIT 1)
     JOIN motif mo ON mo.id = pt.motif_pause_id
     WHERE a.supprime = 0 AND a.statut = 'en_cours' AND pt.type = 'pause' AND mo.code = 'manque_matiere') AS achats_alertes,
  (SELECT COUNT(*) FROM paiement pa WHERE pa.supprime = 0 AND pa.statut = 'valide' AND pa.mode = 'cheque' AND pa.cheque_statut = 'recu'
     AND julianday(IFNULL(pa.echeance, pa.date)) < julianday(?1) + 1) AS cheques_echus,
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'ingenieur') AS et_preparation,
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'controle') AS et_controle,
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'tarification') AS et_tarification,
  (SELECT COUNT(*) FROM piece p WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'livraison') AS et_livraison''',
          variables: [Variable.withString(maintenant)],
          readsFrom: {
            db.pieces,
            db.commandes,
            db.operations,
            db.affectations,
            db.controles,
            db.pointages,
            db.fichesImprimees,
            db.machines,
            db.notificationsAtelier,
            db.sousTraitances,
            db.achats,
            db.motifs,
            db.paiements,
          },
        )
        .watchSingle()
        .map(
          (r) => CompteursAFaire(
            aAffecter: r.read<int>('a_affecter'),
            rejetees: r.read<int>('rejetees'),
            enRetard: r.read<int>('en_retard'),
            tempsAVerifier: r.read<int>('temps_a_verifier'),
            matiereNonAchetee: r.read<int>('matiere'),
            fichesNonRendues: r.read<int>('fiches'),
            messages: r.read<int>('messages'),
            pointagesAVerifier: r.read<int>('pointages_a_verifier'),
            sousTraitance: r.read<int>('sous_traitance'),
            controlesAtelier: r.read<int>('controles_atelier'),
            achatsAlertes: r.read<int>('achats_alertes'),
            chequesEchus: r.read<int>('cheques_echus'),
            preparation: r.read<int>('et_preparation'),
            controle: r.read<int>('et_controle'),
            tarification: r.read<int>('et_tarification'),
            livraison: r.read<int>('et_livraison'),
          ),
        );
  }

  Stream<List<Machine>> surveillerMachines() =>
      (db.select(db.machines)
            ..where((m) => m.supprime.equals(false) & m.actif.equals(true))
            ..orderBy([(m) => OrderingTerm.asc(m.nom)]))
          .watch();

  /// Premiers pas faits par l'atelier lui-même (la démo ne compte pas).
  Stream<PremiersPas> surveillerPremiersPas() => db
      .customSelect(
        """
SELECT
  EXISTS(SELECT 1 FROM parametre WHERE cle IN ('adresse_atelier', 'telephone_atelier') AND IFNULL(valeur, '') NOT IN ('', 'null', '""')) AS entreprise,
  EXISTS(SELECT 1 FROM machine WHERE supprime = 0 AND actif = 1 AND IFNULL(appareil_origine, '') <> 'demo') AS machines,
  (SELECT COUNT(*) FROM utilisateur WHERE supprime = 0 AND actif = 1 AND IFNULL(appareil_origine, '') <> 'demo') > 1 AS utilisateurs,
  EXISTS(SELECT 1 FROM appareil WHERE supprime = 0 AND type = 'telephone') AS telephone,
  EXISTS(SELECT 1 FROM commande WHERE supprime = 0 AND IFNULL(appareil_origine, '') <> 'demo') AS commande,
  EXISTS(SELECT 1 FROM parametre WHERE cle = '${PremiersPas.cleMasque}' AND valeur = 'true') AS masque""",
        readsFrom: {db.parametres, db.machines, db.utilisateurs, db.appareils, db.commandes},
      )
      .watchSingle()
      .map(
        (r) => PremiersPas(
          entreprise: r.read<bool>('entreprise'),
          machines: r.read<bool>('machines'),
          utilisateurs: r.read<bool>('utilisateurs'),
          telephone: r.read<bool>('telephone'),
          commande: r.read<bool>('commande'),
          masque: r.read<bool>('masque'),
        ),
      );

  /// L'atelier a saisi ses propres données (client ou commande hors démo).
  Stream<bool> surveillerDonneesReelles() => db
      .customSelect(
        "SELECT EXISTS(SELECT 1 FROM commande WHERE supprime = 0 AND IFNULL(appareil_origine, '') <> 'demo') "
        "OR EXISTS(SELECT 1 FROM client WHERE supprime = 0 AND IFNULL(appareil_origine, '') <> 'demo') AS r",
        readsFrom: {db.commandes, db.clients},
      )
      .watchSingle()
      .map((r) => r.read<bool>('r'))
      .distinct();
}

/// Carte « Bien démarrer » d'un PC neuf.
class PremiersPas {
  const PremiersPas({
    required this.entreprise,
    required this.machines,
    required this.utilisateurs,
    required this.telephone,
    required this.commande,
    required this.masque,
  });
  static const cleMasque = 'bien_demarrer_masque';

  final bool entreprise, machines, utilisateurs, telephone, commande;

  /// L'utilisateur a caché la carte (atelier sans téléphone, par exemple).
  final bool masque;

  int get faites => [entreprise, machines, utilisateurs, telephone, commande].where((x) => x).length;
  bool get afficher => !masque && faites < 5;
}
