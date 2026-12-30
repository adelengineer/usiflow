import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../acces.dart';
import '../../core/security/hachage.dart';
import '../../core/util/horloge.dart';
import '../../data/db/database.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/clients_repository.dart';
import '../../data/repositories/commandes_repository.dart';
import '../../data/repositories/flux_repository.dart';
import '../../data/repositories/historique_repository.dart';
import '../../data/repositories/journee_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/machines_repository.dart';
import '../../data/repositories/parametres_repository.dart';
import '../../data/repositories/roles_repository.dart';
import '../../data/repositories/utilisateurs_repository.dart';
import 'demo_grande.dart';

/// Mode Démo : un atelier fictif complet (clients, machines, ouvriers, pièces à
/// toutes les étapes, pointages, arrêts) pour découvrir UsiFlow sans rien saisir.
///
/// Tout passe par les mêmes règles que l'utilisation réelle (repositories).
/// Les numéros sont « DEMO-… » : la numérotation réelle (CMD-…) n'est jamais consommée.
/// Les lignes créées sont mémorisées pour être retirées d'un clic (suppression logique,
/// propagée aux téléphones par la synchronisation).
class DemoService {
  DemoService(this.db, {Hachage? hachage, Horloge? horloge, this.dossierPlans})
    : hachage = hachage ?? const Hachage(),
      horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;

  /// Dossier des plans (PDF de la grande démo) ; null = plans en base seulement.
  final Directory? dossierPlans;
  final Hachage hachage;
  final Horloge horloge;

  /// Clé `parametre` : {table: [ids]} des lignes de démonstration.
  static const cle = 'demo_donnees';
  static const appareil = 'demo';

  /// Le même code pour TOUS les comptes de démonstration (affiché dans l'écran) :
  /// on passe d'un rôle à l'autre pour essayer. PIN sur téléphone, mot de passe sur PC.
  static const pinOuvriers = '1111';
  static const motDePasse = 'demo1234';

  /// Comptes du bureau, les mêmes dans les deux démos : un par rôle.
  static const comptesBureau = [
    (nom: 'Rachid Hamidi', identifiant: 'demo.chef', fonction: 'Chef d\'atelier', role: 'responsable'),
    (nom: 'Nadia Ouali', identifiant: 'demo.methodes', fonction: 'Ingénieur méthodes', role: 'ingenieur'),
    (nom: 'Sofiane Rahmani', identifiant: 'demo.achats', fonction: 'Acheteur', role: 'achats'),
    (nom: 'Amel Bensalem', identifiant: 'demo.controle', fonction: 'Contrôleuse qualité', role: 'controle'),
    (nom: 'Samia Kaci', identifiant: 'demo.compta', fonction: 'Comptable', role: 'facturation'),
    (nom: 'Mourad Tebbal', identifiant: 'demo.livraison', fonction: 'Magasinier', role: 'livraison'),
  ];

  /// Démo : chacun ouvre son écran sur téléphone et peut y agir (le reste, comme son rôle).
  static AccesPersonne accesTelephone(String role) => AccesPersonne(
    telephone: switch (role) {
      'responsable' => const {EcranTelephone.affectation: Niveau.modifier},
      'ingenieur' => const {EcranTelephone.preparation: Niveau.modifier},
      'achats' => const {EcranTelephone.achats: Niveau.modifier},
      'controle' => const {EcranTelephone.controle: Niveau.modifier},
      'livraison' => const {EcranTelephone.livraison: Niveau.modifier},
      _ => const {},
    },
  );

  /// Identifiant libre : une démo retirée puis rechargée garde ses anciens comptes (supprimés) en base.
  static Future<String> identifiantLibre(AppDatabase db, String souhaite) async {
    final pris = {
      for (final r in await db.customSelect('SELECT identifiant FROM utilisateur WHERE identifiant IS NOT NULL').get())
        r.read<String>('identifiant'),
    };
    var ident = souhaite;
    for (var i = 2; pris.contains(ident); i++) {
      ident = '$souhaite$i';
    }
    return ident;
  }

  /// Comptes de démonstration du bureau, à proposer sur l'écran de connexion du PC.
  Stream<List<Utilisateur>> surveillerComptes() =>
      (db.select(db.utilisateurs)
            ..where((u) => u.appareilOrigine.equals(appareil) & u.identifiant.isNotNull() & u.actif.equals(true) & u.supprime.equals(false))
            ..orderBy([(u) => OrderingTerm.asc(u.createdAt), (u) => OrderingTerm.asc(u.identifiant)]))
          .watch();

