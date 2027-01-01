import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show TableUpdateQuery, Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'core/config/app_config.dart';
import 'core/diagnostic/journal_erreurs.dart';
import 'core/export/export_excel_service.dart';
import 'core/sauvegarde/sauvegarde_service.dart';
import 'core/security/hachage.dart';
import 'core/util/horloge.dart';
import 'data/db/database.dart';
import 'data/repositories/achats_repository.dart';
import 'data/repositories/appareils_repository.dart';
import 'data/repositories/atelier_repository.dart';
import 'data/repositories/changements_commande_repository.dart';
import 'data/repositories/clients_repository.dart';
import 'data/repositories/commandes_repository.dart';
import 'data/repositories/flux_repository.dart';
import 'data/repositories/historique_repository.dart';
import 'data/repositories/listes_repository.dart';
import 'data/repositories/devis_repository.dart';
import 'data/repositories/encaissements_repository.dart';
import 'core/licence/licence.dart';
import 'core/licence/licence_service.dart';
import 'data/repositories/journee_repository.dart';
import 'data/repositories/rapport_repository.dart';
import 'features/impression/impression.dart';
import 'l10n/app_localizations.dart';
import 'data/repositories/performance_repository.dart';
import 'domain/acces.dart';
import 'domain/permissions.dart';
import 'domain/services/demo_service.dart';
import 'data/repositories/livraisons_repository.dart';
import 'data/repositories/machines_repository.dart';
import 'data/repositories/matieres_repository.dart';
import 'data/repositories/parametres_repository.dart';
import 'data/repositories/plans_repository.dart';
import 'data/repositories/recherche_repository.dart';
import 'data/repositories/roles_repository.dart';
import 'data/repositories/sequences_repository.dart';
import 'data/repositories/suivi_repository.dart';
import 'data/repositories/tableau_de_bord_repository.dart';
import 'data/repositories/tarification_repository.dart';
import 'data/repositories/utilisateurs_repository.dart';
import 'device/config_appareil.dart';
import 'domain/services/auth_service.dart';
import 'domain/services/recuperation_service.dart';
import 'network/appairage.dart';
import 'network/protocole.dart';
import 'network/client_serveur.dart';
import 'data/repositories/stock_repository.dart';
import 'network/decouverte.dart';
import 'network/serveur_local.dart';
import 'network/synchronisation.dart';

// Injection des dépendances (Riverpod). Chaque service est un provider :
// les tests remplacent la base, l'horloge, le hachage ou le stockage par des
// versions en mémoire avec `ProviderScope(overrides: [...])`.

/// Version affichée de l'application (alignée sur pubspec.yaml).
const versionApplication = '0.3.47';

// ---------------------------------------------------------------- socle
final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('Base ouverte dans main()'));
final horlogeProvider = Provider<Horloge>((ref) => const HorlogeSysteme());
final hachageProvider = Provider<Hachage>((ref) => const Hachage());
final stockageConfigProvider = Provider<StockageConfigAppareil>((ref) => StockageConfigPreferences());
final configInitialeProvider = Provider<ConfigAppareil>((ref) => throw UnimplementedError('Chargée dans main()'));

/// Vrai si un responsable existe déjà (calculé au démarrage, mis à jour par l'assistant).
final adminExisteInitialProvider = Provider<bool>((ref) => false);

