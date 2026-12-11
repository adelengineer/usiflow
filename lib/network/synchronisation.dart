import 'dart:async';

import 'package:drift/drift.dart';

import '../core/util/horloge.dart';
import '../data/db/database.dart';
import 'client_serveur.dart';
import 'serveur_local.dart';

/// Applique sur l'appareil les lignes reçues du Serveur (le Serveur fait autorité).
class ApplicateurRevisions {
  ApplicateurRevisions(this.db);
  final AppDatabase db;

  Future<void> appliquer(PageRevisions page) => db.transaction(() async {
        for (final t in tablesSynchronisees) {
          final lignes = page.tables[t];
          if (lignes == null) continue;
          for (final l in lignes) {
            final cols = l.keys.toList();
            final marques = List.filled(cols.length, '?').join(', ');
            await db.customStatement(
              'INSERT OR REPLACE INTO $t (${cols.join(', ')}) VALUES ($marques)',
              [for (final c in cols) l[c]],
            );
          }
        }
        await db.ecrireEtat('derniere_rev_recue', '${page.jusqua}');
      });
}

enum EtatConnexion { inconnu, connecte, horsLigne, refuse }

class EtatSynchro {
  const EtatSynchro({
    this.connexion = EtatConnexion.inconnu,
    this.derniereSynchro,
    this.enAttente = 0,
    this.ecartHorloge = Duration.zero,
  });
  final EtatConnexion connexion;
  final DateTime? derniereSynchro;

  /// Actions locales pas encore envoyées au Serveur.
  final int enAttente;

  /// Heure de l'appareil − heure du Serveur (alerte si grand, § 7 « ساعة موثوقة »).
  final Duration ecartHorloge;

  EtatSynchro copyWith({EtatConnexion? connexion, DateTime? derniereSynchro, int? enAttente, Duration? ecartHorloge}) =>
      EtatSynchro(
        connexion: connexion ?? this.connexion,
        derniereSynchro: derniereSynchro ?? this.derniereSynchro,
        enAttente: enAttente ?? this.enAttente,
        ecartHorloge: ecartHorloge ?? this.ecartHorloge,
      );
}

/// Synchronisation d'un appareil client (poste client ou téléphone).
///
/// Phase 1 : réception (Serveur → appareil), incrémentale par rev.
/// L'envoi de la file d'attente locale (`sync_file_attente`) arrive avec les
/// écrans de production.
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

  /// Tire toutes les pages disponibles. Renvoie le nombre de lignes reçues.
  Future<int> synchroniser() async {
    if (_enCours) return 0;
    _enCours = true;
    var total = 0;
    try {
      var depuis = int.tryParse(await db.lireEtat('derniere_rev_recue') ?? '0') ?? 0;
      final applicateur = ApplicateurRevisions(db);
      while (true) {
        final r = await client.tirer(depuis: depuis, appareilId: appareilId, jeton: jeton, versionApp: versionApp);
        await applicateur.appliquer(r.page);
        total += r.page.nombreLignes;
        depuis = r.page.jusqua;
        final ecart = horloge.maintenant().difference(r.heureServeur);
        await db.ecrireEtat('ecart_horloge_ms', '${ecart.inMilliseconds}');
        if (r.page.complet) break;
      }
      final attente = await (db.selectOnly(db.syncFileAttente)..addColumns([db.syncFileAttente.seq.count()])).getSingle();
      _emettre(_dernier.copyWith(
        connexion: EtatConnexion.connecte,
        derniereSynchro: horloge.maintenant(),
        enAttente: attente.read(db.syncFileAttente.seq.count()) ?? 0,
      ));
    } on ReseauException catch (e) {
      _emettre(_dernier.copyWith(connexion: e.erreur == ErreurReseau.nonAutorise ? EtatConnexion.refuse : EtatConnexion.horsLigne));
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
