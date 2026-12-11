import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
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
        Section.parametres => const ParametresPage(),
        _ => const _EnConstruction(),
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

class _EnConstruction extends StatelessWidget {
  const _EnConstruction();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(children: [
              const Icon(Icons.construction_outlined, size: 48, color: AppColors.ambre),
              const SizedBox(height: 12),
              Text(l.moduleAVenirTitre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.bleuNuit)),
              const SizedBox(height: 8),
              Text(l.moduleAVenir, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.texteSecondaire)),
            ]),
          ),
        ),
      ),
    );
  }
}
