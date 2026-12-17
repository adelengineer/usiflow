import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../production/atelier_pages.dart';
import '../production/sous_traitance_page.dart';
import '../production/commandes_page.dart';
import '../production/devis_page.dart';
import '../production/etapes_pages.dart';
import '../production/journee_page.dart';
import '../production/livraison_page.dart';
import '../production/stock_page.dart';
import '../production/suivi_page.dart';
import '../settings/parametres_page.dart';
import '../todo/a_faire_page.dart';
import 'sections.dart';

/// Visite guidée affichée automatiquement à la première ouverture de chaque écran
/// (désactivée dans les tests d'écrans).
final visiteGuideeAutoProvider = Provider<bool>((ref) => true);

/// Conseils d'un écran : fenêtre courte, numérotée, avec la couleur de l'étape.
Future<void> montrerVisite(BuildContext context, Section section) {
  final l = context.l10n;
  final couleur = section.etape == null ? AppColors.bleuAcier : couleurEtape(section.etape!);
  final conseils = section.visite(l).split('\n').where((x) => x.trim().isNotEmpty).toList();
  return showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      icon: Icon(section.icone, color: couleur, size: 36),
      title: Text('${section.titre(l)} · ${l.visiteTitre}'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < conseils.length; i++)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 250 + 150 * i),
                curve: Curves.easeOut,
                builder: (_, v, child) => Opacity(
                  opacity: v,
                  child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: couleur,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(conseils[i], style: const TextStyle(height: 1.35))),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          key: const Key('visite-compris'),
          style: FilledButton.styleFrom(backgroundColor: couleur),
          onPressed: () => Navigator.of(c).pop(),
          child: Text(l.visiteCompris),
        ),
      ],
    ),
  );
}

/// Contenu d'une section : écran réel ou « en construction ».
class SectionPage extends ConsumerStatefulWidget {
  const SectionPage({super.key, required this.section});
  final Section section;

  @override
  ConsumerState<SectionPage> createState() => _SectionPageState();
}

class _SectionPageState extends ConsumerState<SectionPage> {
  Section get section => widget.section;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _visiteSiPremiereFois());
  }

  Future<void> _visiteSiPremiereFois() async {
    if (!ref.read(visiteGuideeAutoProvider)) return;
    final session = ref.read(sessionProvider);
    if (session == null || !section.autorisee(session.permissions)) return;
    final suivi = ref.read(suiviRepoProvider);
    final cle = 'visite_${section.chemin}';
    if (await suivi.preference(session.id, cle) != null || !mounted) return;
    await suivi.definirPreference(session.id, cle, 'vu', appareilId: ref.read(configAppareilProvider).appareilId);
    if (mounted) await montrerVisite(context, section);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    if (session == null) return const SizedBox.shrink();
    final Widget contenu;
    if (!section.autorisee(session.permissions)) {
      contenu = Bandeau.erreur(l.accesRefuse);
    } else {
      contenu = switch (section) {
        Section.todo => const AFairePage(),
        Section.suivi => const SuiviPage(),
        Section.commandes => const CommandesPage(),
        Section.devis => const DevisPage(),
        Section.preparation => const PreparationPage(),
        Section.affectation => const AffectationPage(),
        Section.saisie => const SaisiePage(),
        Section.sousTraitance => const SousTraitancePage(),
        Section.journee => const JourneePage(),
        Section.achats => const AchatsPage(),
        Section.stock => const StockPage(),
        Section.controle => const ControlePage(),
        Section.tarification => const TarificationPage(),
        Section.livraison => const LivraisonPage(),
        Section.archive => const ArchivePage(),
        Section.notifications => const NotificationsPage(),
        Section.parametres => const ParametresPage(),
      };
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: TitrePage(section.titre(l), sousTitre: section.sousTitre(l))),
              IconButton(
                key: const Key('visite-revoir'),
                tooltip: l.visiteRevoir,
                onPressed: () => montrerVisite(context, section),
                icon: const Icon(Icons.help_outline, color: AppColors.texteSecondaire),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: contenu),
        ],
      ),
    );
  }
}
