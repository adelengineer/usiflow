import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';

/// Disposition des écrans choisie par l'utilisateur (largeurs des panneaux et des
/// colonnes, colonnes masquées, menu replié), enregistrée par utilisateur
/// (préférences synchronisées, clés « disp.* ») : on la retrouve sur tous les PC.
class DispositionNotifier extends Notifier<Map<String, String>> {
  static const prefixe = 'disp.';

  @override
  Map<String, String> build() {
    final id = ref.watch(sessionProvider)?.id;
    if (id != null) {
      ref.read(suiviRepoProvider).preferences(id, prefixe).then((m) {
        if (ref.mounted && m.isNotEmpty) state = {...m, ...state};
      });
    }
    return const {};
  }

  String? valeur(String cle) => state['$prefixe$cle'];

  double? nombre(String cle) => double.tryParse(valeur(cle) ?? '');

  bool drapeau(String cle) => valeur(cle) == 'true';

  Set<String> ensemble(String cle) => {...?valeur(cle)?.split(',').where((e) => e.isNotEmpty)};

  /// Change une valeur ; [enregistrer] = false pendant un glissement (enregistré au relâchement).
  void definir(String cle, String v, {bool enregistrer = true}) {
    state = {...state, '$prefixe$cle': v};
    if (enregistrer) _enregistrer(cle);
  }

  void enregistrer(String cle) => _enregistrer(cle);

  void _enregistrer(String cle) {
    final id = ref.read(sessionProvider)?.id;
    final v = state['$prefixe$cle'];
    if (id == null || v == null) return;
    ref.read(suiviRepoProvider).definirPreference(id, '$prefixe$cle', v, appareilId: ref.read(configAppareilProvider).appareilId);
  }

  void basculer(String cle, String element) {
    final e = ensemble(cle);
    e.contains(element) ? e.remove(element) : e.add(element);
    definir(cle, e.join(','));
  }

  /// « Réinitialiser la disposition » : tout revient comme à l'installation.
  Future<void> reinitialiser() async {
    state = const {};
    final id = ref.read(sessionProvider)?.id;
    if (id != null) {
      await ref.read(suiviRepoProvider).effacerPreferences(id, prefixe, appareilId: ref.read(configAppareilProvider).appareilId);
    }
  }
}

final dispositionProvider = NotifierProvider<DispositionNotifier, Map<String, String>>(DispositionNotifier.new);

/// Largeur réglable lue dans la disposition, bornée.
double largeurDisposition(WidgetRef ref, String cle, {required double defaut, required double min, required double max}) {
  ref.watch(dispositionProvider);
  return (ref.read(dispositionProvider.notifier).nombre(cle) ?? defaut).clamp(min, max);
}

/// Poignée verticale à glisser pour changer une largeur (double-clic : largeur d'origine).
class PoigneeLargeur extends ConsumerWidget {
  const PoigneeLargeur({
    super.key,
    required this.cle,
    required this.defaut,
    required this.min,
    required this.max,
    this.epaisseur = 12,
    this.visible = true,
  });
  final String cle;
  final double defaut, min, max, epaisseur;

  /// Trait visible au milieu (séparateur entre panneaux) ou seulement au survol (bord de colonne).
  final bool visible;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(dispositionProvider.notifier);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Tooltip(
      message: context.l10n.glisserPourRedimensionner,
      waitDuration: const Duration(milliseconds: 800),
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        child: GestureDetector(
          key: Key('poignee-$cle'),
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (d) {
            final actuel = (notifier.nombre(cle) ?? defaut).clamp(min, max);
            final dx = rtl ? -d.delta.dx : d.delta.dx;
            notifier.definir(cle, (actuel + dx).clamp(min, max).roundToDouble().toString(), enregistrer: false);
          },
          onHorizontalDragEnd: (_) => notifier.enregistrer(cle),
          onDoubleTap: () => notifier.definir(cle, defaut.toString()),
          child: SizedBox(
            width: epaisseur,
            child: Center(
              child: Container(
                width: visible ? 4 : 2,
                height: visible ? 48 : double.infinity,
                decoration: BoxDecoration(
                  color: visible ? AppColors.bordure : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Deux panneaux côte à côte séparés par une poignée : la largeur du premier se règle à la souris.
class PanneauxRedimensionnables extends ConsumerWidget {
  const PanneauxRedimensionnables({
    super.key,
    required this.cle,
    required this.premier,
    required this.second,
    this.defaut = 380,
    this.min = 240,
    this.max = 760,
  });
  final String cle;
  final Widget premier, second;
  final double defaut, min, max;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LayoutBuilder(
    builder: (context, c) {
      final maxReel = c.maxWidth.isFinite ? (c.maxWidth - 260).clamp(min, max) : max;
      final largeur = largeurDisposition(ref, cle, defaut: defaut, min: min, max: maxReel);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: largeur, child: premier),
          PoigneeLargeur(cle: cle, defaut: defaut, min: min, max: maxReel, epaisseur: 16),
          Expanded(child: second),
        ],
      );
    },
  );
}

/// Bouton « Colonnes » : cocher / décocher les colonnes affichées (mémorisé par utilisateur).
class MenuColonnes extends ConsumerWidget {
  const MenuColonnes({super.key, required this.cle, required this.colonnes});
  final String cle;

  /// code → libellé.
  final Map<String, String> colonnes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(dispositionProvider);
    final masquees = ref.read(dispositionProvider.notifier).ensemble(cle);
    final l = context.l10n;
    return MenuAnchor(
      menuChildren: [
        for (final e in colonnes.entries)
          CheckboxMenuButton(
            key: Key('colonne-$cle-${e.key}'),
            value: !masquees.contains(e.key),
            closeOnActivate: false,
            onChanged: (_) => ref.read(dispositionProvider.notifier).basculer(cle, e.key),
            child: Text(e.value),
          ),
      ],
      builder: (context, controleur, _) => OutlinedButton.icon(
        key: Key('menu-colonnes-$cle'),
        onPressed: () => controleur.isOpen ? controleur.close() : controleur.open(),
        icon: const Icon(Icons.view_column_outlined, size: 18),
        label: Text(masquees.isEmpty ? l.colonnes : l.colonnesMasquees(masquees.length)),
      ),
    );
  }
}

/// Raccourci partagé : est-ce que [code] est masqué dans [cle] ?
bool estMasquee(WidgetRef ref, String cle, String code) {
  ref.watch(dispositionProvider);
  return ref.read(dispositionProvider.notifier).ensemble(cle).contains(code);
}