  Future<bool> estChargee() async {
    final r = await (db.select(db.parametres)..where((p) => p.cle.equals(cle))).getSingleOrNull();
    if (r == null) return false;
    final v = jsonDecode(r.valeur);
    return v is Map && v.isNotEmpty;
  }

  /// Seuil au-delà duquel la démo chargée est la « grande démo ».
  static const seuilGrande = 100;

  /// Nombre de commandes de démonstration actuellement chargées.
  Future<int> nombreCommandes() async =>
      (await db
              .customSelect(
                "SELECT COUNT(*) AS n FROM commande WHERE supprime = 0 AND appareil_origine = ?1",
                variables: [Variable.withString(appareil)],
              )
              .getSingle())
          .read<int>('n');

  Future<void> charger({String suffixe = 'démo'}) async {
    if (await estChargee()) return;
    final reel = horloge.maintenant();
    // Horloge propre à la démo : l'histoire commence 6 h avant maintenant.
    final h = HorlogeFixe(reel.subtract(const Duration(hours: 6)));
    const acteurSys = Acteur(appareilId: appareil);
    final historique = HistoriqueRepository(db, horloge: h);
    final roles = RolesRepository(db, historique, horloge: h);
    final utilisateurs = UtilisateursRepository(db, historique, roles, hachage: hachage, horloge: h);
    final clients = ClientsRepository(db, historique, horloge: h);
    final machines = MachinesRepository(db, historique, horloge: h);
    final commandes = CommandesRepository(db, historique, horloge: h);
    final flux = FluxRepository(db, historique, horloge: h);
    final atelier = AtelierRepository(db, historique, flux, horloge: h);
    final journee = JourneeRepository(db, historique, horloge: h);
    final listes = ListesRepository(db, historique);

    Future<String> role(String modele) async =>
        (await (db.select(db.roles)..where((r) => r.modele.equals(modele) & r.supprime.equals(false))).get()).first.id;

    // --- Personnes
    final roleOuvrier = await role('ouvrier');
    Future<String> ouvrier(String nom) => utilisateurs.creer(
      SaisieUtilisateur(nom: '$nom ($suffixe)', pin: pinOuvriers, roleIds: {roleOuvrier}),
      acteur: acteurSys,
    );
    final karim = await ouvrier('Karim');
    final yacine = await ouvrier('Yacine');
    final samir = await ouvrier('Samir');
    final bureau = <String, String>{};
    for (final x in comptesBureau) {
      bureau[x.role] = await utilisateurs.creer(
        SaisieUtilisateur(
          nom: '${x.nom} ($suffixe)',
          identifiant: await identifiantLibre(db, x.identifiant),
          motDePasse: motDePasse,
          pin: pinOuvriers,
          fonction: x.fonction,
          roleIds: {await role(x.role)},
        ),
        acteur: acteurSys,
      );
      await utilisateurs.definirAcces(bureau[x.role]!, accesTelephone(x.role), acteur: acteurSys);
    }
    final resp = Acteur(utilisateurId: bureau['responsable'], appareilId: appareil);

    // --- Machines
    final tourCn = await machines.creer(
      SaisieMachine(nom: 'Tour CN 1 ($suffixe)', type: 'Tour CN', ouvrierIds: {karim, samir}),
      acteur: resp,
    );
    final fraiseuse = await machines.creer(
      SaisieMachine(nom: 'Fraiseuse 3 axes ($suffixe)', type: 'Fraiseuse CN', ouvrierIds: {yacine}),
      acteur: resp,
    );
    final tourConv = await machines.creer(
      SaisieMachine(nom: 'Tour conventionnel ($suffixe)', type: 'Tour', ouvrierIds: {samir, karim}),
      acteur: resp,
    );

    // --- Clients
    final meca = await clients.creer(
      SaisieClient(societe: 'SARL Méca Blida ($suffixe)', telephone: '0555 00 00 01'),
      acteur: resp,
    );
    final hydro = await clients.creer(
      SaisieClient(societe: 'EURL Hydro Mitidja ($suffixe)', telephone: '0661 00 00 02'),
      acteur: resp,
    );
    final agri = await clients.creer(
      SaisieClient(societe: 'Agri Pièces ($suffixe)', telephone: '0770 00 00 03'),
      acteur: resp,
    );

    final jour = DateTime(reel.toLocal().year, reel.toLocal().month, reel.toLocal().day);
    // Les numéros DEMO-… d'une démo retirée restent en base (suppression logique) : on continue après.
    var n = (await db.customSelect("SELECT COUNT(*) AS n FROM commande WHERE numero LIKE 'DEMO-%'").getSingle()).read<int>('n');
    Future<String> piece(
      String clientId,
      String designation,
      int quantite, {
      int delaiJours = 7,
      String priorite = 'normale',
      String? brut,
    }) async {
      n++;
      // Une seule transaction : la numérotation du Serveur ne peut pas passer entre deux.
      return db.transaction(() async {
        final cmd = await commandes.creer(
          SaisieCommande(
            clientId: clientId,
            dateCommande: jour.subtract(const Duration(days: 8)).toUtc(),
            delai: jour.add(Duration(days: delaiJours, hours: 17)).toUtc(),
            lignes: [SaisieLigne(designation: designation, quantite: quantite, priorite: priorite, brut: brut)],
          ),
          acteur: resp,
          surServeur: false,
        );
        final numero = 'DEMO-${jour.year}-${n.toString().padLeft(3, '0')}';
        await (db.update(db.commandes)..where((c) => c.id.equals(cmd))).write(CommandesCompanion(numero: Value(numero)));
        final pieceId = (await commandes.pieces(cmd)).single.id;
        await (db.update(db.pieces)..where((p) => p.id.equals(pieceId))).write(PiecesCompanion(numero: Value('$numero-01')));
        return pieceId;
      });
    }

    Future<void> jusquaFabrication(String p, String operation, String typeMachine, {String? brut, double? minutes}) async {
      await flux.avancer(p, acteur: resp);
      await flux.definirPreparation(
        p,
        operations: [(description: operation, typeMachine: typeMachine)],
        minutesEstimees: [minutes],
        brut: brut,
        acteur: resp,
      );
      await flux.avancer(p, acteur: resp);
      await flux.confirmerAchat(p, quantite: 5, fournisseur: 'Métaux Démo', acteur: resp);
    }

    final motifs = await listes.motifs(TypeMotif.pause);
    String motif(int i) => motifs[i.clamp(0, motifs.length - 1)].id;

    // Journées des ouvriers
    for (final o in [karim, yacine, samir]) {
      await journee.commencerJournee(
        o,
        acteur: Acteur(utilisateurId: o, appareilId: appareil),
      );
      h.avancer(const Duration(minutes: 4));
    }
    Acteur ouv(String id) => Acteur(utilisateurId: id, appareilId: appareil);

    // 1. Pièce terminée, contrôlée, prête à livrer
    final p1 = await piece(meca, 'Pignon Z24 m2', 20, delaiJours: 1);
    await jusquaFabrication(p1, 'Tournage + taillage', 'Tour CN', brut: 'Ø60 × 30', minutes: 6);
    final a1 = await atelier.affecter(pieceId: p1, machineId: tourCn, ouvrierId: karim, acteur: resp);
    await atelier.debut(a1, acteur: ouv(karim));
    h.avancer(const Duration(minutes: 70));
    await atelier.pause(a1, motifId: motif(2), acteur: ouv(karim));
    h.avancer(const Duration(minutes: 15));
    await atelier.debut(a1, acteur: ouv(karim));
    h.avancer(const Duration(minutes: 50));
    await atelier.fin(a1, quantite: 20, acteur: ouv(karim));
    await flux.enregistrerControle(p1, quantiteControlee: 20, acteur: resp);

    // 2. Pièce au contrôle
    final p2 = await piece(hydro, 'Douille bronze Ø35', 12, delaiJours: 3);
    await jusquaFabrication(p2, 'Alésage', 'Tour', brut: 'Ø40 × 50', minutes: 8);
    final a2 = await atelier.affecter(pieceId: p2, machineId: tourConv, ouvrierId: samir, acteur: resp);
    await atelier.debut(a2, acteur: ouv(samir));
    h.avancer(const Duration(minutes: 55));
    await atelier.pause(a2, motifId: motif(1), acteur: ouv(samir));
    h.avancer(const Duration(minutes: 25));
    await atelier.debut(a2, acteur: ouv(samir));
    h.avancer(const Duration(minutes: 35));
    await atelier.fin(a2, quantite: 12, acteur: ouv(samir));

    // 3. Pièces à l'étape Commande, Préparation, Achats
    await piece(agri, 'Bride Ø120', 4, delaiJours: 10);
    final p4 = await piece(meca, 'Arbre cannelé', 6, delaiJours: 12);
    await flux.avancer(p4, acteur: resp);
    final p5 = await piece(hydro, 'Support moteur', 8, delaiJours: 9);
    await flux.avancer(p5, acteur: resp);
    await flux.definirPreparation(p5, operations: const [(description: 'Fraisage', typeMachine: 'Fraiseuse CN')], acteur: resp);
    await flux.avancer(p5, acteur: resp);

    // 4. Urgente à affecter
    final p6 = await piece(agri, 'Axe Ø40 traité', 10, delaiJours: 2, priorite: 'urgente');
    await jusquaFabrication(p6, 'Tournage', 'Tour CN', brut: 'Ø45 × 120', minutes: 7);

    // 5. En retard, en file sur le tour conventionnel
    final p7 = await piece(meca, 'Entretoise Ø30', 30, delaiJours: -1);
    await jusquaFabrication(p7, 'Tournage', 'Tour', brut: 'Ø32 × 1000');
    await atelier.affecter(pieceId: p7, machineId: tourConv, ouvrierId: samir, acteur: resp);

    // 6. Fraiseuse en pause (panne) — 7. Tour CN en marche (chrono qui tourne)
    final p8 = await piece(hydro, 'Plaque de fixation', 15, delaiJours: 4);
    await jusquaFabrication(p8, 'Fraisage + perçage', 'Fraiseuse CN', brut: 'Plat 80 × 20', minutes: 5);
    final a8 = await atelier.affecter(pieceId: p8, machineId: fraiseuse, ouvrierId: yacine, acteur: resp);
    final p9 = await piece(agri, 'Moyeu de roue', 8, delaiJours: 5);
    await jusquaFabrication(p9, 'Tournage', 'Tour CN', brut: 'Ø110 × 70', minutes: 4);
    final a9 = await atelier.affecter(pieceId: p9, machineId: tourCn, ouvrierId: karim, acteur: resp);

    h.valeur = reel.subtract(const Duration(minutes: 95));
    await atelier.debut(a8, acteur: ouv(yacine));
    h.avancer(const Duration(minutes: 50));
    await atelier.pause(a8, motifId: motif(0), acteur: ouv(yacine));
    h.valeur = reel.subtract(const Duration(minutes: 38));
    await atelier.debut(a9, acteur: ouv(karim));

    await _memoriser();
  }

