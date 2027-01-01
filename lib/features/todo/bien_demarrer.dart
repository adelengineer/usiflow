import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/tableau_de_bord_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../production/commandes_page.dart' show ouvrirNouvelleCommande;
import '../settings/parametres_page.dart';
import '../shell/sections.dart';

final premiersPasProvider = StreamProvider<PremiersPas>((ref) => ref.watch(tableauDeBordRepoProvider).surveillerPremiersPas());

/// PC neuf : les premières étapes, dans l'ordre, chacune ouvre le bon écran.
/// Seulement pour l'administrateur, sur le Serveur (lui seul règle l'atelier).
class CarteBienDemarrer extends ConsumerWidget {
  const CarteBienDemarrer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final admin = ref.watch(sessionProvider)?.permissions.estAdmin ?? false;
    final serveur = ref.watch(peutModifierParametresProvider);
    if (!admin || !serveur) return const SizedBox.shrink();
    final pas = ref.watch(premiersPasProvider).value;
    if (pas == null || !pas.afficher) return const SizedBox.shrink();
    void parametres(int onglet) {
      ref.read(ongletParametresProvider.notifier).choisir(onglet);
      context.go(Section.parametres.route);
    }

    final etapes = [
      ('entreprise', l.bienDemarrerEntreprise, Icons.store_outlined, pas.entreprise, () => parametres(ongletEntreprise)),
      ('machines', l.bienDemarrerMachines, Icons.precision_manufacturing_outlined, pas.machines, () => parametres(ongletMachines)),
      ('utilisateurs', l.bienDemarrerUtilisateurs, Icons.people_outline, pas.utilisateurs, () => parametres(ongletUtilisateurs)),
      ('telephone', l.bienDemarrerTelephone, Icons.qr_code_2, pas.telephone, () => parametres(ongletAppareils)),
      (
        'commande',
        l.bienDemarrerCommande,
        Icons.add_shopping_cart,
        pas.commande,
        () {
          context.go(Section.commandes.route);
          ouvrirNouvelleCommande(context);
        },
      ),
    ];
    final prochaine = etapes.indexWhere((e) => !e.$4);
    return Card(
      key: const Key('bien-demarrer'),
      margin: const EdgeInsets.only(bottom: 18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l.bienDemarrerTitre} (${l.bienDemarrerFaites(pas.faites)})',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                      ),
                      Text(l.bienDemarrerAide, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
                    ],
                  ),
                ),
                TextButton(
                  key: const Key('bien-demarrer-masquer'),
                  onPressed: () => ref.read(parametresRepoProvider).ecrire(PremiersPas.cleMasque, true),
                  child: Text(l.bienDemarrerMasquer),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final (i, e) in etapes.indexed)
              ListTile(
                key: Key('bien-demarrer-${e.$1}'),
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                tileColor: i == prochaine ? AppColors.infoFond : null,
                leading: Icon(e.$4 ? Icons.check_circle : e.$3, color: e.$4 ? AppColors.vert : AppColors.bleuAcier),
                title: Text(
                  '${i + 1}. ${e.$2}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: i == prochaine ? FontWeight.w700 : FontWeight.w500,
                    color: e.$4 ? AppColors.texteSecondaire : AppColors.bleuNuit,
                  ),
                ),
                trailing: e.$4 ? null : const Icon(Icons.chevron_right),
                onTap: e.$5,
              ),
            if (!(ref.watch(travailReelProvider).value ?? true))
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('bien-demarrer-demo'),
                  // La carte « Mode Démo » est en haut de l'onglet Entreprise.
                  onPressed: () => parametres(ongletEntreprise),
                  icon: const Icon(Icons.science_outlined),
                  label: Text(l.bienDemarrerDemo),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
