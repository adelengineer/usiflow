import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/diagnostic/controle_sante.dart';
import '../../core/diagnostic/journal_erreurs.dart';
import '../../core/diagnostic/rapport_erreur.dart';
import '../../core/util/disque_plein.dart';
import '../../device/config_appareil.dart';
import '../../network/client_serveur.dart' show ReseauException;
import '../../providers.dart';

/// Dernier dossier de sauvegarde utilisé, écrit à côté de la base : quand elle ne s'ouvre
/// plus, l'écran de secours sait encore où sont les copies.
const fichierDossierSauvegarde = 'dossier-sauvegarde.txt';

File fichierBaseDans(Directory donnees) => File('${donnees.path}${Platform.pathSeparator}${AppConfig.nomBaseDeDonnees}.sqlite');

/// Contrôle de santé : au démarrage, puis toutes les [AppConfig.intervalleControleSante].
/// null : pas de dossier de données (tests) ou appareil pas encore configuré.
class SanteNotifier extends AsyncNotifier<ResultatSante?> {
  @override
  Future<ResultatSante?> build() async {
    if (ref.watch(dossierDonneesProvider) == null || ref.watch(configAppareilProvider.select((c) => c.mode)) == null) return null;
    final t = Timer.periodic(AppConfig.intervalleControleSante, (_) => unawaited(refaire()));
    ref.onDispose(t.cancel);
    return _controler();
  }

  Future<void> refaire() async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final r = await _controler();
    if (ref.mounted) state = AsyncData(r);
  }

  Future<ResultatSante?> _controler() async {
    final donnees = ref.read(dossierDonneesProvider)!;
    Directory? dossier;
    try {
      dossier = (await ref.read(sauvegardeServiceProvider.future))?.dossier;
      if (dossier != null) {
        await File('${donnees.path}${Platform.pathSeparator}$fichierDossierSauvegarde').writeAsString(dossier.path, flush: true);
      }
    } on Object catch (e, pile) {
      // Base illisible ou disque plein : le contrôle continue, c'est lui qui le dira.
      signalerSiDisquePlein(e);
      journalErreurs.noter('sante', e, pile);
    }
    final r = await controlerSante(
      base: fichierBaseDans(donnees),
      maintenant: ref.read(horlogeProvider).maintenant(),
      dossierSauvegardes: dossier,
    );
    if (r.baseIntacte == false) journalErreurs.noter('sante', 'PRAGMA quick_check : base endommagée');
    return r;
  }
}

final santeProvider = AsyncNotifierProvider<SanteNotifier, ResultatSante?>(SanteNotifier.new);

/// Note dans le journal les erreurs des données affichées à l'écran.
final class ObservateurErreurs extends ProviderObserver {
  const ObservateurErreurs();

  @override
  void providerDidFail(ProviderObserverContext context, Object error, StackTrace stackTrace) {
    // Hors ligne : situation normale de l'atelier, pas une panne.
    if (error is ReseauException) return;
    journalErreurs.noter('application', error, stackTrace);
  }
}

/// Rapport d'erreur complet de cet appareil.
Future<RapportErreur> creerRapport(WidgetRef ref, String description) async {
  final config = ref.read(configAppareilProvider);
  final synchro = config.mode == null || config.mode == ModeAppareil.serveur ? null : ref.read(etatSynchroProvider).value;
  final db = ref.read(databaseProvider);
  Future<T?> si<T>(Future<T> f) async {
    try {
      return await f;
    } on Object {
      return null;
    }
  }

  final sauvegardes = ref.read(sauvegardeServiceProvider).value == null ? null : await si(ref.read(sauvegardesListeProvider.future));
  final derniereErreur = synchro == null ? null : await si(db.lireEtat('derniere_erreur_synchro'));
  return RapportErreur.creer(
    ContexteRapport(
      version: versionApplication,
      maintenant: ref.read(horlogeProvider).maintenant(),
      mode: config.mode?.name,
      langue: ref.read(localeProvider).languageCode,
      appareilId: config.appareilId,
      db: db,
      sante: ref.read(santeProvider).value,
      sauvegardes: sauvegardes,
      licence: ref.read(etatLicenceProvider).value,
      synchro: synchro == null
          ? null
          : {
              'connexion': synchro.connexion.name,
              'dernière synchro': synchro.derniereSynchro?.toIso8601String() ?? 'aucune',
              'actions en attente': '${synchro.enAttente}',
              'lignes refusées': '${synchro.rejets}',
              'écart d\'horloge': '${synchro.ecartHorloge.inMinutes} min',
              'mise à jour requise': synchro.miseAJourRequise ? 'oui' : 'non',
              'dernière erreur': ?derniereErreur,
            },
    ),
    description: description,
  );
}
