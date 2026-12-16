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
    // B4 — heure de l'appareil décalée : les DÉBUT / FIN seraient faux.
    final decalage = etat.ecartHorloge.inMinutes.abs();
    final bandeau = _bande(context, ref, etat, couleur, enLigne, texte);
    if (decalage < 2) return bandeau;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bandeau,
        Material(
          key: const Key('bandeau-horloge'),
          color: AppColors.rouge,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.schedule, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.horlogeDecalee(decalage),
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
