import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'commun_production.dart';
import '../../core/util/delais.dart';

/// Clé `parametre` : nombre de jours avant le délai pour l'alerte « bientôt ».
const cleAlerteDelaiJours = 'alerte_delai_jours';

final joursAlerteDelaiProvider = StreamProvider<int>(
  (ref) => ref
      .watch(parametresRepoProvider)
      .surveiller<Object>(cleAlerteDelaiJours)
      .map((v) => v is int ? v : (v is num ? v.toInt() : AppConfig.alerteDelaiJours)),
);

/// Recalcule « maintenant » toutes les 10 minutes (une pièce devient en retard sans aucune écriture).
final _ticAlertesProvider = StreamProvider<int>((ref) => Stream.periodic(const Duration(minutes: 10), (i) => i + 1));

final alertesDelaiProvider = StreamProvider<List<PieceSuivi>>((ref) {
  ref.watch(_ticAlertesProvider);
  final jours = ref.watch(joursAlerteDelaiProvider).value ?? AppConfig.alerteDelaiJours;
  return ref.watch(suiviRepoProvider).surveillerAlertesDelai(joursAvant: jours);
});

/// (en retard, bientôt) parmi les alertes.
(List<PieceSuivi>, List<PieceSuivi>) separerAlertes(List<PieceSuivi> a, DateTime maintenant) =>
    (a.where((p) => delaiDepasse(p.delai, maintenant)).toList(), a.where((p) => !delaiDepasse(p.delai, maintenant)).toList());

/// Pastille de la barre du haut : « ⚠ 3 en retard · 2 bientôt ». Clic → liste.
/// Prévient aussi (bandeau) quand une nouvelle pièce passe en retard.
class BoutonAlertesDelai extends ConsumerStatefulWidget {
  const BoutonAlertesDelai({super.key});
  @override
  ConsumerState<BoutonAlertesDelai> createState() => _BoutonAlertesDelaiState();
}

class _BoutonAlertesDelaiState extends ConsumerState<BoutonAlertesDelai> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  Set<String>? _retardsConnus;

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final maintenant = ref.watch(horlogeProvider).maintenant();
    ref.listen(alertesDelaiProvider, (_, suivant) {
      final liste = suivant.value;
      if (liste == null) return;
      final retards = separerAlertes(liste, ref.read(horlogeProvider).maintenant()).$1;
      final ids = retards.map((p) => p.piece.id).toSet();
      final nouveaux = _retardsConnus == null ? const <PieceSuivi>[] : retards.where((p) => !_retardsConnus!.contains(p.piece.id)).toList();
      _retardsConnus = ids;
      if (nouveaux.isNotEmpty && context.mounted) {
        _pulse.forward(from: 0).then((_) => _pulse.reverse());
        afficherMessage(context, l.nouvellePieceEnRetard('${nouveaux.first.numero} · ${nouveaux.first.piece.designation}'), erreur: true);
      }
    });
    final liste = ref.watch(alertesDelaiProvider).value ?? const <PieceSuivi>[];
    if (liste.isEmpty) return const SizedBox.shrink();
    final (retard, bientot) = separerAlertes(liste, maintenant);
    final couleur = retard.isNotEmpty ? AppColors.rouge : AppColors.orange;
    final fond = retard.isNotEmpty ? AppColors.erreurFond : AppColors.alerteFond;
    final texte = [
      if (retard.isNotEmpty) l.enRetardCompte(retard.length),
      if (bientot.isNotEmpty) l.bientotCompte(bientot.length),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: ScaleTransition(
        scale: Tween(begin: 1.0, end: 1.12).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeOut)),
        child: ActionChip(
          key: const Key('alertes-delai'),
          avatar: Icon(Icons.warning_amber_rounded, color: couleur, size: 18),
          label: Text(
            texte,
            style: TextStyle(color: couleur, fontWeight: FontWeight.w700),
          ),
          backgroundColor: fond,
          side: BorderSide(color: couleur.withValues(alpha: 0.4)),
          onPressed: () => showDialog<void>(context: context, builder: (_) => const _DialogAlertes()),
        ),
      ),
    );
  }
}

class _DialogAlertes extends ConsumerWidget {
  const _DialogAlertes();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final liste = ref.watch(alertesDelaiProvider).value ?? const <PieceSuivi>[];
    final jours = ref.watch(joursAlerteDelaiProvider).value ?? AppConfig.alerteDelaiJours;
    final etapes = ref.watch(etapesParCodeProvider);
    final (retard, bientot) = separerAlertes(liste, ref.watch(horlogeProvider).maintenant());
    Widget section(String titre, List<PieceSuivi> ps, Color couleur) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            titre,
            style: TextStyle(fontWeight: FontWeight.w700, color: couleur),
          ),
        ),
        for (final p in ps) LignePiece(p: p, sousTitre: Text('${p.societe} · ${nomEtape(l, etapes, p.piece.etapeActuelle)}')),
      ],
    );
    return AlertDialog(
      title: Text(l.alertesDelaiTitre),
      content: SizedBox(
        width: 620,
        child: ListView(
          shrinkWrap: true,
          children: [
            if (retard.isNotEmpty) section(l.enRetardCompte(retard.length), retard, AppColors.rouge),
            if (bientot.isNotEmpty) section(l.bientotTitre(jours), bientot, AppColors.orange),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionFermer))],
    );
  }
}
