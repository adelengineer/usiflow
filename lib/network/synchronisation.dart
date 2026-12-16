import 'dart:async';

import 'package:drift/drift.dart';

import '../core/config/app_config.dart';
import '../core/util/horloge.dart';
import '../data/db/database.dart';
import 'client_serveur.dart';
import 'envoi.dart';
import 'serveur_local.dart';

/// Applique sur l'appareil les lignes reçues du Serveur (le Serveur fait autorité).
///
/// Une ligne modifiée localement et pas encore envoyée n'est PAS écrasée : elle
/// part au prochain envoi et le Serveur tranche (voir `RecepteurEnvois`).
class ApplicateurRevisions {
  ApplicateurRevisions(this.db);
  final AppDatabase db;

  Future<void> appliquer(PageRevisions page) => db.transaction(() async {
    await appliquerLignes(page.tables, respecterFile: true);
    await db.ecrireEtat('derniere_rev_recue', '${page.jusqua}');
  });

  /// Écrit des lignes venues du Serveur sans les remettre dans la file d'envoi.
  Future<void> appliquerLignes(Map<String, List<Map<String, Object?>>> tables, {bool respecterFile = true}) => db.transaction(() async {
    await db.ecrireEtat('application_distante', '1');
    try {
      for (final t in tablesSynchronisees) {
        final lignes = tables[t];
        if (lignes == null) continue;
        final enAttente = !respecterFile
            ? const <String>{}
            : {
                for (final r
                    in await db
                        .customSelect('SELECT ligne_id FROM sync_file_attente WHERE nom_table = ?', variables: [Variable.withString(t)])
                        .get())
                  r.read<String>('ligne_id'),
              };
        for (final l in lignes) {
          if (enAttente.contains(l['id'])) continue;
          final cols = l.keys.toList();
          final marques = List.filled(cols.length, '?').join(', ');
          await db.customStatement('INSERT OR REPLACE INTO $t (${cols.join(', ')}) VALUES ($marques)', [for (final c in cols) l[c]]);
        }
      }
    } finally {
      await db.ecrireEtat('application_distante', '0');
    }
  });
}

enum EtatConnexion { inconnu, connecte, horsLigne, refuse }

class EtatSynchro {
  const EtatSynchro({
    this.connexion = EtatConnexion.inconnu,
    this.derniereSynchro,
    this.enAttente = 0,
    this.ecartHorloge = Duration.zero,
    this.rejets = 0,
  });
  final EtatConnexion connexion;
  final DateTime? derniereSynchro;

  /// Actions locales pas encore envoyées au Serveur.
  final int enAttente;

  /// Heure de l'appareil − heure du Serveur (alerte si grand, § 7 « ساعة موثوقة »).
  final Duration ecartHorloge;

  /// Lignes refusées par le Serveur depuis l'installation (droits, contrainte).
  final int rejets;

  EtatSynchro copyWith({EtatConnexion? connexion, DateTime? derniereSynchro, int? enAttente, Duration? ecartHorloge, int? rejets}) =>
      EtatSynchro(
        connexion: connexion ?? this.connexion,
        derniereSynchro: derniereSynchro ?? this.derniereSynchro,
        enAttente: enAttente ?? this.enAttente,
        ecartHorloge: ecartHorloge ?? this.ecartHorloge,
        rejets: rejets ?? this.rejets,
      );
}

/// Synchronisation d'un appareil client (poste client ou téléphone).
///
/// À chaque cycle : 1) ENVOI de la file locale (appareil → Serveur), par lots ;
/// 2) RÉCEPTION des lignes modifiées depuis la dernière rev reçue.
/// L'ordre compte : envoyer d'abord évite qu'une réception masque un travail local.
class ServiceSynchronisation {
  ServiceSynchronisation({
    required this.db,
    required this.client,
    required this.appareilId,
    required this.jeton,
    required this.versionApp,
    Horloge? horloge,
  }) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final ClientServeur client;
  final String appareilId;
  final String jeton;
  final String versionApp;
  final Horloge horloge;

  final _etat = StreamController<EtatSynchro>.broadcast();
  EtatSynchro _dernier = const EtatSynchro();
  Timer? _timer;
  bool _enCours = false;

  Stream<EtatSynchro> get etats => _etat.stream;
  EtatSynchro get etat => _dernier;

  void _emettre(EtatSynchro e) {
    _dernier = e;
    if (!_etat.isClosed) _etat.add(e);
  }

  void demarrer(Duration intervalle) {
    _timer?.cancel();
    unawaited(synchroniser());
    _timer = Timer.periodic(intervalle, (_) => unawaited(synchroniser()));
  }

  /// Un cycle complet (envoi puis réception). Renvoie le nombre de lignes reçues.
  Future<int> synchroniser() async {
    if (_enCours) return 0;
    _enCours = true;
    var total = 0;
    final file = FileEnvoi(db);
    final applicateur = ApplicateurRevisions(db);
    try {
      // 1) Envoi, parents d'abord. Une ligne refusée pour une contrainte est reportée
      // (réessayée au prochain cycle) ; on s'arrête quand plus rien n'est à envoyer.
      final reportees = <int>{};
      while (true) {
        final lot = await file.lot(AppConfig.tailleLotSynchronisation, exclure: reportees);
        if (lot.isEmpty) break;
        final r = await client.pousser(lignes: lot, appareilId: appareilId, jeton: jeton, versionApp: versionApp);
        reportees.addAll(await file.acquitter(r));
        if (r.versionsServeur.isNotEmpty) await applicateur.appliquerLignes(r.versionsServeur, respecterFile: false);
        if (r.traitees == 0) break;
      }
      // 2) Réception.
      var ecartVu = _dernier.ecartHorloge;
      var depuis = int.tryParse(await db.lireEtat('derniere_rev_recue') ?? '0') ?? 0;
      while (true) {
        final r = await client.tirer(depuis: depuis, appareilId: appareilId, jeton: jeton, versionApp: versionApp);
        await applicateur.appliquer(r.page);
        total += r.page.nombreLignes;
        depuis = r.page.jusqua;
        final ecart = horloge.maintenant().difference(r.heureServeur);
        await db.ecrireEtat('ecart_horloge_ms', '${ecart.inMilliseconds}');
        ecartVu = ecart;
        if (r.page.complet) break;
      }
      _emettre(
        _dernier.copyWith(
          connexion: EtatConnexion.connecte,
          derniereSynchro: horloge.maintenant(),
          ecartHorloge: ecartVu,
          enAttente: await file.taille(),
          rejets: int.tryParse(await db.lireEtat('rejets_envoi') ?? '0') ?? 0,
        ),
      );
    } on ReseauException catch (e) {
      _emettre(
        _dernier.copyWith(
          connexion: e.erreur == ErreurReseau.nonAutorise ? EtatConnexion.refuse : EtatConnexion.horsLigne,
          enAttente: await file.taille(),
        ),
      );
      if (e.erreur == ErreurReseau.nonAutorise) rethrow;
    } finally {
      _enCours = false;
    }
    return total;
  }

  Future<void> arreter() async {
    _timer?.cancel();
    await _etat.close();
    client.fermer();
  }
}