  /// « Grande démo » (test de charge) : 32 machines, 46 personnes, 520 commandes sur
  /// 46 jours ouvrés, toutes les étapes jusqu'à l'archive. [progression] : jours faits / total.
  /// Si une démo (petite ou grande) est déjà chargée, elle est d'abord retirée : la grande
  /// démo la remplace.
  Future<void> chargerGrande({void Function(int fait, int total)? progression}) async {
    if (await estChargee()) await retirer();
    try {
      await SimulationGrandeDemo(
        db,
        hachage: hachage,
        reel: horloge.maintenant(),
        dossierPlans: dossierPlans,
        progression: progression,
      ).executer();
    } finally {
      // Même en cas d'erreur, tout ce qui a été créé reste retirable d'un clic.
      await _memoriser();
    }
  }

  /// Mémorise tout ce qui a été créé (marqué par l'appareil « demo »).
  Future<void> _memoriser() async {
    final lignes = <String, List<String>>{};
    for (final t in tablesSynchronisees) {
      final ids = await db
          .customSelect('SELECT id FROM "$t" WHERE appareil_origine = ?1', variables: [Variable.withString(appareil)])
          .get();
      if (ids.isNotEmpty) lignes[t] = [for (final r in ids) r.read<String>('id')];
    }
    await _ecrire(lignes);
  }

