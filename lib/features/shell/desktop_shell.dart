import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/util/disque_plein.dart';
import '../../data/repositories/recherche_repository.dart';
import '../../device/config_appareil.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../network/synchronisation.dart';
import '../../providers.dart';
import '../assistance/sante_widgets.dart' show alerteSante;
import '../commun/alerte_barre.dart';
import '../commun/disposition.dart';
import '../commun/filtres.dart' show nomClient;
import '../commun/widgets.dart';
import '../production/alertes_delai.dart';
import '../production/aller_a.dart';
import '../production/atelier_pages.dart' show compteursAFaireProvider;
import '../production/commun_production.dart' show EtiquetteEtape;
import '../production/commandes_page.dart' show ouvrirNouvelleCommande;
import '../settings/licence_tab.dart';
import '../settings/parametres_page.dart' show ongletLicence, ongletParametresProvider, ongletSauvegarde;
import '../settings/rappel_copie.dart';
import 'sections.dart';

/// Badges de la barre latérale (compteurs à traiter).
final _badgesProvider = Provider<Map<Section, int>>((ref) {
  final c = ref.watch(compteursAFaireProvider).value;
  if (c == null) return const {};
  return {
    Section.todo:
        // Les pièces rejetées sont déjà dans « À affecter ».
        c.aAffecter +
        c.enRetard +
        c.tempsAVerifier +
        c.matiereNonAchetee +
        c.fichesNonRendues +
        c.messages +
        c.controlesAtelier +
        c.pointagesAVerifier +
        c.sousTraitance +
        c.achatsAlertes +
        c.chequesEchus,
    Section.affectation: c.aAffecter,
    Section.achats: c.matiereNonAchetee + c.achatsAlertes,
    Section.saisie: c.fichesNonRendues,
    Section.notifications: c.rejetees + c.messages,
    Section.controle: c.controlesAtelier + c.controle,
    Section.preparation: c.preparation,
    Section.tarification: c.tarification,
    Section.livraison: c.livraison,
    Section.journee: c.pointagesAVerifier,
    Section.sousTraitance: c.sousTraitance,
  };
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
    ref.watch(dispositionProvider);
    final repliee = !compact && ref.read(dispositionProvider.notifier).drapeau(cleMenuReplie);
    final barre = _BarreLaterale(chemin: widget.chemin, repliee: repliee);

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
              if (session.permissions.confirme(EtapeCode.commande) && !ref.read(lectureSeuleProvider)) {
                context.go(Section.commandes.route);
                ouvrirNouvelleCommande(context);
              }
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
                if (!compact) SizedBox(width: repliee ? largeurMenuReplie : AppSizes.largeurBarreLaterale, child: barre),
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                        child: Row(
                          children: [
                            if (compact)
                              Builder(
                                builder: (c) => IconButton(
                                  tooltip: l.ouvrirMenu,
                                  onPressed: () => Scaffold.of(c).openDrawer(),
                                  icon: const Icon(Icons.menu),
                                ),
                              ),
                            Expanded(child: _RechercheAlertes(focusRecherche: _focusRecherche)),
                            const BoutonAlertesDelai(),
                            if (widget.chemin != Section.commandes.route && // la page Commandes a déjà ce bouton
                                session.permissions.confirme(EtapeCode.commande) &&
                                !ref.watch(lectureSeuleProvider)) ...[
                              _BoutonNouvelleCommande(
                                // Fenêtre étroite : le « + » seul (info-bulle), la recherche garde sa place.
                                court: MediaQuery.sizeOf(context).width < 1280,
                                onPressed: () {
                                  context.go(Section.commandes.route);
                                  ouvrirNouvelleCommande(context);
                                },
                              ),
                              const SizedBox(width: 10),
                            ],
                            if (Section.notifications.autorisee(session.permissions)) ...[
                              _Cloche(actif: widget.chemin == Section.notifications.route),
                              const SizedBox(width: 4),
                            ],
                            const _MenuDisposition(),
                            const SizedBox(width: 4),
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

/// La recherche et les alertes de cet ordinateur, sur une seule ligne.
class _RechercheAlertes extends ConsumerWidget {
  const _RechercheAlertes({required this.focusRecherche});
  final FocusNode focusRecherche;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session == null) return const SizedBox.shrink();
    VoidCallback? vers(int onglet) => Section.parametres.autorisee(session.permissions)
        ? () {
            ref.read(ongletParametresProvider.notifier).choisir(onglet);
            context.go(Section.parametres.route);
          }
        : null;
    return ValueListenableBuilder<bool>(
      valueListenable: disquePleinSignale,
      builder: (context, plein, _) => RechercheEtAlertes(
        recherche: _ChampRecherche(focusNode: focusRecherche),
        alertes: [
          ?alerteLicence(context, ref, vers(ongletLicence)),
          ?alerteCopieExterne(context, ref, vers(ongletSauvegarde)),
          ?alerteSante(context, ref),
          ?alerteSauvegarde(context, ref, vers(ongletSauvegarde), plein: plein),
        ],
      ),
    );
  }
}

const cleMenuReplie = 'menu.replie';
const largeurMenuReplie = 72.0;

class _BarreLaterale extends ConsumerStatefulWidget {
  const _BarreLaterale({required this.chemin, this.repliee = false});
  final String chemin;
  final bool repliee;

  @override
  ConsumerState<_BarreLaterale> createState() => _BarreLateraleState();
}

class _BarreLateraleState extends ConsumerState<_BarreLaterale> {
  /// La barre de défilement et la liste doivent partager le même contrôleur (Windows).
  final _defilement = ScrollController();

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chemin = widget.chemin;
    final repliee = widget.repliee;
    final l = context.l10n;
    final session = ref.watch(sessionProvider)!;
    final badges = ref.watch(_badgesProvider);
    bool ok(Section s) => s.autorisee(session.permissions);
    Widget element(Section s, {double hauteur = _ElementNav.hauteurMax}) =>
        _ElementNav(section: s, actif: chemin == s.route, badge: badges[s] ?? 0, repliee: repliee, hauteur: hauteur);
    final groupes = [
      for (final g in GroupeNav.values)
        if (g.sections.any(ok)) (g, g.sections.where(ok).toList()),
    ];
    final nombre = groupes.fold(0, (n, g) => n + g.$2.length);
    final basculer = IconButton(
      key: const Key('replier-menu'),
      tooltip: repliee ? l.deplierMenu : l.replierMenu,
      visualDensity: VisualDensity.compact,
      color: AppColors.navTexte,
      onPressed: () => ref.read(dispositionProvider.notifier).definir(cleMenuReplie, (!repliee).toString()),
      icon: Icon(repliee ? Icons.keyboard_double_arrow_right : Icons.keyboard_double_arrow_left, size: 20),
    );
    final enTete = repliee
        ? Column(
            children: [
              Tooltip(
                message: session.utilisateur.nom,
                child: LogoUsiFlow(taille: 32, badge: iconeMetier(session.permissions)),
              ),
              if (Scaffold.maybeOf(context)?.hasDrawer != true) basculer,
            ],
          )
        : Row(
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
              if (Scaffold.maybeOf(context)?.hasDrawer != true) basculer,
            ],
          );
    return Container(
      color: AppColors.bleuNuit,
      padding: EdgeInsets.fromLTRB(repliee ? 8 : 12, 14, repliee ? 8 : 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: EdgeInsetsDirectional.fromSTEB(repliee ? 0 : 8, 2, repliee ? 0 : 4, 6), child: enTete),
          Expanded(
            // Les lignes se resserrent pour que tout le menu, jusqu'à Archive, tienne dans la
            // fenêtre ; le menu ne défile que si elle est vraiment petite.
            child: LayoutBuilder(
              builder: (context, c) {
                final titres = groupes.length * (repliee ? 9.0 : _hauteurTitreGroupe);
                final hauteur = nombre == 0
                    ? _ElementNav.hauteurMax
                    : ((c.maxHeight - titres) / nombre - _ElementNav.ecart).floorToDouble().clamp(
                        _ElementNav.hauteurMin,
                        _ElementNav.hauteurMax,
                      );
                return Scrollbar(
                  controller: _defilement,
                  thumbVisibility: true,
                  child: ListView(
                    key: const Key('menu-lateral'),
                    controller: _defilement,
                    children: [
                      for (final (g, sections) in groupes) ...[
                        if (repliee)
                          const Divider(color: Color(0x22FFFFFF), height: 9, indent: 8, endIndent: 8)
                        else
                          Container(
                            height: _hauteurTitreGroupe,
                            alignment: AlignmentDirectional.bottomStart,
                            padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 8, 2),
                            child: Text(
                              g.titre(l).toUpperCase(),
                              key: Key('groupe-${g.name}'),
                              maxLines: 1,
                              style: const TextStyle(
                                color: Color(0x99B9C6D6),
                                fontSize: 10.5,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        for (final s in sections) element(s, hauteur: hauteur),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          // Paramètres toujours visible en bas, séparé de l'état du Serveur.
          const Divider(color: Color(0x33FFFFFF), height: 8),
          if (ok(Section.parametres)) element(Section.parametres),
          if (repliee) ...[
            const SizedBox(height: 6),
            const _EtatReseau(repliee: true),
            IconButton(
              key: const Key('deconnexion'),
              tooltip: l.deconnexion,
              color: AppColors.navTexte,
              onPressed: () => ref.read(sessionProvider.notifier).fermer(),
              icon: const Icon(Icons.logout, size: 18),
            ),
          ] else
            Row(
              children: [
                const Expanded(child: _EtatReseau()),
                Tooltip(
                  message: l.deconnexion,
                  child: TextButton.icon(
                    key: const Key('deconnexion'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.navTexte,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(40, 40),
                      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 12),
                    ),
                    onPressed: () => ref.read(sessionProvider.notifier).fermer(),
                    icon: const Icon(Icons.logout, size: 16),
                    label: Text(l.deconnexionCourt),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  static const _hauteurTitreGroupe = 22.0;
}

/// Cloche des notifications (pièces rejetées à réaffecter) avec leur nombre.
class _Cloche extends ConsumerWidget {
  const _Cloche({required this.actif});
  final bool actif;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(_badgesProvider)[Section.notifications] ?? 0;
    return IconButton(
      key: const Key('nav-notifications'),
      tooltip: Section.notifications.titre(context.l10n),
      isSelected: actif,
      onPressed: () => context.go(Section.notifications.route),
      icon: Badge(
        isLabelVisible: n > 0,
        backgroundColor: AppColors.rejete,
        label: Text('$n'),
        child: Icon(
          n > 0 ? Icons.notifications_active : Icons.notifications_outlined,
          color: n > 0 ? AppColors.rejete : AppColors.texteSecondaire,
        ),
      ),
    );
  }
}

/// Menu « Disposition » : replier le menu latéral, revenir à la disposition d'origine.
class _MenuDisposition extends ConsumerWidget {
  const _MenuDisposition();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    ref.watch(dispositionProvider);
    final repliee = ref.read(dispositionProvider.notifier).drapeau(cleMenuReplie);
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          key: const Key('disposition-replier'),
          leadingIcon: Icon(repliee ? Icons.keyboard_double_arrow_right : Icons.keyboard_double_arrow_left),
          onPressed: () => ref.read(dispositionProvider.notifier).definir(cleMenuReplie, (!repliee).toString()),
          child: Text(repliee ? l.deplierMenu : l.replierMenu),
        ),
        MenuItemButton(
          key: const Key('disposition-reinitialiser'),
          leadingIcon: const Icon(Icons.restart_alt),
          onPressed: () async {
            await ref.read(dispositionProvider.notifier).reinitialiser();
            if (context.mounted) afficherMessage(context, l.dispositionReinitialisee);
          },
          child: Text(l.reinitialiserDisposition),
        ),
      ],
      builder: (context, c, _) => IconButton(
        key: const Key('menu-disposition'),
        tooltip: l.disposition,
        onPressed: () => c.isOpen ? c.close() : c.open(),
        icon: const Icon(Icons.dashboard_customize_outlined, color: AppColors.texteSecondaire),
      ),
    );
  }
}

class _ElementNav extends StatefulWidget {
  const _ElementNav({required this.section, required this.actif, required this.badge, this.repliee = false, this.hauteur = hauteurMax});
  final Section section;
  final bool actif;
  final int badge;
  final bool repliee;

  /// Hauteur d'une ligne, resserrée quand la fenêtre est basse.
  final double hauteur;
  static const hauteurMax = 36.0, hauteurMin = 28.0, ecart = 1.0;

  @override
  State<_ElementNav> createState() => _ElementNavState();
}

class _ElementNavState extends State<_ElementNav> {
  @override
  void initState() {
    super.initState();
    _montrerSiActif();
  }

  @override
  void didUpdateWidget(_ElementNav ancien) {
    super.didUpdateWidget(ancien);
    if (widget.actif && !ancien.actif) _montrerSiActif();
  }

  /// L'écran ouvert reste visible dans le menu, même quand celui-ci défile
  /// (petits écrans : Livraison, Archive étaient cachés sous Paramètres).
  void _montrerSiActif() {
    if (!widget.actif) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || Scrollable.maybeOf(context) == null) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: const Duration(milliseconds: 150),
      );
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        duration: const Duration(milliseconds: 150),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final actif = widget.actif;
    final badge = widget.badge;
    final repliee = widget.repliee;
    final titre = section.titre(context.l10n);
    final couleurRepere = section.etape == null
        ? AppColors.ambre.withValues(alpha: actif ? 1 : 0.7)
        : couleurEtape(section.etape!).withValues(alpha: actif ? 1 : 0.8);
    final icone = Icon(section.icone, size: 19, color: actif ? Colors.white : AppColors.navTexte);
    return Padding(
      padding: const EdgeInsets.only(bottom: _ElementNav.ecart),
      child: Tooltip(
        message: titre,
        waitDuration: Duration(milliseconds: repliee ? 200 : 600),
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
              height: widget.hauteur,
              padding: EdgeInsets.symmetric(horizontal: repliee ? 6 : 12),
              child: repliee
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 3,
                          height: actif ? 22 : 14,
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          decoration: BoxDecoration(color: couleurRepere, borderRadius: BorderRadius.circular(2)),
                        ),
                        Badge(isLabelVisible: badge > 0, label: Text('$badge'), backgroundColor: AppColors.badge, child: icone),
                      ],
                    )
                  : Row(
                      children: [
                        // Repère de couleur de l'étape (palette validée) : on retrouve la même couleur partout.
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 3,
                          height: actif ? 22 : 14,
                          margin: const EdgeInsetsDirectional.only(end: 9),
                          decoration: BoxDecoration(color: couleurRepere, borderRadius: BorderRadius.circular(2)),
                        ),
                        icone,
                        const SizedBox(width: 10),
                        Expanded(
                          child: TexteAjuste(
                            titre,
                            style: TextStyle(
                              color: actif ? Colors.white : AppColors.navTexte,
                              fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (badge > 0) ...[const SizedBox(width: 6), Pastille(badge, couleur: AppColors.badge)],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pied de barre latérale : état du Serveur ou de la connexion, sauvegarde.
class _EtatReseau extends ConsumerWidget {
  const _EtatReseau({this.repliee = false});
  final bool repliee;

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
    if (repliee) {
      return Tooltip(
        message: texte,
        child: Center(
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: point, shape: BoxShape.circle),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(color: point, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Tooltip(
                  message: texte,
                  // « Serveur actif » puis le nombre d'appareils sur la 2e ligne (plus de texte coupé).
                  child: Text(
                    texte.replaceFirst(' · ', '\n'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.navTexte, fontSize: 11, height: 1.3),
                  ),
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

  /// La dernière recherche n'a rien trouvé : le dire, au lieu de ne rien montrer.
  final _rien = ValueNotifier(false);

  @override
  void dispose() {
    _rien.dispose();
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
          optionsBuilder: (v) async {
            final r = await ref.read(rechercheRepoProvider).rechercher(v.text, parClient: ref.read(voitClientsProvider));
            if (mounted && _controleur.text == v.text) _rien.value = r.isEmpty && v.text.trim().isNotEmpty;
            return r;
          },
          displayStringForOption: (r) => r.numero ?? r.designation,
          onSelected: (r) {
            _controleur.clear();
            widget.focusNode.unfocus();
            allerALaPiece(context, ref, r.pieceId);
          },
          fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
            key: const Key('recherche'),
            controller: controller,
            focusNode: focus,
            onSubmitted: (_) => onSubmit(),
            decoration: InputDecoration(
              hintText: MediaQuery.sizeOf(context).width < 1300 ? l.rechercherCourt : l.rechercher,
              prefixIcon: const Icon(Icons.search, color: AppColors.texteSecondaire),
              suffixIcon: Padding(
                padding: const EdgeInsets.all(10),
                child: ValueListenableBuilder(
                  valueListenable: _rien,
                  builder: (_, rien, touches) => rien
                      ? Align(
                          widthFactor: 1,
                          child: Text(l.rechercheAucun, style: const TextStyle(fontSize: 12, color: AppColors.orange)),
                        )
                      : touches!,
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
          ),
          optionsViewBuilder: (context, onSelected, options) => Align(
            alignment: AlignmentDirectional.topStart,
            child: Builder(
              builder: (context) => Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560, maxHeight: 420),
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: [
                      for (final (i, r) in options.indexed)
                        ListTile(
                          key: Key('resultat-${r.pieceId}'),
                          // La ligne choisie au clavier (flèches), ouverte par Entrée.
                          selected: AutocompleteHighlightedOption.of(context) == i,
                          selectedTileColor: AppColors.infoFond,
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
                          // L'étape est sous le nom : la liste reste lisible même étroite.
                          subtitle: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (r.societe != null) Text(nomClient(context, r.societe!)),
                              if (r.annulee)
                                Etiquette(l.commandeAnnuleeCourt, fond: AppColors.erreurFond, couleur: AppColors.rouge)
                              else
                                EtiquetteEtape(r.etape),
                            ],
                          ),
                          trailing: BoutonFiche(pieceId: r.pieceId),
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
      ),
    );
  }
}

class _BoutonNouvelleCommande extends StatelessWidget {
  const _BoutonNouvelleCommande({required this.court, required this.onPressed});
  final bool court;
  final VoidCallback onPressed;

  static const _cle = Key('barre-nouvelle-commande');

  @override
  Widget build(BuildContext context) {
    final texte = context.l10n.nouvelleCommande;
    return court
        ? IconButton.filled(key: _cle, tooltip: texte, onPressed: onPressed, icon: const Icon(Icons.add))
        : FilledButton.icon(key: _cle, onPressed: onPressed, icon: const Icon(Icons.add), label: Text(texte));
  }
}
