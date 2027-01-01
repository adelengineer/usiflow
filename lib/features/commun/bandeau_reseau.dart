import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/util/disque_plein.dart';
import '../../l10n/l10n.dart';
import '../../network/synchronisation.dart';
import '../../providers.dart';
import '../assistance/assistance_providers.dart';
import '../assistance/sante_widgets.dart' show messageSante;

/// Bande fixe : vert = connecté, orange = hors ligne, avec actions en attente (§ 5 UX).
class BandeauReseau extends ConsumerWidget {
  const BandeauReseau({super.key, this.alertesSeules = false});

  /// Sans la bande verte / orange (l'en-tête du téléphone dit déjà s'il est connecté).
  final bool alertesSeules;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final etat = ref.watch(etatSynchroProvider).value ?? const EtatSynchro();
    final enLigne = etat.connexion == EtatConnexion.connecte;
    final couleur = enLigne ? AppColors.vert : AppColors.orange;
    final texte = switch (etat.connexion) {
      EtatConnexion.connecte => l.connecteAuPc,
      EtatConnexion.refuse => l.appareilDesactive,
      _ => l.horsLigne,
    };
    // B4 — heure de l'appareil décalée : les DÉBUT / FIN seraient faux.
    final decalage = etat.ecartHorloge.inMinutes.abs();
    final bandeau = alertesSeules ? const SizedBox.shrink() : _bande(context, ref, etat, couleur, enLigne, texte);
    final depuis = etat.attenteDepuis;
    final attente = depuis == null || etat.enAttente == 0 ? Duration.zero : ref.read(horlogeProvider).maintenant().difference(depuis);
    final sante = messageSante(l, ref.watch(santeProvider).value, serveur: false);
    final serveur = ref.watch(versionServeurProvider).value;
    final alertes = [
      if (sante != null) (const Key('bandeau-sante'), Icons.health_and_safety_outlined, sante.$2),
      if (etat.erreurInterne) (const Key('bandeau-erreur-synchro'), Icons.error_outline, l.erreurSynchroInterne),
      // J1 — du travail reste sur ce seul appareil : s'il est perdu ou désinstallé, il est perdu.
      if (attente >= AppConfig.alerteNonEnvoye)
        (const Key('bandeau-non-envoye'), Icons.cloud_off, l.travailNonEnvoye(etat.enAttente, attente.inMinutes)),
      if (etat.miseAJourRequise) (const Key('bandeau-mise-a-jour'), Icons.system_update, l.miseAJourRequise),
      // Un seul des deux appareils a été mis à jour : dire lequel il reste à faire.
      if (!etat.miseAJourRequise && serveur != null && comparerVersions(serveur, versionApplication) != 0)
        (
          const Key('bandeau-version'),
          Icons.system_update,
          comparerVersions(serveur, versionApplication) < 0
              ? l.pcAMettreAJour(serveur, versionApplication)
              : l.appareilAMettreAJour(serveur, versionApplication),
        ),
      if (decalage >= 2) (const Key('bandeau-horloge'), Icons.schedule, l.horlogeDecalee(decalage)),
    ];
    return ValueListenableBuilder<bool>(
      valueListenable: disquePleinSignale,
      builder: (context, plein, _) =>
          _avecAlertes(bandeau, [if (plein) (const Key('bandeau-disque-plein'), Icons.storage, l.disquePlein), ...alertes]),
    );
  }

  Widget _avecAlertes(Widget bandeau, List<(Key, IconData, String)> alertes) {
    if (alertes.isEmpty) return bandeau;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bandeau,
        for (final (cle, icone, texte) in alertes)
          Material(
            key: cle,
            color: AppColors.rouge,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                children: [
                  Icon(icone, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      texte,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _bande(BuildContext context, WidgetRef ref, EtatSynchro etat, Color couleur, bool enLigne, String texte) {
    final l = context.l10n;
    return Material(
      color: couleur,
      child: InkWell(
        onTap: () => ref.read(syncServiceProvider)?.synchroniser(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Icon(enLigne ? Icons.wifi : Icons.wifi_off, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  texte,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                etat.recues > 0
                    ? l.synchroEnCours(etat.recues)
                    : etat.enAttente == 0
                    ? l.toutEstEnvoye
                    : l.actionsEnAttente(etat.enAttente),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
