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
