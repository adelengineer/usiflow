import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../assistance/sante_widgets.dart' show SanteTab;
import '../commun/widgets.dart';
import '../production/pointages_a_verifier.dart' show CarteHoraires;
import 'appareils_tab.dart';
import 'natures_tab.dart';
import 'atelier_tabs.dart';
import 'clients_tab.dart';
import 'etapes_motifs_tabs.dart';
import 'impression_tab.dart';
import 'licence_tab.dart';
import 'machines_tab.dart';
import 'roles_tab.dart';
import 'utilisateurs_tab.dart';

/// Rubriques ouvertes directement depuis la barre du haut (rappel USB, licence) et de « Bien démarrer ».
const ongletUtilisateurs = 0;
const ongletMachines = 1;
const ongletAppareils = 9;
const ongletEntreprise = 12;
const ongletSauvegarde = 14;
const ongletLicence = 15;

/// Onglet ouvert, gardé quand on revient sur Paramètres.
final ongletParametresProvider = NotifierProvider<_OngletParametres, int>(_OngletParametres.new);

class _OngletParametres extends Notifier<int> {
  @override
  int build() => 0;
  void choisir(int i) => state = i;
}

/// Paramètres : tout ce que l'atelier configure sans programmation (§ 4).
/// Liste verticale des rubriques à gauche (toutes visibles, aucune coupée), contenu à droite.
class ParametresPage extends ConsumerWidget {
  const ParametresPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierParametresProvider);
    final referentiel = ref.watch(peutModifierReferentielProvider);
    final onglets = <(String, IconData, Widget)>[
      (l.ongletUtilisateurs, Icons.people_outline, const UtilisateursTab()),
      (l.ongletMachines, Icons.precision_manufacturing_outlined, const MachinesTab()),
      (l.ongletClients, Icons.business_outlined, const ClientsTab()),
      (l.ongletRoles, Icons.admin_panel_settings_outlined, const RolesTab()),
      (l.ongletEtapes, Icons.linear_scale, const EtapesTab()),
      (l.ongletMotifs, Icons.list_alt_outlined, const MotifsTab()),
      (l.ongletNaturesOperation, Icons.alt_route, const NaturesTab()),
      (l.horairesTitre, Icons.schedule, const SingleChildScrollView(child: CarteHoraires())),
      (l.ongletMatieres, Icons.category_outlined, const MatieresTab()),
      (l.ongletAppareils, Icons.devices_outlined, const AppareilsTab()),
      (l.ongletTarification, Icons.calculate_outlined, const TarificationTab()),
      (l.ongletNumerotation, Icons.pin_outlined, const NumerotationTab()),
      (l.ongletEntreprise, Icons.store_outlined, const EntrepriseTab()),
      (l.ongletImpression, Icons.print_outlined, const ImpressionTab()),
      (l.ongletSauvegarde, Icons.backup_outlined, const SauvegardeTab()),
      (l.ongletLicence, Icons.verified_outlined, const LicenceTab()),
      (l.santeOnglet, Icons.health_and_safety_outlined, const SanteTab()),
    ];
    final actif = ref.watch(ongletParametresProvider).clamp(0, onglets.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!modifiable) ...[
          Bandeau.alerte(referentiel ? l.modificationPartielleSurPoste : l.modificationSurServeur),
          const SizedBox(height: 10),
        ],
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 230,
                child: Card(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    children: [
                      for (final (i, o) in onglets.indexed)
                        ListTile(
                          key: Key('onglet-${o.$1}'),
                          dense: true,
                          selected: i == actif,
                          selectedTileColor: AppColors.infoFond,
                          selectedColor: AppColors.bleuNuit,
                          leading: Icon(o.$2, size: 20),
                          title: Text(
                            o.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: i == actif ? FontWeight.w700 : FontWeight.w500),
                          ),
                          onTap: () => ref.read(ongletParametresProvider.notifier).choisir(i),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: KeyedSubtree(key: ValueKey('parametres-$actif'), child: onglets[actif].$3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
