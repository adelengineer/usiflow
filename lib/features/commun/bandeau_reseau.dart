import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../network/synchronisation.dart';
import '../../providers.dart';

/// Bande fixe : vert = connecté, orange = hors ligne, avec actions en attente (§ 5 UX).
class BandeauReseau extends ConsumerWidget {
  const BandeauReseau({super.key});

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
    return Material(
      color: couleur,
      child: InkWell(
        onTap: () => ref.read(syncServiceProvider)?.synchroniser(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                etat.enAttente == 0 ? l.toutEstEnvoye : l.actionsEnAttente(etat.enAttente),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
