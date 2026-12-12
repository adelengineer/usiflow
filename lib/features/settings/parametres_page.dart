import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'appareils_tab.dart';
import 'atelier_tabs.dart';
import 'clients_tab.dart';
import 'etapes_motifs_tabs.dart';
import 'machines_tab.dart';
import 'roles_tab.dart';
import 'utilisateurs_tab.dart';

/// Paramètres : tout ce que l'atelier configure sans programmation (§ 4).
class ParametresPage extends ConsumerWidget {
  const ParametresPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierParametresProvider);
    final referentiel = ref.watch(peutModifierReferentielProvider);
    final onglets = <(String, Widget)>[
      (l.ongletUtilisateurs, const UtilisateursTab()),
      (l.ongletMachines, const MachinesTab()),
      (l.ongletClients, const ClientsTab()),
      (l.ongletRoles, const RolesTab()),
      (l.ongletEtapes, const EtapesTab()),
      (l.ongletMotifs, const MotifsTab()),
      (l.ongletMatieres, const MatieresTab()),
      (l.ongletAppareils, const AppareilsTab()),
      (l.ongletTarification, const _OngletAVenir()),
      (l.ongletNumerotation, const NumerotationTab()),
      (l.ongletEntreprise, const EntrepriseTab()),
    ];
    return DefaultTabController(
      length: onglets.length,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!modifiable) ...[Bandeau.alerte(referentiel ? l.modificationPartielleSurPoste : l.modificationSurServeur), const SizedBox(height: 10)],
        Container(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.bordure))),
          child: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final o in onglets) Tab(key: Key('onglet-${o.$1}'), text: o.$1)],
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
