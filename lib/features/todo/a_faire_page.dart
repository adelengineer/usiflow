import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/tableau_de_bord_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../shell/sections.dart';

final _compteursProvider = StreamProvider<CompteursAFaire>((ref) => ref.watch(tableauDeBordRepoProvider).surveillerCompteurs());
final _machinesProvider = StreamProvider<List<Machine>>((ref) => ref.watch(tableauDeBordRepoProvider).surveillerMachines());

/// « À faire maintenant » : tuiles par type d'action + état des machines (maquette).
class AFairePage extends ConsumerWidget {
  const AFairePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = ref.watch(_compteursProvider).value ?? const CompteursAFaire();
    final machines = ref.watch(_machinesProvider).value ?? const [];
    final tuiles = [
      (l.tuileAAffecter, l.tuileAideAAffecter, c.aAffecter, AppColors.bleuAcier, Section.affectation),
      (l.tuileRejetees, l.tuileAideRejetees, c.rejetees, AppColors.rejete, Section.notifications),
      (l.tuileEnRetard, l.tuileAideEnRetard, c.enRetard, AppColors.rouge, Section.suivi),
      (l.tuileTempsAVerifier, l.tuileAideTempsAVerifier, c.tempsAVerifier, const Color(0xFF9A3412), Section.controle),
      (l.tuileMatiereNonAchetee, l.tuileAideMatiereNonAchetee, c.matiereNonAchetee, AppColors.neutreTexte, Section.achats),
      (l.tuileFichesNonRendues, l.tuileAideFichesNonRendues, c.fichesNonRendues, AppColors.alerteTexte, Section.saisie),
    ];
    return ListView(padding: const EdgeInsets.only(bottom: 32), children: [
      LayoutBuilder(builder: (context, box) {
        final colonnes = (box.maxWidth / 190).floor().clamp(1, 6);
        final largeur = (box.maxWidth - (colonnes - 1) * 12) / colonnes;
        return Wrap(spacing: 12, runSpacing: 12, children: [
          for (final t in tuiles)
            SizedBox(
              width: largeur,
              child: _Tuile(titre: t.$1, aide: t.$2, valeur: t.$3, couleur: t.$4, onTap: () => context.go(t.$5.route)),
            ),
        ]);
      }),
      const SizedBox(height: 24),
      Text(l.machines, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.bleuNuit)),
      const SizedBox(height: 10),
      if (machines.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              const Icon(Icons.precision_manufacturing_outlined, color: AppColors.texteSecondaire),
              const SizedBox(width: 12),
              Expanded(child: Text(l.aucuneMachine, style: const TextStyle(color: AppColors.texteSecondaire))),
            ]),
          ),
        )
      else
        Wrap(spacing: 12, runSpacing: 12, children: [
          for (final m in machines)
            SizedBox(
              width: 240,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(m.statut == 'en_panne' ? l.machineEnPanne : l.machineActive,
                        style: TextStyle(color: m.statut == 'en_panne' ? AppColors.rouge : AppColors.vert, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
        ]),
    ]);
  }
}

class _Tuile extends StatelessWidget {
  const _Tuile({required this.titre, required this.aide, required this.valeur, required this.couleur, required this.onTap});
  final String titre;
  final String aide;
  final int valeur;
  final Color couleur;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
          side: const BorderSide(color: AppColors.bordure),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: couleur, width: 4))),
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$valeur', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: couleur)),
              Text(titre, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(aide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            ]),
          ),
        ),
      );
}
