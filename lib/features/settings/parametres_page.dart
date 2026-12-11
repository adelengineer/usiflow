import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'appareils_tab.dart';
import 'roles_tab.dart';
import 'utilisateurs_tab.dart';

/// Paramètres : tout ce que l'atelier configure sans programmation (§ 4).
class ParametresPage extends ConsumerWidget {
  const ParametresPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierParametresProvider);
    final onglets = <(String, Widget)>[
      (l.ongletUtilisateurs, const UtilisateursTab()),
      (l.ongletRoles, const RolesTab()),
      (l.ongletAppareils, const AppareilsTab()),
      (l.ongletMachines, const _OngletAVenir()),
      (l.ongletEtapes, const _OngletAVenir()),
      (l.ongletMotifs, const _OngletAVenir()),
      (l.ongletTarification, const _OngletAVenir()),
      (l.ongletNumerotation, const _OngletAVenir()),
      (l.ongletEntreprise, const _OngletAVenir()),
    ];
    return DefaultTabController(
      length: onglets.length,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!modifiable) ...[Bandeau.alerte(l.modificationSurServeur), const SizedBox(height: 10)],
        Container(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.bordure))),
          child: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final o in onglets) Tab(text: o.$1)],
          ),
        ),
        const SizedBox(height: 14),
        Expanded(child: TabBarView(children: [for (final o in onglets) o.$2])),
      ]),
    );
  }
}

class _OngletAVenir extends StatelessWidget {
  const _OngletAVenir();

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: Bandeau(context.l10n.moduleAVenir)),
      );
}
