import 'dart:convert';
import 'dart:io';
import 'dart:math';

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
      // Les écrans avec prix : ouverts ici pour les essayer, fermés d'office dans un vrai atelier.
      'responsable' || 'facturation' => const {
        EcranTelephone.tarification: Niveau.modifier,
        EcranTelephone.paiement: Niveau.modifier,
        EcranTelephone.devis: Niveau.modifier,
      },
      'ingenieur' => const {EcranTelephone.preparation: Niveau.modifier},
      'achats' => const {EcranTelephone.achats: Niveau.modifier},
      'controle' => const {EcranTelephone.controle: Niveau.modifier},
      'livraison' => const {EcranTelephone.livraison: Niveau.modifier},
      _ => const {},
    },
  );

  /// Identifiant du compte : le même à chaque chargement. Une démo retirée garde ses comptes
  /// (supprimés) en base : ils rendent leur identifiant. Un compte réel garde le sien.
  static Future<String> identifiantLibre(AppDatabase db, String souhaite, {required DateTime maintenant}) async {
    await (db.update(db.utilisateurs)..where((u) => u.identifiant.equals(souhaite) & u.supprime.equals(true))).write(
      UtilisateursCompanion(identifiant: const Value(null), updatedAt: Value(maintenant)),
    );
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

  /// Nom libre pour une machine, une matière ou un client de démo. Une ligne d'une démo retirée
  /// reste quand une vraie donnée l'utilise (ou porte le même nom) : sans cela, le nom déjà
  /// pris arrêtait le chargement et laissait une démo vide.
  static Future<String> nomLibre(AppDatabase db, String table, String souhaite) async {
    final colonne = table == 'client' ? 'societe' : 'nom';
    final pris = {
      for (final r in await db.customSelect('SELECT "$colonne" AS nom FROM "$table" WHERE supprime = 0').get())
        ClientsRepository.normaliser(r.read<String>('nom')),
    };
    var nom = souhaite;
    for (var i = 2; pris.contains(ClientsRepository.normaliser(nom)); i++) {
      nom = '$souhaite ($i)';
    }
    return nom;
  }

  /// Ligne d'une ancienne démo gardée parce qu'une vraie donnée s'en sert : on la reprend, au
  /// lieu d'en créer une deuxième (« EURL Chiffa (2) »). Modifiée par l'atelier, elle est à lui.
  static Future<String?> dejaLa(AppDatabase db, String table, String nom) async {
    final colonne = table == 'client' ? 'societe' : 'nom';
    for (final r
        in await db
            .customSelect(
              'SELECT id, "$colonne" AS nom FROM "$table" WHERE supprime = 0 AND appareil_origine = ?1',
              variables: [Variable.withString(appareil)],
            )
            .get()) {
      if (ClientsRepository.normaliser(r.read<String>('nom')) == ClientsRepository.normaliser(nom)) return r.read<String>('id');
    }
    return null;
  }

  static Future<String> machine(AppDatabase db, MachinesRepository repo, SaisieMachine s, {required Acteur acteur}) async {
    final ici = await dejaLa(db, 'machine', s.nom);
    if (ici == null) {
      return repo.creer(
        SaisieMachine(
          nom: await nomLibre(db, 'machine', s.nom),
          type: s.type,
          commandeNum: s.commandeNum,
          tauxHoraire: s.tauxHoraire,
          ouvrierIds: s.ouvrierIds,
        ),
        acteur: acteur,
      );
    }
    await repo.modifier(ici, s, acteur: acteur);
    return ici;
  }

  static Future<String> client(
    AppDatabase db,
    ClientsRepository repo,
    SaisieClient Function(String nom) saisie,
    String nom, {
    required Acteur acteur,
  }) async {
    final ici = await dejaLa(db, 'client', nom);
    if (ici == null) return repo.creer(saisie(await nomLibre(db, 'client', nom)), acteur: acteur);
    await repo.modifier(ici, saisie(nom), acteur: acteur);
    return ici;
  }

  /// Dernier numéro DEMO-… utilisé (les lignes retirées gardent le leur) : on continue après.
  static Future<int> dernierNumero(AppDatabase db, String table, String colonne, String prefixe) async {
    final r = await db
        .customSelect(
          'SELECT COUNT(*) AS n, IFNULL(MAX(CAST(substr("$colonne", ?2) AS INTEGER)), 0) AS m FROM "$table" WHERE "$colonne" GLOB ?1',
          // « DEMO-2026-00012 » : le numéro suit le préfixe, l'année et un tiret.
          variables: [Variable.withString('$prefixe[0-9][0-9][0-9][0-9]-*'), Variable.withInt(prefixe.length + 6)],
        )
        .getSingle();
    return max(r.read<int>('n'), r.read<int>('m'));
  }

  /// Comptes de démonstration du bureau, à proposer sur l'écran de connexion du PC.
  /// Reconnus par la liste mémorisée : `appareil_origine` change dès qu'on modifie un compte.
  Stream<List<Utilisateur>> surveillerComptes() => db
      .customSelect(
        "SELECT * FROM utilisateur WHERE identifiant IS NOT NULL AND actif = 1 AND supprime = 0 AND (appareil_origine = ?1 "
        "OR id IN (SELECT e.value FROM parametre p, json_each(p.valeur, '\$.utilisateur') e WHERE p.cle = ?2)) "
        'ORDER BY created_at, identifiant',
        variables: [Variable.withString(appareil), Variable.withString(cle)],
        readsFrom: {db.utilisateurs, db.parametres},
      )
      .asyncMap((r) => db.utilisateurs.mapFromRow(r))
      .watch();

  /// Démo chargée par une version d'avant les comptes par rôle : il manque des comptes du bureau
  /// ou leurs écrans sur téléphone.
  static bool estAncienne(List<Utilisateur> comptes) => comptes.length < comptesBureau.length || comptes.every((u) => u.acces == null);

  /// Remplace la démo présente par la même, à jour.
  Future<void> recharger({String suffixe = 'démo'}) async {
    await retirer();
    await charger(suffixe: suffixe);
  }

  /// Marque écrite au début d'un chargement : application fermée au milieu = démo à recharger.
  static const _enCours = 'chargement_en_cours';

  /// Un seul chargement à la fois (retour sur l'écran pendant un chargement, double clic).
  bool get occupe => _occupe;

  /// Avancement de la grande démo (jours faits, total), lu par l'écran s'il est rouvert.
  (int, int)? avancement;
  bool _occupe = false;

  /// Tout ou rien : une démo qui échoue est retirée, et l'erreur remonte à l'écran.
  Future<void> _seul(Future<void> Function() travail) async {
    if (_occupe) return;
    _occupe = true;
    try {
      await _ecrire(const {_enCours: []});
      try {
        await travail();
        await _memoriser();
      } catch (_) {
        await _memoriser();
        await retirer();
        rethrow;
      }
    } finally {
      _occupe = false;
      avancement = null;
    }
  }

  /// Une démo est notée, mais son chargement s'est arrêté au milieu.
  Future<bool> estIncomplete() async {
    if (_occupe || !await estChargee()) return false;
    final v = jsonDecode((await (db.select(db.parametres)..where((p) => p.cle.equals(cle))).getSingle()).valeur) as Map;
    return v.containsKey(_enCours) || await nombreCommandes() == 0;
  }

  /// Au démarrage du Serveur : ferme les comptes laissés par d'anciennes démos (ouverts une
  /// fois, ils restaient après « Retirer la démo », sans aucun droit). Les comptes de la démo
  /// présente reprennent leur identifiant simple. Renvoie le nombre de comptes fermés.
  Future<int> reparerComptes() => db.transaction(() async {
    if (_occupe) return 0;
    final comptes = await _comptes();
    if (comptes.isEmpty) return 0;
    final garder = <String, String>{};
    if (await estChargee()) {
      // Ordre de création (`rowid`) : le dernier qui a encore son rôle est celui de la démo présente.
      final r = await db
          .customSelect(
            'SELECT u.id, u.identifiant FROM utilisateur u WHERE u.supprime = 0 AND u.actif = 1 AND u.identifiant IS NOT NULL '
            'AND EXISTS (SELECT 1 FROM utilisateur_role l WHERE l.utilisateur_id = u.id AND l.supprime = 0) ORDER BY u.rowid',
          )
          .get();
      for (final x in r) {
        if (comptes.contains(x.read<String>('id'))) garder[_base(x.read<String>('identifiant'))] = x.read<String>('id');
      }
    }
    final n = await _fermer(comptes.difference(garder.values.toSet()));
    final now = horloge.maintenant();
    for (final e in garder.entries) {
      final u = await (db.select(db.utilisateurs)..where((u) => u.id.equals(e.value))).getSingle();
      if (u.identifiant == e.key) continue;
      final libre = await identifiantLibre(db, e.key, maintenant: now);
      if (libre != e.key) continue;
      await (db.update(
        db.utilisateurs,
      )..where((x) => x.id.equals(u.id))).write(UtilisateursCompanion(identifiant: Value(libre), updatedAt: Value(now)));
    }
    return n;
  });

  static String _base(String identifiant) => identifiant.replaceFirst(RegExp(r'\d+$'), '');

  /// Comptes créés par une démo et encore présents (bureau et ouvriers). `appareil_origine` change
  /// quand on modifie le compte : la création, elle, reste dans l'historique.
  Future<Set<String>> _comptes() async => {
    for (final r
        in await db
            .customSelect(
              "SELECT id FROM utilisateur WHERE supprime = 0 AND actif = 1 AND identifiant IS NOT NULL AND (appareil_origine = ?1 OR "
              "(identifiant LIKE 'demo.%' AND id IN (SELECT entite_id FROM historique WHERE entite = 'utilisateur' AND action = 'creation' AND appareil_id = ?1)))",
              variables: [Variable.withString(appareil)],
            )
            .get())
      r.read<String>('id'),
  };

  /// Archive ces comptes et efface leurs accès (mot de passe public « demo1234 »). Jamais le
  /// dernier administrateur.
  Future<int> _fermer(Set<String> ids) async {
    if (ids.isEmpty) return 0;
    final h = HistoriqueRepository(db, horloge: horloge);
    final admins = await UtilisateursRepository(db, h, RolesRepository(db, h)).administrateursActifs();
    if (admins.isNotEmpty && admins.every((a) => ids.contains(a.id))) ids = ids.difference({for (final a in admins) a.id});
    return (db.update(db.utilisateurs)..where((u) => u.id.isIn(ids))).write(
      UtilisateursCompanion(
        actif: const Value(false),
        identifiant: const Value(null),
        motDePasseHash: const Value(null),
        pinHash: const Value(null),
        updatedAt: Value(horloge.maintenant()),
      ),
    );
  }

  Future<bool> estChargee() async {
    final r = await (db.select(db.parametres)..where((p) => p.cle.equals(cle))).getSingleOrNull();
    if (r == null) return false;
    final v = jsonDecode(r.valeur);
    return v is Map && v.isNotEmpty;
  }

  /// L'atelier travaille pour de vrai : une commande EN COURS, hors démo. La démo n'est alors
  /// plus proposée (elle se mélangerait au travail). Une commande terminée ou annulée, ou un essai
  /// saisi avec un compte de démonstration, ne compte pas.
  Stream<bool> surveillerTravailReel() => surveillerCommandesReelles().map((n) => n > 0);

  /// Nombre de vraies commandes en cours (voir [surveillerTravailReel]).
  Stream<int> surveillerCommandesReelles() => db
      .customSelect(
        "SELECT COUNT(*) AS n FROM commande c WHERE c.supprime = 0 AND c.statut <> 'annulee' AND IFNULL(c.numero, '') NOT LIKE 'DEMO-%' "
        "AND EXISTS (SELECT 1 FROM piece p WHERE p.commande_id = c.id AND p.supprime = 0 AND +p.statut = 'active') "
        "AND NOT EXISTS (SELECT 1 FROM utilisateur u WHERE u.id = c.cree_par_id AND u.appareil_origine = ?1) "
        "AND NOT EXISTS (SELECT 1 FROM historique h WHERE h.entite = 'utilisateur' AND h.entite_id = c.cree_par_id "
        "AND h.action = 'creation' AND h.appareil_id = ?1)",
        variables: [Variable.withString(appareil)],
        readsFrom: {db.commandes, db.pieces, db.utilisateurs},
      )
      .watchSingle()
      .map((r) => r.read<int>('n'));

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
    if (_occupe || await estChargee()) return;
    await retirer(); // restes d'une démo interrompue
    await _seul(() => _charger(suffixe));
  }

  Future<void> _charger(String suffixe) async {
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
          identifiant: await identifiantLibre(db, x.identifiant, maintenant: reel),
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
    final tourCn = await machine(
      db,
      machines,
      SaisieMachine(nom: 'Tour CN 1 ($suffixe)', type: 'Tour CN', ouvrierIds: {karim, samir}),
      acteur: resp,
    );
    final fraiseuse = await machine(
      db,
      machines,
      SaisieMachine(nom: 'Fraiseuse 3 axes ($suffixe)', type: 'Fraiseuse CN', ouvrierIds: {yacine}),
      acteur: resp,
    );
    final tourConv = await machine(
      db,
      machines,
      SaisieMachine(nom: 'Tour conventionnel ($suffixe)', type: 'Tour', ouvrierIds: {samir, karim}),
      acteur: resp,
    );

    // --- Clients
    final meca = await client(
      db,
      clients,
      (nom) => SaisieClient(societe: nom, telephone: '0555 00 00 01'),
      'SARL Méca Blida ($suffixe)',
      acteur: resp,
    );
    final hydro = await client(
      db,
      clients,
      (nom) => SaisieClient(societe: nom, telephone: '0661 00 00 02'),
      'EURL Hydro Mitidja ($suffixe)',
      acteur: resp,
    );
    final agri = await client(
      db,
      clients,
      (nom) => SaisieClient(societe: nom, telephone: '0770 00 00 03'),
      'Agri Pièces ($suffixe)',
      acteur: resp,
    );

    final jour = DateTime(reel.toLocal().year, reel.toLocal().month, reel.toLocal().day);
    // Les numéros DEMO-… d'une démo retirée restent en base (suppression logique) : on continue après.
    var n = await dernierNumero(db, 'commande', 'numero', 'DEMO-');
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
  }

  /// « Grande démo » (test de charge) : 32 machines, 46 personnes, 520 commandes sur
  /// 46 jours ouvrés, toutes les étapes jusqu'à l'archive. [progression] : jours faits / total.
  /// Si une démo (petite ou grande) est déjà chargée, elle est d'abord retirée : la grande
  /// démo la remplace.
  Future<void> chargerGrande({void Function(int fait, int total)? progression}) async {
    if (_occupe) return;
    await retirer();
    await _seul(
      () => SimulationGrandeDemo(
        db,
        hachage: hachage,
        reel: horloge.maintenant(),
        dossierPlans: dossierPlans,
        progression: (fait, total) {
          avancement = (fait, total);
          progression?.call(fait, total);
        },
      ).executer(),
    );
  }

  /// Mémorise tout ce qui a été créé (marqué par l'appareil « demo »).
  Future<void> _memoriser() async => _ecrire(await _lignesDemo());

  Future<Map<String, List<String>>> _lignesDemo() async {
    final lignes = <String, List<String>>{};
    for (final t in tablesSynchronisees) {
      final ids = await db
          .customSelect(
            'SELECT id FROM "$t" WHERE appareil_origine = ?1 AND supprime = 0${t == 'parametre' ? " AND cle <> '$cle'" : ''}',
            variables: [Variable.withString(appareil)],
          )
          .get();
      if (ids.isNotEmpty) lignes[t] = [for (final r in ids) r.read<String>('id')];
    }
    return lignes;
  }

  /// Retire toutes les données de démonstration (suppression logique, synchronisée).
  Future<int> retirer() => db.transaction(() async {
    final r = await (db.select(db.parametres)..where((p) => p.cle.equals(cle))).getSingleOrNull();
    final v = r == null ? const <String, Object?>{} : jsonDecode(r.valeur);
    if (v is! Map) return 0;
    final now = horloge.maintenant().toIso8601String();
    final demo = <String, Set<String>>{
      for (final e in v.entries)
        if (tablesSynchronisees.contains(e.key)) e.key as String: (e.value as List).cast<String>().toSet(),
    };
    // Aussi ce qui a été créé par une démo interrompue ou laissé par une précédente.
    for (final e in (await _lignesDemo()).entries) {
      (demo[e.key] ??= {}).addAll(e.value);
    }
    if (demo.values.every((l) => l.isEmpty)) return 0;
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
    // Un compte encore cité par une vraie commande garde son nom, mais ne s'ouvre plus.
    // Un ouvrier de démo gardé par un vrai travail en cours reste, le temps de le réaffecter.
    await _fermer({
      ...await _comptes(),
      for (final r
          in await db
              .customSelect(
                "SELECT id FROM utilisateur u WHERE appareil_origine = ?1 AND supprime = 0 AND actif = 1 AND NOT EXISTS "
                "(SELECT 1 FROM affectation a WHERE a.ouvrier_id = u.id AND a.supprime = 0 AND a.statut IN ('en_file', 'en_cours'))",
                variables: [Variable.withString(appareil)],
              )
              .get())
        r.read<String>('id'),
    });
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
    'livraison_ligne',
    'facture',
    'paiement',
    'retour_client',
  };
  static const _travailDemo = {
    'commande',
    'piece',
    'lot',
    'operation',
    'affectation',
    'devis',
    'achat',
    'sous_traitance',
    'livraison',
    'facture',
  };

  /// Un BL peut mêler des pièces : ses lignes, retours et paiements le suivent LUI, pas la pièce.
  static const _suitLeBl = {'livraison_ligne', 'retour_client'};

  /// Simples liens vers une personne ou une machine : ils partent avec elle et ne la retiennent
  /// jamais. (Un compte de démo ouvert une fois avait ses préférences d'écran : il restait.)
  static const _liensSimples = {
    'utilisateur_role',
    'utilisateur_machine',
    'preference_utilisateur',
    'presence',
    'notification',
    'appareil',
    'client_contact',
    'article_client',
  };

  /// Complète la liste à retirer, puis en enlève ce qu'une vraie donnée utilise encore :
  /// 1. le travail fait sur une ligne de démo part avec elle ([_suitLaDemo]) ;
  /// 2. une ligne encore utilisée par une donnée qui reste (la vraie commande d'un client de
  ///    démo, une vraie pièce sur une machine de démo…) n'est pas retirée, de proche en
  ///    proche : jamais une commande de l'utilisateur ne pointe vers un client caché, et
  ///    aucune commande ou pièce de l'utilisateur n'est supprimée, ni un BL ou un paiement qui
  ///    touche une vraie pièce (ceux faits seulement avec des pièces de démo sont des essais).
  Future<void> _completer(Map<String, Set<String>> retirer) async {
    final liens = <(String enfant, String colonne, String parent)>[];
    for (final t in tablesSynchronisees) {
      for (final fk in await db.customSelect('PRAGMA foreign_key_list("$t")').get()) {
        if (fk.read<String?>('to') != 'id') continue;
        liens.add((t, fk.read<String>('from'), fk.read<String>('table')));
      }
    }
    // Liens sans clé étrangère déclarée : nouvelle version d'un devis.
    liens
      ..add(('devis', 'remplace_id', 'devis'))
      ..add(('paiement', 'commande_id', 'commande')) // acompte
      ..add(('achat', 'commande_fournisseur_id', 'commande_fournisseur'));
    Future<Set<String>> lire(String sql) async => {for (final r in await db.customSelect(sql).get()) r.read<String>('id')};
    // Pièces de démo déjà retirées : leurs BL, paiements et achats étaient restés (v0.3.44 et
    // avant) et gardaient pour toujours les clients et les machines de chaque ancienne démo.
    final anciens = {
      'piece': await lire("SELECT id FROM piece WHERE supprime = 1 AND numero GLOB 'DEMO-*'"),
      'commande': await lire("SELECT id FROM commande WHERE supprime = 1 AND numero GLOB 'DEMO-*'"),
    };
    Set<String> partants(String t) => {...?retirer[t], ...?anciens[t]};
    // BL (ou bon de commande fournisseur) fait seulement avec des pièces de démo : c'est un essai.
    Future<void> documents(String document, String ligne, String lien) async {
      final pieces = partants('piece');
      final contenu = <String, bool>{};
      for (final r
          in await db.customSelect('SELECT "$lien" AS doc, piece_id FROM "$ligne" WHERE supprime = 0 AND "$lien" IS NOT NULL').get()) {
        final doc = r.read<String>('doc');
        contenu[doc] = (contenu[doc] ?? true) && pieces.contains(r.readNullable<String>('piece_id'));
      }
      final existants = await lire('SELECT id FROM "$document" WHERE supprime = 0');
      (retirer[document] ??= {}).addAll([
        for (final e in contenu.entries)
          if (e.value && existants.contains(e.key)) e.key,
      ]);
    }

    await documents('livraison', 'livraison_ligne', 'livraison_id');
    await documents('commande_fournisseur', 'achat', 'commande_fournisseur_id');
    // Ni pièce, ni BL, ni commande : ne retiennent pas un client ou un article de démo.
    final flottants = {
      'paiement': await lire(
        'SELECT id FROM paiement WHERE supprime = 0 AND livraison_id IS NULL AND facture_id IS NULL AND commande_id IS NULL',
      ),
      'mouvement_stock': await lire('SELECT id FROM mouvement_stock WHERE supprime = 0 AND piece_id IS NULL AND achat_id IS NULL'),
    };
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
        if (_suitLeBl.contains(enfant) && parent != 'livraison') continue;
        final parents = partants(parent);
        if (parents.isEmpty) continue;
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
        if (candidats == null || candidats.isEmpty || _liensSimples.contains(enfant)) continue;
        final quittent = retirer[enfant] ?? const <String>{};
        final libres = flottants[enfant] ?? const <String>{};
        for (final (id, ref) in await references(enfant, colonne)) {
          if (!quittent.contains(id) && !libres.contains(id) && candidats.remove(ref)) change = true;
        }
      }
    }
    // Ce qui reste garde ses liens ; ce qui part emmène les siens (sauf l'appareil, bien réel).
    for (final (enfant, colonne, parent) in liens) {
      final libres = flottants[enfant];
      if ((!_liensSimples.contains(enfant) && libres == null) || enfant == 'appareil') continue;
      final quittent = retirer[parent];
      if (quittent == null || quittent.isEmpty) continue;
      for (final (id, ref) in await references(enfant, colonne)) {
        if (quittent.contains(ref) && (libres == null || libres.contains(id))) (retirer[enfant] ??= {}).add(id);
      }
    }
  }

  Future<void> _ecrire(Map<String, List<String>> lignes) =>
      ParametresRepository(db, horloge: horloge).ecrire(cle, lignes, appareilId: appareil);
}
