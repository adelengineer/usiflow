import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/recherche_repository.dart';
import '../../device/config_appareil.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../network/synchronisation.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../production/alertes_delai.dart';
import '../production/commandes_page.dart' show ouvrirNouvelleCommande;
import '../settings/licence_tab.dart';
import '../settings/parametres_page.dart' show ongletLicence, ongletParametresProvider, ongletSauvegarde;
import '../settings/rappel_copie.dart';
import 'sections.dart';

/// Badges de la barre latérale (compteurs à traiter).
final _badgesProvider = StreamProvider<Map<Section, int>>((ref) {
  return ref
      .watch(tableauDeBordRepoProvider)
      .surveillerCompteurs()
      .map(
        (c) => {
          Section.todo: c.aAffecter + c.rejetees + c.enRetard + c.tempsAVerifier + c.matiereNonAchetee + c.fichesNonRendues,
          Section.affectation: c.aAffecter,
          Section.achats: c.matiereNonAchetee,
          Section.saisie: c.fichesNonRendues,
          Section.notifications: c.rejetees,
        },
      );
});

class _FocusRecherche extends Intent {
  const _FocusRecherche();
}

class _NouvelleCommande extends Intent {
  const _NouvelleCommande();
}

/// Cadre du PC : barre latérale bleu nuit + barre de recherche (maquette).
class DesktopShell extends ConsumerStatefulWidget {
  const DesktopShell({super.key, required this.chemin, required this.child});
  final String chemin;
  final Widget child;

  @override
  ConsumerState<DesktopShell> createState() => _DesktopShellState();
}

class _DesktopShellState extends ConsumerState<DesktopShell> {
  final _focusRecherche = FocusNode();

