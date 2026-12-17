import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../core/sauvegarde/sauvegarde_service.dart';
import '../../core/theme/app_theme.dart';
import '../../providers.dart';

/// Barre du haut : rappel « Copie USB à faire » quand aucune copie externe n'a été faite
/// depuis [SauvegardeService.joursRappelCopieExterne] jours sur cet appareil (Serveur ou poste).
class RappelCopieExterne extends ConsumerWidget {
  const RappelCopieExterne({super.key, this.onOuvrir});

  /// Ouvre Paramètres → Sauvegarde (null : pas d'accès aux Paramètres → rien n'est affiché).
  final VoidCallback? onOuvrir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (onOuvrir == null || ref.watch(sauvegardeServiceProvider).value == null) return const SizedBox.shrink();
    final jours = ref.watch(joursDepuisCopieExterneProvider);
    if (jours.isLoading) return const SizedBox.shrink();
    final j = jours.value;
    if (j != null && j < SauvegardeService.joursRappelCopieExterne) return const SizedBox.shrink();
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: Tooltip(
        message: l.rappelCopieExterneAide,
        child: ActionChip(
          key: const Key('rappel-copie-externe'),
          backgroundColor: AppColors.alerteFond,
          side: BorderSide(color: AppColors.orange.withValues(alpha: 0.5)),
          avatar: const Icon(Icons.usb, color: AppColors.orange, size: 18),
          label: Text(
            l.rappelCopieExterne,
            style: const TextStyle(color: AppColors.alerteTexte, fontWeight: FontWeight.w600),
          ),
          onPressed: onOuvrir,
        ),
      ),
    );
  }
}

/// J3 — barre du haut : disque plein, sauvegarde automatique ratée, ou aucune copie
/// depuis plus de 48 h (avant, visible seulement dans Paramètres → Sauvegarde).
class AlerteSauvegarde extends ConsumerWidget {
  const AlerteSauvegarde({super.key, this.onOuvrir});
  final VoidCallback? onOuvrir;

  static const delaiAlerte = Duration(hours: 48);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final service = ref.watch(sauvegardeServiceProvider).value;
    final echec = ref.watch(echecSauvegardeProvider);
    final echecExport = ref.watch(echecExportProvider);
    final liste = ref.watch(sauvegardesListeProvider).value;
    return ValueListenableBuilder<bool>(
      valueListenable: disquePleinSignale,
      builder: (context, plein, _) {
        final maintenant = ref.read(horlogeProvider).maintenant().toLocal();
        final ancienne = service != null && liste != null && liste.isNotEmpty && maintenant.difference(liste.first.date) > delaiAlerte;
        final (String? court, String long) = plein
            ? (l.disquePleinCourt, l.disquePlein)
            : echec != null
            ? (l.sauvegardeEchoueeCourt, l.sauvegardeEchouee)
            : ancienne
            ? (l.sauvegardeEchoueeCourt, l.sauvegardeAncienne)
            : echecExport != null
            ? (l.exportExcelEchoueCourt, l.exportExcelEchoue)
            : (null, '');
        if (court == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: Tooltip(
            message: long,
            child: ActionChip(
              key: const Key('alerte-sauvegarde'),
              backgroundColor: AppColors.erreurFond,
              side: BorderSide(color: AppColors.rouge.withValues(alpha: 0.5)),
              avatar: Icon(plein ? Icons.storage : Icons.backup_outlined, color: AppColors.rouge, size: 18),
              label: Text(court, style: const TextStyle(color: AppColors.rouge, fontWeight: FontWeight.w600)),
              onPressed: onOuvrir,
            ),
          ),
        );
      },
    );
  }
}
