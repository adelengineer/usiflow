import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../commun/cible.dart';
import '../commun/filtres.dart';
import '../production/aller_a.dart';
import '../production/atelier_pages.dart';
import '../production/commandes_page.dart' show ListePiecesDialog;
import '../production/suivi_page.dart' show filtreSuiviProvider;
import '../production/machine_en_direct.dart';
import '../../data/repositories/atelier_repository.dart' show PieceAAffecter;
import '../../data/repositories/devis_repository.dart';
import '../production/devis_page.dart' show devisListeProvider, joursRelanceDevisProvider;
import '../../data/repositories/tableau_de_bord_repository.dart';
import '../../l10n/l10n.dart';
import '../commun/widgets.dart';
import '../../providers.dart';
import '../../router.dart';
import '../shell/sections.dart';
import 'bien_demarrer.dart';

/// « À faire maintenant » : tuiles par type d'action + état des machines (maquette).
class AFairePage extends ConsumerWidget {
  const AFairePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = ref.watch(compteursAFaireProvider).value ?? const CompteursAFaire();
    final machines = ref.watch(filesMachinesProvider).value ?? const [];
    // D2 — devis envoyés sans réponse depuis N jours.
    final maintenant = ref.watch(horlogeProvider).maintenant();
    final joursRelance = ref.watch(joursRelanceDevisProvider).value ?? DevisRepository.joursRelanceDefaut;
    final devisARelancer = (ref.watch(devisListeProvider).value ?? const []).where((d) => d.aRelancer(maintenant, joursRelance)).length;
    // Le même compte que la liste d'Affectation, avec ses deux parties.
    final aAffecter = ref.watch(aAffecterProvider).value ?? const <PieceAAffecter>[];
    final suite = aAffecter.where(operationSuivante).length;
    final tuiles = [
      (
        l.tuileAAffecter,
        suite == 0 ? l.tuileAideAAffecter : l.tuileAAffecterDetail(aAffecter.length - suite, suite),
        c.aAffecter,
        AppColors.bleuAcier,
        Section.affectation,
      ),
      (l.tuileRejetees, l.tuileAideRejetees, c.rejetees, AppColors.rejete, Section.notifications),
      (l.tuileEnRetard, l.tuileAideEnRetard, c.enRetard, AppColors.rouge, Section.suivi),
      (l.tuileTempsAVerifier, l.tuileAideTempsAVerifier, c.tempsAVerifier, const Color(0xFF9A3412), Section.controle),
      (l.tuileMatiereNonAchetee, l.tuileAideMatiereNonAchetee, c.matiereNonAchetee, AppColors.neutreTexte, Section.achats),
      (l.tuileAchatsRetard, l.tuileAideAchatsRetard, c.achatsAlertes, AppColors.rouge, Section.achats),
      (l.tuileFichesNonRendues, l.tuileAideFichesNonRendues, c.fichesNonRendues, AppColors.alerteTexte, Section.saisie),
      (l.pointagesAVerifier, l.pointagesAVerifierAide, c.pointagesAVerifier, AppColors.orange, Section.journee),
      (l.tuileSousTraitance, l.tuileAideSousTraitance, c.sousTraitance, AppColors.orange, Section.sousTraitance),
      (l.tuileMessages, l.tuileAideMessages, c.messages, AppColors.rouge, Section.notifications),
      (l.tuileControlesAtelier, l.tuileAideControlesAtelier, c.controlesAtelier, AppColors.bleuAcier, Section.controle),
      (l.tuileDevisARelancer, l.tuileAideDevisARelancer, devisARelancer, AppColors.orange, Section.devis),
      (l.chequesAEncaisser, l.tuileAideChequesEchus, c.chequesEchus, AppColors.vert, Section.livraison),
    ];
    final permissions = ref.watch(sessionProvider)?.permissions;
    // La tuile amène à la liste exacte (filtre, onglet), pas seulement à l'écran.
    void ouvrir(Section s, String titre) {
      if (titre == l.tuileTempsAVerifier) {
        showDialog<void>(
          context: context,
          builder: (_) => ListePiecesDialog(titre: titre, aide: l.tempsNonSaisiListe, requete: (commandeId: null, tempsNonSaisi: true)),
        );
        return;
      }
      if (titre == l.tuileEnRetard) ref.read(filtreSuiviProvider.notifier).definir(const FiltreListe(enRetard: true));
      if (titre == l.chequesAEncaisser) ref.read(cibleProvider.notifier).viser('', s, onglet: OngletLivraison.aEncaisser);
      context.go(s.route);
    }

    final voitAffectation = permissions != null && Section.affectation.autorisee(permissions);
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const CarteBienDemarrer(),
        LayoutBuilder(
          builder: (context, box) {
            final colonnes = (box.maxWidth / 190).floor().clamp(1, 5);
            final largeur = (box.maxWidth - (colonnes - 1) * 12) / colonnes;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final t in tuiles)
                  SizedBox(
                    width: largeur,
                    child: _Tuile(
                      titre: t.$1,
                      aide: t.$2,
                      valeur: t.$3,
                      couleur: t.$4,
                      alerte: t.$5 == Section.suivi,
                      onTap: permissions != null && t.$5.autorisee(permissions) ? () => ouvrir(t.$5, t.$1) : null,
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                l.machines,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
              ),
            ),
            OutlinedButton.icon(
              key: const Key('ouvrir-ecran-atelier'),
              onPressed: () => context.push(Routes.ecranAtelier),
              icon: const Icon(Icons.tv),
              label: Text(l.ecranAtelier),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (machines.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const Icon(Icons.precision_manufacturing_outlined, color: AppColors.texteSecondaire),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l.aucuneMachine, style: const TextStyle(color: AppColors.texteSecondaire)),
                  ),
                ],
              ),
            ),
          )
        else
          // Grille qui occupe toute la largeur (plus de vide à droite).
          LayoutBuilder(
            builder: (context, box) {
              final colonnes = (box.maxWidth / 240).floor().clamp(1, 8);
              final largeur = (box.maxWidth - (colonnes - 1) * 12) / colonnes;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final f in machines)
                    SizedBox(
                      width: largeur,
                      child: CarteMachineEnDirect(
                        f: f,
                        // Un clic ouvre la file de cette machine.
                        onTap: !voitAffectation
                            ? null
                            : () {
                                ref
                                    .read(cibleProvider.notifier)
                                    .viser(f.machine.id, Section.affectation, numero: f.machine.nom, machineId: f.machine.id);
                                context.go(Section.affectation.route);
                              },
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _Tuile extends StatelessWidget {
  const _Tuile({
    required this.titre,
    required this.aide,
    required this.valeur,
    required this.couleur,
    required this.onTap,
    this.alerte = false,
  });
  final bool alerte;
  final String titre;
  final String aide;
  final int valeur;
  final Color couleur;
  final VoidCallback? onTap;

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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          color: alerte && valeur > 0 ? couleur.withValues(alpha: 0.06) : null,
          border: Border(
            top: BorderSide(color: couleur, width: valeur > 0 ? 6 : 4),
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: valeur.toDouble()),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => Text(
                '${v.round()}',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: couleur),
              ),
            ),
            TexteAjuste(titre, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            // Hauteur fixe de 2 lignes : les tuiles restent alignées.
            SizedBox(
              height: 32,
              child: Text(
                aide,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