  @override
  void dispose() {
    _focusRecherche.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    if (session == null) return const SizedBox.shrink();
    final compact = MediaQuery.sizeOf(context).width < AppConfig.largeurCompacte;
    final l = context.l10n;
    final barre = _BarreLaterale(chemin: widget.chemin);

    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.keyK, control: true): _FocusRecherche(),
        SingleActivator(LogicalKeyboardKey.keyN, control: true): _NouvelleCommande(),
      },
      child: Actions(
        actions: {
          _FocusRecherche: CallbackAction<_FocusRecherche>(onInvoke: (_) => _focusRecherche.requestFocus()),
          _NouvelleCommande: CallbackAction<_NouvelleCommande>(
            onInvoke: (_) {
              if (Section.commandes.autorisee(session.permissions)) context.go(Section.commandes.route);
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            drawer: compact ? Drawer(width: AppSizes.largeurBarreLaterale, child: barre) : null,
            body: Row(
              children: [
                if (!compact) SizedBox(width: AppSizes.largeurBarreLaterale, child: barre),
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                        child: Row(
                          children: [
                            if (compact)
                              Builder(
                                builder: (c) => IconButton(onPressed: () => Scaffold.of(c).openDrawer(), icon: const Icon(Icons.menu)),
                              ),
                            Expanded(child: _ChampRecherche(focusNode: _focusRecherche)),
                            const SizedBox(width: 10),
                            BandeauLicence(
                              onOuvrir: Section.parametres.autorisee(session.permissions)
                                  ? () {
                                      ref.read(ongletParametresProvider.notifier).choisir(ongletLicence);
                                      context.go(Section.parametres.route);
                                    }
                                  : null,
                            ),
                            RappelCopieExterne(
                              onOuvrir: Section.parametres.autorisee(session.permissions)
                                  ? () {
                                      ref.read(ongletParametresProvider.notifier).choisir(ongletSauvegarde);
                                      context.go(Section.parametres.route);
                                    }
                                  : null,
                            ),
                            const BoutonAlertesDelai(),
                            if (Section.commandes.autorisee(session.permissions) && !ref.watch(lectureSeuleProvider)) ...[
                              FilledButton.icon(
                                key: const Key('barre-nouvelle-commande'),
                                onPressed: () {
                                  context.go(Section.commandes.route);
                                  ouvrirNouvelleCommande(context);
                                },
                                icon: const Icon(Icons.add),
                                label: Text(l.nouvelleCommande),
                              ),
                              const SizedBox(width: 10),
                            ],
                            SelecteurLangue(
                              actuelle: session.utilisateur.langue,
                              onChoisir: (c) => ref.read(sessionProvider.notifier).changerLangue(c),
                            ),
                          ],
                        ),
                      ),
                      Expanded(child: widget.child),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BarreLaterale extends ConsumerWidget {
  const _BarreLaterale({required this.chemin});
  final String chemin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider)!;
    final badges = ref.watch(_badgesProvider).value ?? const {};
    final sections = Section.values.where((s) => s.autorisee(session.permissions));
    return Container(
      color: AppColors.bleuNuit,
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 2, 8, 16),
            child: Row(
              children: [
                Tooltip(
                  message: l.badgeMetier,
                  child: LogoUsiFlow(taille: 32, badge: iconeMetier(session.permissions)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppConfig.nomProduit,
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      Text(
                        session.utilisateur.nom,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.navTexte, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              child: ListView(
                children: [
                  for (final s in sections)
                    if (!_sectionsFixes.contains(s)) _ElementNav(section: s, actif: chemin == s.route, badge: badges[s] ?? 0),
                ],
              ),
            ),
          ),
          // Notifications et Paramètres toujours visibles, quelle que soit la hauteur de l'écran.
          const Divider(color: Color(0x33FFFFFF), height: 10),
          for (final s in sections)
            if (_sectionsFixes.contains(s)) _ElementNav(section: s, actif: chemin == s.route, badge: badges[s] ?? 0),
          const SizedBox(height: 4),
          const _EtatReseau(),
          const SizedBox(height: 6),
          TextButton.icon(
            key: const Key('deconnexion'),
            style: TextButton.styleFrom(foregroundColor: AppColors.navTexte, alignment: AlignmentDirectional.centerStart),
            onPressed: () => ref.read(sessionProvider.notifier).fermer(),
            icon: const Icon(Icons.logout, size: 18),
            label: Text(l.deconnexion),
          ),
        ],
      ),
    );
  }
}

const _sectionsFixes = {Section.notifications, Section.parametres};

class _ElementNav extends StatelessWidget {
  const _ElementNav({required this.section, required this.actif, required this.badge});
  final Section section;
  final bool actif;
  final int badge;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Material(
      color: actif ? AppColors.navActif : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSizes.rayon),
      child: InkWell(
        key: Key('nav-${section.chemin}'),
        borderRadius: BorderRadius.circular(AppSizes.rayon),
        onTap: () {
          Scaffold.maybeOf(context)?.closeDrawer();
          context.go(section.route);
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              // Repère de couleur de l'étape (palette validée) : on retrouve la même couleur partout.
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 3,
                height: actif ? 22 : 14,
                margin: const EdgeInsetsDirectional.only(end: 9),
                decoration: BoxDecoration(
                  color: section.etape == null
                      ? AppColors.ambre.withValues(alpha: actif ? 1 : 0.7)
                      : couleurEtape(section.etape!).withValues(alpha: actif ? 1 : 0.8),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Icon(section.icone, size: 19, color: actif ? Colors.white : AppColors.navTexte),
              const SizedBox(width: 10),
              Expanded(
                child: Tooltip(
                  message: section.titre(context.l10n),
                  waitDuration: const Duration(milliseconds: 600),
                  child: Text(
                    section.titre(context.l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: actif ? Colors.white : AppColors.navTexte, fontWeight: actif ? FontWeight.w700 : FontWeight.w500),
                  ),
                ),
              ),
              if (badge > 0) Pastille(badge, couleur: section == Section.notifications ? AppColors.rejete : AppColors.badge),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Pied de barre latérale : état du Serveur ou de la connexion, sauvegarde.
class _EtatReseau extends ConsumerWidget {
  const _EtatReseau();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mode = ref.watch(configAppareilProvider).mode;
    final (Color point, String texte) = switch (mode) {
      ModeAppareil.serveur => switch (ref.watch(serveurLocalProvider).value) {
        StatutServeur.demarre => (
          AppColors.enLigne,
          l.serveurActif(ref.watch(appareilsAppairesProvider).value?.where((a) => a.actif && a.type != 'serveur').length ?? 0),
        ),
        StatutServeur.erreur => (AppColors.rouge, l.serveurInjoignable),
        _ => (AppColors.navTexte, l.chargement),
      },
      _ => switch (ref.watch(etatSynchroProvider).value?.connexion) {
        EtatConnexion.connecte => (AppColors.enLigne, l.posteConnecte),
        _ => (AppColors.ambre, l.horsLigne),
      },
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: point, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Tooltip(
                  message: texte,
                  child: Text(texte, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.navTexte, fontSize: 11)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Recherche globale (Ctrl+K), résultats pendant la frappe.
class _ChampRecherche extends ConsumerStatefulWidget {
  const _ChampRecherche({required this.focusNode});
  final FocusNode focusNode;

  @override
  ConsumerState<_ChampRecherche> createState() => _ChampRechercheState();
}

class _ChampRechercheState extends ConsumerState<_ChampRecherche> {
  final _controleur = TextEditingController();

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: RawAutocomplete<ResultatRecherche>(
          focusNode: widget.focusNode,
          textEditingController: _controleur,
          optionsBuilder: (v) => ref.read(rechercheRepoProvider).rechercher(v.text),
          displayStringForOption: (r) => r.numero ?? r.designation,
          onSelected: (_) => context.go(Section.suivi.route),
          fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
            key: const Key('recherche'),
            controller: controller,
            focusNode: focus,
            onSubmitted: (_) => onSubmit(),
            decoration: InputDecoration(
              hintText: l.rechercher,
              prefixIcon: const Icon(Icons.search, color: AppColors.texteSecondaire),
              suffixIcon: Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.bordure),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Ctrl+K',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 11, color: AppColors.texteSecondaire),
                  ),
                ),
              ),
            ),
          ),
          optionsViewBuilder: (context, onSelected, options) => Align(
            alignment: AlignmentDirectional.topStart,
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560, maxHeight: 420),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final r in options)
                      ListTile(
                        onTap: () => onSelected(r),
                        title: Text.rich(
                          TextSpan(
                            children: [
                              if (r.numero != null)
                                TextSpan(
                                  text: '${r.numero} · ',
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              TextSpan(text: r.designation),
                            ],
                          ),
                        ),
                        subtitle: r.societe == null ? null : Text(r.societe!),
                        trailing: Etiquette(EtapeCode.depuisCode(r.etape) == null ? r.etape : l.etape(EtapeCode.depuisCode(r.etape)!)),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(l.rechercheAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
