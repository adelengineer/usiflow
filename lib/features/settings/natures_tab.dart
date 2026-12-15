import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/natures_operation.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../production/commun_production.dart';

/// Paramètres → Types d'opération : usinage, traitement thermique, traitement de
/// surface… et ceux de l'atelier ; pour chacun : dehors par défaut + sous-traitant habituel.
class NaturesTab extends ConsumerWidget {
  const NaturesTab({super.key});

  Future<void> _enregistrer(BuildContext context, WidgetRef ref, List<NatureOperation> l) => executer(
    context,
    () => ref
        .read(parametresRepoProvider)
        .ecrire(NaturesOperation.cle, NaturesOperation.versJson(l), appareilId: ref.read(acteurProvider).appareilId),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final natures = ref.watch(naturesOperationProvider).value ?? NaturesOperation.depuisJson(null);
    List<NatureOperation> avec(int i, NatureOperation n) => [...natures]..[i] = n;
    return ListView(
      children: [
        Text(
          l.ongletNaturesOperation,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
        ),
        const SizedBox(height: 4),
        Text(l.naturesAide, style: const TextStyle(color: AppColors.texteSecondaire)),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              for (final (i, n) in natures.indexed) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  key: Key('nature-${n.code}'),
                  leading: Icon(
                    n.externe ? Icons.local_shipping_outlined : Icons.home_work_outlined,
                    color: n.actif ? (n.externe ? AppColors.orange : AppColors.bleuAcier) : AppColors.bordureChamp,
                  ),
                  title: Text(
                    libelleNature(l, n.code, natures),
                    style: TextStyle(fontWeight: FontWeight.w600, color: n.actif ? null : AppColors.texteSecondaire),
                  ),
                  subtitle: n.externe && (n.fournisseur ?? '').isNotEmpty ? Text('${l.sousTraitantHabituel} : ${n.fournisseur}') : null,
                  trailing: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      if (n.code != NaturesOperation.usinage) ...[
                        Text(l.dehorsParDefaut, style: const TextStyle(fontSize: 12)),
                        Switch(
                          key: Key('nature-externe-${n.code}'),
                          value: n.externe,
                          onChanged: (v) => _enregistrer(context, ref, avec(i, n.copie(externe: v))),
                        ),
                        IconButton(
                          tooltip: l.sousTraitantHabituel,
                          onPressed: () async {
                            final f = await demanderTexte(context, titre: l.sousTraitantHabituel, initial: n.fournisseur);
                            if (f == null || !context.mounted) return;
                            await _enregistrer(
                              context,
                              ref,
                              avec(i, f.trim().isEmpty ? n.copie(effacerFournisseur: true) : n.copie(fournisseur: f.trim())),
                            );
                          },
                          icon: const Icon(Icons.storefront_outlined),
                        ),
                        if (!n.deBase)
                          IconButton(
                            tooltip: l.actionModifier,
                            onPressed: () async {
                              final t = await demanderTexte(context, titre: l.actionModifier, initial: n.libelle);
                              if (t == null || t.trim().isEmpty || !context.mounted) return;
                              await _enregistrer(context, ref, avec(i, n.copie(libelle: t.trim())));
                            },
                            icon: const Icon(Icons.edit_outlined),
                          ),
                        IconButton(
                          tooltip: n.actif ? l.actionArchiver : l.actionReactiver,
                          onPressed: () => _enregistrer(context, ref, avec(i, n.copie(actif: !n.actif))),
                          icon: Icon(n.actif ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            key: const Key('ajouter-nature'),
            onPressed: () async {
              final t = await demanderTexte(context, titre: l.nouvelleNatureTitre);
              if (t == null || t.trim().isEmpty || !context.mounted) return;
              final code = NaturesOperation.nouveauCode(t, natures.map((n) => n.code));
              await _enregistrer(context, ref, [...natures, NatureOperation(code: code, libelle: t.trim())]);
            },
            icon: const Icon(Icons.add),
            label: Text(l.ajouterNature),
          ),
        ),
      ],
    );
  }
}