  /// Retire toutes les données de démonstration (suppression logique, synchronisée).
  Future<int> retirer() => db.transaction(() async {
    final r = await (db.select(db.parametres)..where((p) => p.cle.equals(cle))).getSingleOrNull();
    if (r == null) return 0;
    final v = jsonDecode(r.valeur);
    if (v is! Map) return 0;
    final now = horloge.maintenant().toIso8601String();
    final demo = <String, Set<String>>{
      for (final e in v.entries)
        if (tablesSynchronisees.contains(e.key)) e.key as String: (e.value as List).cast<String>().toSet(),
    };
    await _completer(demo);
    var total = 0;
    for (final e in demo.entries) {
      final ids = e.value.toList();
      for (var i = 0; i < ids.length; i += 500) {
        final lot = ids.sublist(i, (i + 500).clamp(0, ids.length));
        final marques = List.filled(lot.length, '?').join(',');
        total += await db.customUpdate(
          'UPDATE "${e.key}" SET supprime = 1, updated_at = ? WHERE id IN ($marques)',
          variables: [Variable.withString(now), for (final id in lot) Variable.withString(id)],
          updates: db.allTables.toSet(),
          updateKind: UpdateKind.update,
        );
      }
    }
    await _ecrire(const {});
    return total;
  });

  /// Travail fait sur une ligne de démo (affecter une pièce de démo, la pointer, réviser
  /// un devis de démo…) : retiré avec elle, même s'il a été saisi sur un vrai appareil.
  static const _suitLaDemo = {
    'operation',
    'affectation',
    'pointage',
    'transfert_operation',
    'controle',
    'mesure',
    'fiche_imprimee',
    'commentaire',
    'notification',
    'plan',
    'achat',
    'mouvement_stock',
    'sous_traitance',
    'tarification',
    'devis',
    'devis_ligne',
  };
  static const _travailDemo = {'commande', 'piece', 'lot', 'operation', 'affectation', 'devis', 'achat', 'sous_traitance'};

