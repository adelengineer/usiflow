import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/sauvegarde/sauvegarde_service.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/alerte_barre.dart';

/// Vrai dès que l'atelier a saisi un client ou une commande à lui (la démo ne compte pas) :
/// avant, il n'y a rien à copier sur une clé USB.
final donneesReellesProvider = StreamProvider<bool>((ref) => ref.watch(tableauDeBordRepoProvider).surveillerDonneesReelles());

/// Barre du haut : rappel « Copie USB à faire » quand aucune copie externe n'a été faite
/// depuis [SauvegardeService.joursRappelCopieExterne] jours sur cet appareil (Serveur ou poste).
/// [ouvrir] mène à Paramètres → Sauvegarde (null : pas d'accès aux Paramètres → rien).
AlerteBarre? alerteCopieExterne(BuildContext context, WidgetRef ref, VoidCallback? ouvrir) {
  if (ouvrir == null || ref.watch(sauvegardeServiceProvider).value == null) return null;
  if (ref.watch(donneesReellesProvider).value != true) return null;
  final jours = ref.watch(joursDepuisCopieExterneProvider);
  if (jours.isLoading) return null;
  final j = jours.value;
  if (j != null && j < SauvegardeService.joursRappelCopieExterne) return null;
  final l = context.l10n;
  return AlerteBarre(
    cle: 'rappel-copie-externe',
    icone: Icons.usb,
    texte: l.rappelCopieExterne,
    aide: l.rappelCopieExterneAide,
    couleur: AppColors.orange,
    fond: AppColors.alerteFond,
    couleurTexte: AppColors.alerteTexte,
    action: ouvrir,
  );
}

const delaiAlerteSauvegarde = Duration(hours: 48);

/// J3 — barre du haut : disque plein, sauvegarde automatique ratée, ou aucune copie
/// depuis plus de 48 h (avant, visible seulement dans Paramètres → Sauvegarde).
/// [plein] : valeur de [disquePleinSignale], écoutée par la barre.
AlerteBarre? alerteSauvegarde(BuildContext context, WidgetRef ref, VoidCallback? ouvrir, {required bool plein}) {
  final l = context.l10n;
  final service = ref.watch(sauvegardeServiceProvider).value;
  final echec = ref.watch(echecSauvegardeProvider);
  final echecExport = ref.watch(echecExportProvider);
  final liste = ref.watch(sauvegardesListeProvider).value;
  final maintenant = ref.read(horlogeProvider).maintenant().toLocal();
  final ancienne = service != null && liste != null && liste.isNotEmpty && maintenant.difference(liste.first.date) > delaiAlerteSauvegarde;
  final (String? court, String long) = plein
      ? (l.disquePleinCourt, l.disquePlein)
      : echec != null
      ? (l.sauvegardeEchoueeCourt, l.sauvegardeEchouee)
      : ancienne
      ? (l.sauvegardeEchoueeCourt, l.sauvegardeAncienne)
      : echecExport != null
      ? (l.exportExcelEchoueCourt, l.exportExcelEchoue)
      : (null, '');
  if (court == null) return null;
  return AlerteBarre(
    cle: 'alerte-sauvegarde',
    icone: plein ? Icons.storage : Icons.backup_outlined,
    texte: court,
    aide: long,
    couleur: AppColors.rouge,
    fond: AppColors.erreurFond,
    action: ouvrir,
  );
}
