import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../production/atelier_pages.dart';
import '../production/commandes_page.dart';
import '../production/etapes_pages.dart';
import '../production/journee_page.dart';
import '../production/livraison_page.dart';
import '../production/suivi_page.dart';
import '../settings/parametres_page.dart';
import '../todo/a_faire_page.dart';
import 'sections.dart';

/// Contenu d'une section : écran réel ou « en construction ».
class SectionPage extends ConsumerWidget {
  const SectionPage({super.key, required this.section});
  final Section section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        Section.preparation => const PreparationPage(),
        Section.affectation => const AffectationPage(),
        Section.saisie => const SaisiePage(),
        Section.journee => const JourneePage(),
        Section.achats => const AchatsPage(),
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TitrePage(section.titre(l), sousTitre: section.sousTitre(l)),
        const SizedBox(height: 16),
        Expanded(child: contenu),
      ]),
    );
  }
}