// ---------------------------------------------------------- repositories
final historiqueRepoProvider = Provider((ref) => HistoriqueRepository(ref.watch(databaseProvider), horloge: ref.watch(horlogeProvider)));
final rolesRepoProvider = Provider(
  (ref) => RolesRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final utilisateursRepoProvider = Provider(
  (ref) => UtilisateursRepository(
    ref.watch(databaseProvider),
    ref.watch(historiqueRepoProvider),
    ref.watch(rolesRepoProvider),
    hachage: ref.watch(hachageProvider),
    horloge: ref.watch(horlogeProvider),
  ),
);
final parametresRepoProvider = Provider((ref) => ParametresRepository(ref.watch(databaseProvider), horloge: ref.watch(horlogeProvider)));
final appareilsRepoProvider = Provider(
  (ref) => AppareilsRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final sequencesRepoProvider = Provider((ref) => SequencesRepository(ref.watch(databaseProvider), horloge: ref.watch(horlogeProvider)));
final machinesRepoProvider = Provider(
  (ref) => MachinesRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final clientsRepoProvider = Provider(
  (ref) => ClientsRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final listesRepoProvider = Provider(
  (ref) => ListesRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final fluxRepoProvider = Provider(
  (ref) => FluxRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final commandesRepoProvider = Provider(
  (ref) => CommandesRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final atelierRepoProvider = Provider(
  (ref) => AtelierRepository(
    ref.watch(databaseProvider),
    ref.watch(historiqueRepoProvider),
    ref.watch(fluxRepoProvider),
    horloge: ref.watch(horlogeProvider),
  ),
);
final achatsRepoProvider = Provider(
  (ref) => AchatsRepository(
    ref.watch(databaseProvider),
    ref.watch(historiqueRepoProvider),
    ref.watch(fluxRepoProvider),
    horloge: ref.watch(horlogeProvider),
  ),
);
final changementsCommandeRepoProvider = Provider(
  (ref) => ChangementsCommandeRepository(
    ref.watch(databaseProvider),
    ref.watch(historiqueRepoProvider),
    ref.watch(fluxRepoProvider),
    ref.watch(atelierRepoProvider),
    horloge: ref.watch(horlogeProvider),
  ),
);

/// Comptes ajoutés par le responsable qui peuvent se connecter sur un PC.
final comptesConnexionProvider = StreamProvider<List<Utilisateur>>((ref) => ref.watch(utilisateursRepoProvider).surveillerConnexionPc());

/// Comptes de la démo présente.
final comptesDemoProvider = StreamProvider<List<Utilisateur>>((ref) => ref.watch(demoServiceProvider).surveillerComptes());

/// De vraies commandes existent : la démo n'est plus proposée.
final commandesReellesProvider = StreamProvider<int>((ref) => ref.watch(demoServiceProvider).surveillerCommandesReelles());
final travailReelProvider = StreamProvider<bool>((ref) => ref.watch(demoServiceProvider).surveillerTravailReel());

final demoServiceProvider = Provider(
  (ref) => DemoService(
    ref.watch(databaseProvider),
    hachage: ref.watch(hachageProvider),
    horloge: ref.watch(horlogeProvider),
    dossierPlans: ref.watch(dossierPlansProvider),
  ),
);
final performanceRepoProvider = Provider((ref) => PerformanceRepository(ref.watch(databaseProvider), horloge: ref.watch(horlogeProvider)));
final devisRepoProvider = Provider(
  (ref) => DevisRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);

/// Licence : calculée sur le Serveur (toutes les heures), lue telle quelle sur les postes clients.
final licenceServiceProvider = Provider<LicenceService?>((ref) {
  final d = ref.watch(dossierDonneesProvider);
  if (d == null || ref.watch(configAppareilProvider).mode != ModeAppareil.serveur) return null;
  return LicenceService(parametres: ref.watch(parametresRepoProvider), dossierDonnees: d, horloge: ref.watch(horlogeProvider));
});

final etatLicenceProvider = StreamProvider<EtatLicence?>((ref) async* {
  final service = ref.watch(licenceServiceProvider);
  if (service == null) {
    yield* ref.watch(parametresRepoProvider).surveiller<Object>(LicenceService.cleEtat).map(etatDepuisJson);
    return;
  }
  yield await service.etat();
  await for (final _ in Stream<void>.periodic(const Duration(hours: 1))) {
    yield await service.etat();
  }
});

/// Plus de nouvelles commandes ni de devis (licence expirée après la grâce).
final lectureSeuleProvider = Provider<bool>((ref) => ref.watch(etatLicenceProvider).value?.lectureSeule ?? false);

final journeeRepoProvider = Provider(
  (ref) => JourneeRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final livraisonsRepoProvider = Provider(
  (ref) => LivraisonsRepository(
    ref.watch(databaseProvider),
    ref.watch(historiqueRepoProvider),
    ref.watch(fluxRepoProvider),
    horloge: ref.watch(horlogeProvider),
  ),
);
final encaissementsRepoProvider = Provider(
  (ref) => EncaissementsRepository(
    ref.watch(databaseProvider),
    ref.watch(historiqueRepoProvider),
    ref.watch(fluxRepoProvider),
    horloge: ref.watch(horlogeProvider),
  ),
);
final matieresRepoProvider = Provider(
  (ref) => MatieresRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final tarificationRepoProvider = Provider(
  (ref) => TarificationRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final stockRepoProvider = Provider(
  (ref) => StockRepository(ref.watch(databaseProvider), ref.watch(historiqueRepoProvider), horloge: ref.watch(horlogeProvider)),
);
final suiviRepoProvider = Provider((ref) => SuiviRepository(ref.watch(databaseProvider), horloge: ref.watch(horlogeProvider)));

/// Cet appareil est-il le Serveur (numéros définitifs, BL) ?
final estServeurProvider = Provider<bool>((ref) => ref.watch(configAppareilProvider).mode == ModeAppareil.serveur);
final rechercheRepoProvider = Provider((ref) => RechercheRepository(ref.watch(databaseProvider)));
final tableauDeBordRepoProvider = Provider(
  (ref) => TableauDeBordRepository(ref.watch(databaseProvider), horloge: ref.watch(horlogeProvider)),
);
final authServiceProvider = Provider(
  (ref) => AuthService(
    db: ref.watch(databaseProvider),
    utilisateurs: ref.watch(utilisateursRepoProvider),
    roles: ref.watch(rolesRepoProvider),
    historique: ref.watch(historiqueRepoProvider),
    hachage: ref.watch(hachageProvider),
    horloge: ref.watch(horlogeProvider),
  ),
);

// ------------------------------------------------------ appareil & session
class ConfigAppareilNotifier extends Notifier<ConfigAppareil> {
  @override
  ConfigAppareil build() => ref.watch(configInitialeProvider);

  Future<void> _maj(ConfigAppareil c) async {
    await ref.read(stockageConfigProvider).enregistrer(c);
    state = c;
  }

  Future<void> choisirMode(ModeAppareil mode) async {
    final db = ref.read(databaseProvider);
    if (mode == ModeAppareil.serveur) {
      await db.activerModeServeur();
    } else {
      await db.definirClesEtrangeres(false);
    }
    await _maj(state.copyWith(mode: mode));
  }

  Future<void> enregistrerAppairage({required String hote, required int port, required String jeton, required String nom}) =>
      _maj(state.copyWith(hoteServeur: hote, portServeur: port, jeton: jeton, nomAppareil: nom));

  Future<void> definirLangue(String langue) => _maj(state.copyWith(langue: langue));
  Future<void> memoriserUtilisateur(String id) => _maj(state.copyWith(dernierUtilisateurId: id));
}

final configAppareilProvider = NotifierProvider<ConfigAppareilNotifier, ConfigAppareil>(ConfigAppareilNotifier.new);

class AdminExisteNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(adminExisteInitialProvider);
  void confirmer() => state = true;
}

final adminExisteProvider = NotifierProvider<AdminExisteNotifier, bool>(AdminExisteNotifier.new);

class SessionNotifier extends Notifier<Session?> {
  @override
  Session? build() {
    ref.onDispose(() => unawaited(_compte?.cancel()));
    return null;
  }

  StreamSubscription<void>? _compte;

  /// Droits changés par le responsable (ici ou reçus par la synchro) : appliqués tout de
  /// suite, sans attendre la prochaine connexion.
  void _suivreCompte() {
    unawaited(_compte?.cancel());
    _compte = null;
    try {
      final db = ref.read(databaseProvider);
      _compte = db
          .tableUpdates(TableUpdateQuery.onAllTables([db.utilisateurs, db.roles, db.utilisateurRoles]))
          .listen((_) => unawaited(rafraichir().catchError((_) {})));
    } on UnimplementedError {
      // Pas de base (tests d'écran sans base).
    }
  }

  void ouvrir(Session s) {
    state = s;
    _suivreCompte();
    _noterSession(s.id);
  }

  void fermer() {
    unawaited(_compte?.cancel());
    _compte = null;
    ref.read(secretsBureauProvider)
      ..pin = null
      ..session = null;
    state = null;
    _noterSession('');
  }

  /// R7 — chaque écriture mise dans la file d'envoi porte l'utilisateur connecté :
  /// le Serveur vérifie SES droits (paiements, prix, factures) avant d'accepter.
  void _noterSession(String id) {
    try {
      unawaited(ref.read(databaseProvider).ecrireEtat('utilisateur_session', id).catchError((_) {}));
    } on UnimplementedError {
      // Pas de base (tests d'écran sans base).
    }
  }

  /// Recharge l'utilisateur et ses droits (après modification de son compte).
  Future<void> rafraichir() async {
    final s = state;
    if (s == null) return;
    final d = await ref.read(utilisateursRepoProvider).detail(s.id);
    if (d == null || !d.utilisateur.actif) {
      state = null;
      return;
    }
    state = Session(utilisateur: d.utilisateur, permissions: await ref.read(rolesRepoProvider).permissionsDe(s.id));
  }

  Future<void> changerLangue(String langue) async {
    final s = state;
    if (s == null) return;
    await ref.read(utilisateursRepoProvider).changerLangue(s.id, langue);
    await rafraichir();
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, Session?>(SessionNotifier.new);

/// Droit « Voir le nom des clients » de la personne connectée.
final voitClientsProvider = Provider<bool>((ref) => ref.watch(sessionProvider.select((s) => s?.permissions.a(Droit.voirClients) ?? true)));

/// Langue affichée : celle de l'utilisateur connecté, sinon celle de l'appareil.
final localeProvider = Provider<Locale>((ref) {
  final s = ref.watch(sessionProvider);
  final c = ref.watch(configAppareilProvider);
  return Locale(s?.utilisateur.langue ?? c.langue ?? 'fr');
});

/// Acteur courant pour l'historique.
final acteurProvider = Provider<Acteur>(
  (ref) => Acteur(utilisateurId: ref.watch(sessionProvider)?.id, appareilId: ref.watch(configAppareilProvider).appareilId),
);

/// Les modifications de paramétrage se font sur le Serveur (phase 1).
final peutModifierParametresProvider = Provider<bool>((ref) => ref.watch(configAppareilProvider).mode == ModeAppareil.serveur);

/// Machines, clients, étapes, motifs : modifiables depuis le Serveur ET les postes
/// clients (les modifications d'un poste partent au Serveur par la synchro montante).
/// Comptes, rôles et appareils restent réservés au Serveur (sécurité).
final peutModifierReferentielProvider = Provider<bool>((ref) => ref.watch(configAppareilProvider).mode != ModeAppareil.telephone);

// ------------------------------------------------------------------ réseau
final appairageProvider = Provider((ref) => GestionAppairage(horloge: ref.watch(horlogeProvider)));

enum StatutServeur { arrete, demarre, erreur }

/// Démarre le serveur réseau local quand cet appareil est le Serveur.
final serveurLocalProvider = FutureProvider<StatutServeur>((ref) async {
  final config = ref.watch(configAppareilProvider);
  if (config.mode != ModeAppareil.serveur) return StatutServeur.arrete;
  final db = ref.watch(databaseProvider);
  final parametres = ref.watch(parametresRepoProvider);
  final appareils = ref.watch(appareilsRepoProvider);
  await appareils.enregistrerServeur(
    appareilId: config.appareilId,
    nom: await parametres.lire<String>('nom_atelier') ?? 'Serveur',
    version: versionApplication,
  );
  final serveur = ServeurLocal(
    db: db,
    appareils: appareils,
    parametres: parametres,
    appairage: ref.watch(appairageProvider),
    appareilServeurId: config.appareilId,
    versionApp: versionApplication,
    dossierPlans: ref.watch(dossierPlansProvider),
    horloge: ref.watch(horlogeProvider),
  );
  final repondeur = RepondeurDecouverte(
    nomAtelier: () async => await parametres.lire<String>('nom_atelier') ?? '',
    portHttp: config.portServeur,
    serveurId: config.appareilId,
  );
  ref.onDispose(() {
    repondeur.arreter();
    unawaited(serveur.arreter());
  });
  // Recherche automatique par les téléphones (sans effet si le port UDP est pris).
  await repondeur.demarrer();
  try {
    await serveur.demarrer(port: config.portServeur);
    return StatutServeur.demarre;
  } on SocketException {
    return StatutServeur.erreur;
  }
});

final adressesLocalesProvider = FutureProvider<List<String>>((ref) => ServeurLocal.adressesLocales());

final appareilsAppairesProvider = StreamProvider<List<Appareil>>((ref) => ref.watch(appareilsRepoProvider).surveiller());

/// Service de synchronisation des appareils clients (null sur le Serveur).
final syncServiceProvider = Provider<ServiceSynchronisation?>((ref) {
  final c = ref.watch(configAppareilProvider);
  if (c.mode == null || c.mode == ModeAppareil.serveur || !c.estAppaire) return null;
  final s = ServiceSynchronisation(
    db: ref.watch(databaseProvider),
    client: ClientServeur(hote: c.hoteServeur!, port: c.portServeur),
    appareilId: c.appareilId,
    jeton: c.jeton!,
    versionApp: versionApplication,
    horloge: ref.watch(horlogeProvider),
  );
  s.demarrer(AppConfig.intervalleSynchronisation);
  ref.onDispose(() => unawaited(s.arreter()));
  return s;
});

final etatSynchroProvider = StreamProvider<EtatSynchro>((ref) {
  final s = ref.watch(syncServiceProvider);
  if (s == null) return Stream.value(const EtatSynchro());
  return s.etats;
});

/// Version d'UsiFlow du PC Serveur, relue à chaque reconnexion (le PC redémarre quand on le met à jour).
/// null : pas encore connue, ou cet appareil est le Serveur.
final versionServeurProvider = FutureProvider<String?>((ref) async {
  final connecte = ref.watch(etatSynchroProvider.select((e) => e.value?.connexion == EtatConnexion.connecte));
  final s = ref.watch(syncServiceProvider);
  if (!connecte || s == null) return null;
  try {
    final v = (await s.client.info()).versionApp;
    return v.isEmpty ? null : v;
  } on ReseauException {
    return null;
  }
});

/// Le PC Serveur n'a pas encore la version de cet appareil.
final pcAncienProvider = Provider<bool>((ref) {
  final v = ref.watch(versionServeurProvider).value;
  return v != null && comparerVersions(v, versionApplication) < 0;
});

/// « 0.3.9 » < « 0.3.44 » : négatif si [a] est plus ancienne que [b].
int comparerVersions(String a, String b) {
  List<int> n(String v) => [for (final x in v.split('+').first.split('.')) int.tryParse(x) ?? 0];
  final x = n(a), y = n(b);
  for (var i = 0; i < x.length || i < y.length; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}

// ------------------------------------------------------------------ Sauvegarde (Serveur)
/// Dossier des données de l'application (base SQLite) ; fourni par `main()`.
final dossierDonneesProvider = Provider<Directory?>((ref) => null);

/// Fichiers des plans : `<données>/Plans` (originaux sur le Serveur, cache ailleurs).
final dossierPlansProvider = Provider<Directory?>((ref) {
  final d = ref.watch(dossierDonneesProvider);
  return d == null ? null : Directory('${d.path}${Platform.pathSeparator}Plans');
});

final plansRepoProvider = Provider(
  (ref) => PlansRepository(
    ref.watch(databaseProvider),
    ref.watch(historiqueRepoProvider),
    dossier: ref.watch(dossierPlansProvider),
    horloge: ref.watch(horlogeProvider),
  ),
);

// ------------------------------------------------------------------ bureau sur téléphone
/// Accès aux écrans du bureau servis par le Serveur (téléphone appairé, personne connectée).
abstract interface class AccesBureau {
  Future<Map<String, dynamic>> vue(EcranTelephone e, {String recherche});

  /// Nombres de l'accueil : ce qui attend sur chaque écran ouvert, retards, machines.
  Future<Map<String, dynamic>> accueil();
  Future<Map<String, dynamic>> agir(String action, Map<String, Object?> donnees);
  Future<String> photo(EcranTelephone e, String pieceId, String nom, List<int> contenu, {bool plan});
}

/// PIN tapé à la connexion et session ouverte sur le Serveur. En mémoire, effacés en sortant.
class SecretsBureau {
  String? pin, session;
}

final secretsBureauProvider = Provider((ref) => SecretsBureau());

class _AccesBureauReseau implements AccesBureau {
  _AccesBureauReseau(this.client, this.secrets, {required this.appareilId, required this.jeton, required this.utilisateurId});
  final ClientServeur client;
  final SecretsBureau secrets;
  final String appareilId, jeton, utilisateurId;
  static const _finie = ReseauException(ErreurReseau.reponseInvalide, Protocole.erreurSession);

  Future<String> _ouvrir() async {
    final pin = secrets.pin;
    if (pin == null) throw _finie;
    final r = await client.bureauOuvrir(appareilId: appareilId, jeton: jeton, utilisateurId: utilisateurId, pin: pin);
    if (r['etat'] != 'ok') {
      secrets.pin = null; // refusé : ne pas réessayer tout seul, le compte se verrouillerait
      throw _finie;
    }
    return secrets.session = r['jeton'] as String;
  }

  Future<T> _avec<T>(Future<T> Function(AuteurDemande a) f) async {
    AuteurDemande a(String s) => AuteurDemande(appareilId: appareilId, jeton: jeton, session: s);
    final s = secrets.session;
    if (s != null) {
      try {
        return await f(a(s));
      } on ReseauException catch (e) {
        if (e.detail != Protocole.erreurSession) rethrow;
        secrets.session = null; // PC redémarré ou session trop vieille
      }
    }
    return f(a(await _ouvrir()));
  }

  @override
  Future<Map<String, dynamic>> vue(EcranTelephone e, {String recherche = ''}) => _avec((a) => client.bureauVue(e, a, recherche: recherche));
  @override
  Future<Map<String, dynamic>> accueil() => _avec(client.bureauAccueil);
  @override
  Future<Map<String, dynamic>> agir(String action, Map<String, Object?> donnees) => _avec((a) => client.bureauAction(action, donnees, a));
  @override
  Future<String> photo(EcranTelephone e, String pieceId, String nom, List<int> contenu, {bool plan = false}) =>
      _avec((a) => client.bureauPhoto(e, pieceId, nom, contenu, a, plan: plan));
}

/// Vérification du PIN d'un compte du bureau par le Serveur.
final ouvrirBureauProvider = Provider<Future<Map<String, dynamic>> Function(String utilisateurId, String pin)>((ref) {
  final c = ref.watch(configAppareilProvider);
  return (id, pin) => ClientServeur(
    hote: c.hoteServeur!,
    port: c.portServeur,
  ).bureauOuvrir(appareilId: c.appareilId, jeton: c.jeton!, utilisateurId: id, pin: pin);
});

final accesBureauProvider = Provider<AccesBureau?>((ref) {
  final c = ref.watch(configAppareilProvider);
  final id = ref.watch(sessionProvider.select((s) => s?.id));
  if (id == null || c.mode != ModeAppareil.telephone || c.hoteServeur == null || c.jeton == null) return null;
  return _AccesBureauReseau(
    ClientServeur(hote: c.hoteServeur!, port: c.portServeur),
    ref.watch(secretsBureauProvider),
    appareilId: c.appareilId,
    jeton: c.jeton!,
    utilisateurId: id,
  );
});

/// Écrans du bureau ouverts à la personne connectée sur ce téléphone (suit la synchro).
final ecransTelephoneProvider = FutureProvider<Map<EcranTelephone, Niveau>>((ref) async {
  final s = ref.watch(sessionProvider);
  if (s == null) return const {};
  return ref.watch(rolesRepoProvider).ecransTelephoneDe(s.id);
});

/// Ce que la personne connectée fait à l'atelier : elle est sur une machine, elle a le rôle Ouvrier.
final posteOuvrierProvider = StreamProvider<({bool machine, bool role})>((ref) {
  final id = ref.watch(sessionProvider.select((s) => s?.id));
  if (id == null) return Stream.value((machine: false, role: false));
  final db = ref.watch(databaseProvider);
  return db
      .customSelect(
        '''
SELECT EXISTS (SELECT 1 FROM utilisateur_machine WHERE utilisateur_id = ?1 AND supprime = 0) AS machine,
  EXISTS (SELECT 1 FROM utilisateur_role ur JOIN role r ON r.id = ur.role_id
          WHERE ur.utilisateur_id = ?1 AND ur.supprime = 0 AND r.supprime = 0 AND r.modele = 'ouvrier') AS role''',
        variables: [Variable.withString(id)],
        readsFrom: {db.utilisateurMachines, db.utilisateurRoles, db.roles},
      )
      .watchSingle()
      .map((r) => (machine: r.read<bool>('machine'), role: r.read<bool>('role')));
});

/// Contenu d'un plan : fichier local, sinon téléchargé au Serveur puis gardé en cache.
final contenuPlanProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, planId) async {
  final repo = ref.watch(plansRepoProvider);
  final plan = await repo.parId(planId);
  if (plan == null) throw const PlanException(ErreurPlan.pieceInconnue);
  final local = await repo.lireLocal(plan);
  if (local != null) return local;
  final c = ref.read(configAppareilProvider);
  if (c.mode == ModeAppareil.serveur || c.hoteServeur == null || c.jeton == null) {
    throw const ReseauException(ErreurReseau.reponseInvalide, 'introuvable');
  }
  final octets = Uint8List.fromList(
    await ClientServeur(
      hote: c.hoteServeur!,
      port: c.portServeur,
    ).telechargerPlan(planId: planId, appareilId: c.appareilId, jeton: c.jeton!),
  );
  await repo.enregistrerCache(plan, octets);
  return octets;
});

/// « Mot de passe oublié ? » : seulement sur le PC Serveur (là où se trouve la base).
final recuperationServiceProvider = Provider<RecuperationService?>((ref) {
  final dossier = ref.watch(dossierDonneesProvider);
  if (dossier == null || ref.watch(configAppareilProvider).mode != ModeAppareil.serveur) return null;
  return RecuperationService(
    dossier: dossier,
    db: ref.watch(databaseProvider),
    utilisateurs: ref.watch(utilisateursRepoProvider),
    historique: ref.watch(historiqueRepoProvider),
    hachage: ref.watch(hachageProvider),
    horloge: ref.watch(horlogeProvider),
  );
});

/// Dossier des sauvegardes : Paramètres → Sauvegarde, sinon `<données>/Sauvegardes`.
final sauvegardeServiceProvider = FutureProvider<SauvegardeService?>((ref) async {
  final donnees = ref.watch(dossierDonneesProvider);
  final mode = ref.watch(configAppareilProvider).mode;
  // Serveur : sauvegarde de la base de référence. Poste client : copie de secours de sa
  // base synchronisée, toujours dans son propre dossier de données (§ sauvegarde).
  if (donnees == null || (mode != ModeAppareil.serveur && mode != ModeAppareil.posteClient)) return null;
  final parametres = ref.watch(parametresRepoProvider);
  final choisi = mode == ModeAppareil.serveur ? await parametres.lire<Object>('dossier_sauvegarde') : null;
  final conserver = await parametres.lire<Object>('sauvegardes_conservees');
  return SauvegardeService(
    ref.watch(databaseProvider),
    dossier: Directory(
      choisi is String && choisi.trim().isNotEmpty ? choisi.trim() : '${donnees.path}${Platform.pathSeparator}Sauvegardes',
    ),
    conserver: conserver is num ? conserver.toInt() : AppConfig.sauvegardesConservees,
    // Sur un poste client, Plans n'est qu'un cache des fichiers du Serveur : pas recopié.
    dossierPlans: mode == ModeAppareil.serveur ? ref.watch(dossierPlansProvider) : null,
    horloge: ref.watch(horlogeProvider),
  );
});

/// Sur le Serveur : sauvegarde 1 minute après le démarrage si la dernière a plus de 24 h,
/// puis vérification chaque heure ; copie de protection des séquences à chaque numéro émis.
/// Dossier de l'export Excel : Paramètres → Sauvegarde, sinon celui choisi à l'installation
/// (`dossier-export.txt` à côté du programme), sinon `Documents/UsiFlow Données`.
final dossierExportProvider = FutureProvider<Directory?>((ref) async {
  if (ref.watch(dossierDonneesProvider) == null || ref.watch(configAppareilProvider).mode != ModeAppareil.serveur) return null;
  final choisi = await ref.watch(parametresRepoProvider).lire<Object>('dossier_export');
  if (choisi is String && choisi.trim().isNotEmpty) return Directory(choisi.trim());
  try {
    final f = File('${File(Platform.resolvedExecutable).parent.path}${Platform.pathSeparator}dossier-export.txt');
    if (await f.exists()) {
      final t = (await f.readAsString()).replaceAll('\uFEFF', '').trim();
      if (t.isNotEmpty) return Directory(t);
    }
  } on FileSystemException {
    // Fichier illisible : dossier par défaut.
  }
  final docs = await getApplicationDocumentsDirectory();
  return Directory('${docs.path}${Platform.pathSeparator}UsiFlow Données');
});

final exportExcelProvider = FutureProvider<ExportExcelService?>((ref) async {
  final dossier = await ref.watch(dossierExportProvider.future);
  if (dossier == null) return null;
  return ExportExcelService(
    ref.watch(databaseProvider),
    dossier: dossier,
    dossierPlans: ref.watch(dossierPlansProvider),
    horloge: ref.watch(horlogeProvider),
  );
});

final planificateurSauvegardeProvider = Provider<void>((ref) {
  final service = ref.watch(sauvegardeServiceProvider).value;
  if (service == null) return;
  if (ref.watch(estServeurProvider)) {
    SequencesRepository.apresEmission = () => unawaited(service.ecrireProtection().catchError((Object _) {}));
  }
  Future<void> tic() async {
    try {
      final faite = await service.sauvegarderSiNecessaire();
      if (faite != null) {
        ref.read(echecSauvegardeProvider.notifier).noter(null);
        disquePleinSignale.value = false;
      }
    } on Object catch (e) {
      // Dossier indisponible (clé USB retirée…) ou disque plein : alerte dans la barre du haut (J3).
      signalerSiDisquePlein(e);
      ref.read(echecSauvegardeProvider.notifier).noter(e);
    }
    ref.invalidate(sauvegardesListeProvider);
    // Export Excel une fois par jour, avec la sauvegarde.
    try {
      final export = await ref.read(exportExcelProvider.future);
      final parametres = ref.read(parametresRepoProvider);
      final dernier = await parametres.lire<Object>('dernier_export_excel');
      final maintenant = ref.read(horlogeProvider).maintenant();
      final der = dernier is String ? DateTime.tryParse(dernier) : null;
      if (export != null && (der == null || maintenant.difference(der) >= const Duration(hours: 23))) {
        await export.exporter();
        await parametres.ecrire('dernier_export_excel', maintenant.toIso8601String());
        ref.read(echecExportProvider.notifier).noter(null);
      }
    } on Object catch (e) {
      // S2 — dossier indisponible (clé USB retirée, dossier supprimé…) : alerte rouge
      // dans la barre du haut au lieu d'un échec silencieux.
      signalerSiDisquePlein(e);
      ref.read(echecExportProvider.notifier).noter(e);
    }
    // Rapport de la semaine écoulée, enregistré chaque lundi dans <données>/Rapports.
    try {
      final dossier = await ref.read(dossierExportProvider.future);
      final parametres = ref.read(parametresRepoProvider);
      final maintenant = ref.read(horlogeProvider).maintenant();
      final lundiPasse = RapportRepository.lundi(maintenant.subtract(const Duration(days: 7)));
      final cle = lundiPasse.toIso8601String().substring(0, 10);
      if (dossier != null &&
          maintenant.toLocal().weekday == DateTime.monday &&
          await parametres.lire<Object>('dernier_rapport_semaine') != cle) {
        final octets = await pdfRapportSemaine(
          db: ref.read(databaseProvider),
          parametres: parametres,
          l: lookupAppLocalizations(ref.read(localeProvider)),
          jour: lundiPasse,
          horloge: ref.read(horlogeProvider),
        );
        await enregistrerRapportSemaine(dossier, lundiPasse, octets);
        await parametres.ecrire('dernier_rapport_semaine', cle);
      }
    } on Object catch (_) {
      // Dossier indisponible : nouvel essai à l'heure suivante.
    }
  }

  final premier = Timer(const Duration(minutes: 1), tic);
  final horaire = Timer.periodic(const Duration(hours: 1), (_) => tic());
  ref.onDispose(() {
    premier.cancel();
    horaire.cancel();
    SequencesRepository.apresEmission = null;
  });
});

/// Jours depuis la dernière copie sur clé USB / disque externe (null = jamais).
final joursDepuisCopieExterneProvider = StreamProvider<int?>(
  (ref) => ref
      .watch(parametresRepoProvider)
      .surveiller<Object>(SauvegardeService.cleDerniereCopieExterne(ref.watch(configAppareilProvider).appareilId))
      .map((v) {
        final d = v is String ? DateTime.tryParse(v) : null;
        return d == null ? null : ref.read(horlogeProvider).maintenant().difference(d).inDays;
      }),
);

/// J3 — dernière sauvegarde automatique ratée (null : la dernière a réussi).
class EchecSauvegardeNotifier extends Notifier<Object?> {
  @override
  Object? build() => null;
  void noter(Object? e) {
    if (e != null) journalErreurs.noter('sauvegarde', e);
    state = e;
  }
}

final echecSauvegardeProvider = NotifierProvider<EchecSauvegardeNotifier, Object?>(EchecSauvegardeNotifier.new);

/// S2 — dernier export Excel quotidien échoué (null = réussi ou pas encore tenté).
final echecExportProvider = NotifierProvider<EchecSauvegardeNotifier, Object?>(EchecSauvegardeNotifier.new);

final sauvegardesListeProvider = FutureProvider<List<FichierSauvegarde>>((ref) async {
  final s = await ref.watch(sauvegardeServiceProvider.future);
  return s == null ? const [] : s.lister();
});
final notificationsRepoProvider = Provider((ref) => ref.watch(atelierRepoProvider).notifications);