  /// Complète la liste à retirer, puis en enlève ce qu'une vraie donnée utilise encore :
  /// 1. le travail fait sur une ligne de démo part avec elle ([_suitLaDemo]) ;
  /// 2. une ligne encore utilisée par une donnée qui reste (la vraie commande d'un client de
  ///    démo, une vraie pièce sur une machine de démo…) n'est pas retirée, de proche en
  ///    proche : jamais une commande de l'utilisateur ne pointe vers un client caché, et
  ///    aucune commande, pièce, BL ou paiement de l'utilisateur n'est supprimé.
  Future<void> _completer(Map<String, Set<String>> retirer) async {
    final liens = <(String enfant, String colonne, String parent)>[];
    for (final t in tablesSynchronisees) {
      for (final fk in await db.customSelect('PRAGMA foreign_key_list("$t")').get()) {
        if (fk.read<String?>('to') != 'id') continue;
        liens.add((t, fk.read<String>('from'), fk.read<String>('table')));
      }
    }
    // Liens sans clé étrangère déclarée : nouvelle version d'un devis.
    liens.add(('devis', 'remplace_id', 'devis'));
    Future<List<(String, String)>> references(String enfant, String colonne) async => [
      for (final r
          in await db.customSelect('SELECT id, "$colonne" AS ref FROM "$enfant" WHERE "$colonne" IS NOT NULL AND supprime = 0').get())
        (r.read<String>('id'), r.read<String>('ref')),
    ];

    var change = true;
    while (change) {
      change = false;
      for (final (enfant, colonne, parent) in liens) {
        if (!_suitLaDemo.contains(enfant) || !_travailDemo.contains(parent)) continue;
        final parents = retirer[parent];
        if (parents == null || parents.isEmpty) continue;
        final cible = retirer.putIfAbsent(enfant, () => <String>{});
        for (final (id, ref) in await references(enfant, colonne)) {
          if (parents.contains(ref) && cible.add(id)) change = true;
        }
      }
    }
    change = true;
    while (change) {
      change = false;
      for (final (enfant, colonne, parent) in liens) {
        final candidats = retirer[parent];
        if (candidats == null || candidats.isEmpty) continue;
        final partants = retirer[enfant] ?? const <String>{};
        for (final (id, ref) in await references(enfant, colonne)) {
          if (!partants.contains(id) && candidats.remove(ref)) change = true;
        }
      }
    }
  }

  Future<void> _ecrire(Map<String, List<String>> lignes) =>
      ParametresRepository(db, horloge: horloge).ecrire(cle, lignes, appareilId: appareil);
}
