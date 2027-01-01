import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../core/config/app_config.dart';
import '../core/diagnostic/journal_erreurs.dart';
import '../core/util/disque_plein.dart';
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
  final _colonnes = <String, Set<String>>{};

  Future<Set<String>> _colonnesDe(String table) async =>
      _colonnes[table] ??= {for (final r in await db.customSelect('PRAGMA table_info($table)').get()) r.read<String>('name')};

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
        // R2 — Serveur plus récent : ses colonnes nouvelles sont ignorées ici.
        final connues = await _colonnesDe(t);
        for (final brute in lignes) {
          if (enAttente.contains(brute['id'])) continue;
          final l = {
            for (final e in brute.entries)
              if (connues.contains(e.key)) e.key: e.value,
          };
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
    this.miseAJourRequise = false,
    this.erreurInterne = false,
    this.attenteDepuis,
    this.recues = 0,
  });
  final EtatConnexion connexion;
  final DateTime? derniereSynchro;

  /// Actions locales pas encore envoyées au Serveur.
  final int enAttente;

  /// Heure de l'appareil − heure du Serveur (alerte si grand, § 7 « ساعة موثوقة »).
  final Duration ecartHorloge;

  /// Lignes refusées par le Serveur depuis l'installation (droits, contrainte).
  final int rejets;

  /// R2/R3 — le Serveur et cet appareil n'ont pas la même version : mettre à jour.
  final bool miseAJourRequise;

  /// S1 — la dernière synchro a échoué pour une raison LOCALE (base, disque plein…),
  /// pas le réseau : on le dit au lieu d'afficher seulement « hors ligne ».
  final bool erreurInterne;

  /// J1 — heure de la plus ancienne action pas encore envoyée au Serveur.
  final DateTime? attenteDepuis;

  /// J4 — lignes déjà reçues pendant une longue synchro (1re synchro d'un poste) ; 0 sinon.
  final int recues;

  EtatSynchro copyWith({
    EtatConnexion? connexion,
    DateTime? derniereSynchro,
    int? enAttente,
    Duration? ecartHorloge,
    int? rejets,
    bool? miseAJourRequise,
    bool? erreurInterne,
    DateTime? Function()? attenteDepuis,
    int? recues,
  }) => EtatSynchro(
    connexion: connexion ?? this.connexion,
    derniereSynchro: derniereSynchro ?? this.derniereSynchro,
    enAttente: enAttente ?? this.enAttente,
    ecartHorloge: ecartHorloge ?? this.ecartHorloge,
    rejets: rejets ?? this.rejets,
    miseAJourRequise: miseAJourRequise ?? this.miseAJourRequise,
    erreurInterne: erreurInterne ?? this.erreurInterne,
    attenteDepuis: attenteDepuis == null ? this.attenteDepuis : attenteDepuis(),
    recues: recues ?? this.recues,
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
    unawaited(_reprendreEcart().whenComplete(synchroniser));
    _timer = Timer.periodic(intervalle, (_) => unawaited(synchroniser()));
  }

  /// Heure brute de l'appareil, sans la correction.
  DateTime _heureAppareil() => switch (horloge) {
    final HorlogePartagee h => h.source.maintenant(),
    final h => h.maintenant(),
  };

  /// Dernier écart connu : sert tant que le Serveur n'a pas encore répondu (hors ligne).
  Future<void> _reprendreEcart() async {
    final h = horloge;
    if (h is! HorlogePartagee) return;
    try {
      final ms = int.tryParse(await db.lireEtat('ecart_horloge_ms') ?? '');
      if (ms != null) h.regler(Duration(milliseconds: ms));
    } on Object catch (e, st) {
      journalErreurs.noter('synchro', e, st);
    }
  }

  /// Un cycle complet (envoi puis réception). Renvoie le nombre de lignes reçues.
  Future<int> synchroniser() async {
    if (_enCours) return 0;
    _enCours = true;
    var total = 0;
    final file = FileEnvoi(db);
    try {
      // Au plus deux passes : la 2e seulement si le Serveur a été restauré (R1).
      for (var passe = 0; passe < 2; passe++) {
        await _envoyer(file);
        final r = await _recevoir();
        total += r.lignes;
        if (!r.restaure) break;
      }
      _emettre(
        _dernier.copyWith(
          connexion: EtatConnexion.connecte,
          derniereSynchro: horloge.maintenant(),
          ecartHorloge: _ecart,
          miseAJourRequise: _majRequise,
          enAttente: await file.taille(),
          rejets: int.tryParse(await db.lireEtat('rejets_envoi') ?? '0') ?? 0,
          erreurInterne: false,
          attenteDepuis: await _attente(file),
          recues: 0,
        ),
      );
    } on ReseauException catch (e) {
      _emettre(
        _dernier.copyWith(
          connexion: e.erreur == ErreurReseau.nonAutorise ? EtatConnexion.refuse : EtatConnexion.horsLigne,
          enAttente: await file.taille(),
          erreurInterne: false,
          attenteDepuis: await _attente(file),
          recues: 0,
        ),
      );
      if (e.erreur == ErreurReseau.nonAutorise) rethrow;
    } catch (e, st) {
      // S1 — erreur inattendue (base, disque plein, données) : on ne prétend pas être
      // « connecté », on ne l'avale pas non plus : bandeau rouge + trace.
      signalerSiDisquePlein(e);
      journalErreurs.noter('synchro', e, st);
      debugPrint('Synchro : erreur locale $e\n$st');
      try {
        await db.ecrireEtat('derniere_erreur_synchro', '${horloge.maintenant().toIso8601String()} $e');
      } on Object {
        // Base inutilisable : le bandeau suffit.
      }
      int? n;
      DateTime? depuis;
      try {
        n = await file.taille();
        depuis = await file.plusAncienne();
      } on Object {
        // idem
      }
      _emettre(
        _dernier.copyWith(connexion: EtatConnexion.horsLigne, enAttente: n, erreurInterne: true, attenteDepuis: () => depuis, recues: 0),
      );
    } finally {
      _enCours = false;
    }
    return total;
  }

  Future<DateTime? Function()> _attente(FileEnvoi file) async {
    final d = await file.plusAncienne();
    return () => d;
  }

  Duration _ecart = Duration.zero;
  bool _majRequise = false;

  /// 1) Envoi, parents d'abord. Une ligne refusée pour une contrainte est reportée
  /// (réessayée au prochain cycle) ; on s'arrête quand plus rien n'est à envoyer.
  Future<void> _envoyer(FileEnvoi file) async {
    final applicateur = ApplicateurRevisions(db);
    final restauration = await db.lireEtat('renvoi_restauration') == '1';
    final reportees = <int>{};
    while (true) {
      final lot = await file.lot(AppConfig.tailleLotSynchronisation, exclure: reportees);
      if (lot.isEmpty) break;
      final r = await client.pousser(lignes: lot, appareilId: appareilId, jeton: jeton, versionApp: versionApp, restauration: restauration);
      reportees.addAll(await file.acquitter(r));
      if (r.versionsServeur.isNotEmpty) await applicateur.appliquerLignes(r.versionsServeur, respecterFile: false);
      if (r.traitees == 0) break;
    }
    if (restauration && reportees.isEmpty && await file.taille() == 0) await db.ecrireEtat('renvoi_restauration', '0');
  }

  /// 2) Réception. Renvoie `restaure` si le Serveur a été restauré depuis la dernière fois.
  Future<({int lignes, bool restaure})> _recevoir() async {
    final applicateur = ApplicateurRevisions(db);
    var total = 0;
    var depuis = int.tryParse(await db.lireEtat('derniere_rev_recue') ?? '0') ?? 0;
    final connue = await db.lireEtat('epoque_serveur');
    while (true) {
      final r = await client.tirer(depuis: depuis, appareilId: appareilId, jeton: jeton, versionApp: versionApp);
      if (r.epoque != null && (r.reinitialiser || (connue != null && connue != r.epoque)) && depuis > 0) {
        await _preparerRenvoi();
        await db.ecrireEtat('epoque_serveur', r.epoque!);
        await db.ecrireEtat('derniere_rev_recue', '0');
        return (lignes: total, restaure: true);
      }
      if (r.epoque != null && connue != r.epoque) await db.ecrireEtat('epoque_serveur', r.epoque!);
      _majRequise = r.versionSchema != null && r.versionSchema != db.schemaVersion;
      await applicateur.appliquer(r.page);
      total += r.page.nombreLignes;
      depuis = r.page.jusqua;
      final ecart = _heureAppareil().difference(r.heureServeur);
      final h = horloge;
      if (h is HorlogePartagee) h.regler(ecart);
      await db.ecrireEtat('ecart_horloge_ms', '${ecart.inMilliseconds}');
      _ecart = ecart;
      if (r.page.complet) break;
      _emettre(_dernier.copyWith(recues: total));
    }
    return (lignes: total, restaure: false);
  }

  /// R1 — le Serveur a été restauré d'une sauvegarde : tout ce que cet appareil a vu
  /// changer ces derniers jours repart au Serveur (il ne recrée que ce qu'il a perdu).
  Future<void> _preparerRenvoi() async {
    final depuis = horloge.maintenant().subtract(AppConfig.dureeRenvoiRestauration).toIso8601String();
    await db.transaction(() async {
      for (final t in tablesSynchronisees) {
        if (ReglesEnvoi.tablesServeurSeul.contains(t)) continue;
        await db.customStatement(
          "INSERT INTO sync_file_attente (nom_table, ligne_id, donnees, cree_le, tentatives) "
          "SELECT '$t', id, '', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), 0 FROM $t "
          'WHERE julianday(updated_at) >= julianday(?) '
          "AND id NOT IN (SELECT ligne_id FROM sync_file_attente WHERE nom_table = '$t')",
          [depuis],
        );
      }
      await db.ecrireEtat('renvoi_restauration', '1');
    });
  }

  Future<void> arreter() async {
    _timer?.cancel();
    await _etat.close();
    client.fermer();
  }
}
