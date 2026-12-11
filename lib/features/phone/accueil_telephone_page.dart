import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/bandeau_reseau.dart';
import '../commun/widgets.dart';

/// Accueil du téléphone : « Pièce suivante » en grande carte (§ 5).
/// Les boutons DÉBUT / PAUSE / FIN arrivent avec le module Production.
class AccueilTelephonePage extends ConsumerWidget {
  const AccueilTelephonePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    if (session == null) return const SizedBox.shrink();
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const BandeauReseau(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
            child: Row(children: [
              CircleAvatar(
                backgroundColor: AppColors.bleuAcier,
                child: Text(initiales(session.utilisateur.nom), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(session.utilisateur.nom,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.bleuNuit), overflow: TextOverflow.ellipsis),
              ),
              SelecteurLangue(actuelle: session.utilisateur.langue, onChoisir: (c) => ref.read(sessionProvider.notifier).changerLangue(c)),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text(l.pieceSuivante, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.texteSecondaire, letterSpacing: 1)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(children: [
                    const Icon(Icons.inbox_outlined, size: 56, color: AppColors.bordureChamp),
                    const SizedBox(height: 12),
                    Text(l.aucunePiece, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(l.aucunePieceAide, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.texteSecondaire)),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 64,
                child: OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.qr_code_scanner, size: 28),
                  label: Text(l.scannerFiche, style: const TextStyle(fontSize: 18)),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                key: const Key('changer-utilisateur'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.bleuNuit),
                onPressed: () => ref.read(sessionProvider.notifier).fermer(),
                icon: const Icon(Icons.switch_account_outlined),
                label: Text(l.changerUtilisateur, style: const TextStyle(fontSize: 18)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
