import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../shell/sections.dart';

/// Élément à montrer sur un écran (« Aller à la pièce ») : l'écran le fait défiler
/// jusqu'à être visible et le met en surbrillance quelques secondes.
class Cible {
  Cible({required this.id, required this.section, required this.jeton, this.numero = '', this.onglet, this.machineId});

  /// Pièce, commande, BL ou machine.
  final String id;
  final Section section;
  final int jeton;

  /// Numéro affiché, mis dans la recherche quand la liste est trop longue pour être chargée.
  final String numero;

  /// Onglet de l'écran (Livraison & paiement).
  final int? onglet;

  /// File de la machine où se trouve la pièce (Affectation).
  final String? machineId;
  final DateTime _cree = DateTime.now();

  /// Une demande ne vaut que sur le moment : revenir sur l'écran plus tard ne fait rien.
  bool get valable => DateTime.now().difference(_cree) < const Duration(seconds: 20);
}

class CibleNotifier extends Notifier<Cible?> {
  int _jeton = 0;

  @override
  Cible? build() => null;

  void viser(String id, Section section, {String numero = '', int? onglet, String? machineId}) =>
      state = Cible(id: id, section: section, jeton: ++_jeton, numero: numero, onglet: onglet, machineId: machineId);
}

final cibleProvider = NotifierProvider<CibleNotifier, Cible?>(CibleNotifier.new);

/// La cible en cours si elle concerne [section].
Cible? ciblePour(Cible? c, Section section) => c != null && c.section == section && c.valable ? c : null;

/// Ligne d'une liste qui peut être visée : quand la cible est l'un de ses [ids], elle se
/// place à l'écran et reste entourée quelques secondes.
class LigneCiblable extends ConsumerStatefulWidget {
  const LigneCiblable({super.key, required this.section, required this.ids, required this.child});
  final Section section;
  final List<String> ids;
  final Widget child;

  @override
  ConsumerState<LigneCiblable> createState() => _LigneCiblableState();
}

class _LigneCiblableState extends ConsumerState<LigneCiblable> {
  static const duree = Duration(seconds: 5);
  int? _traite;
  bool _allumee = false;
  Timer? _minuterie;

  @override
  void dispose() {
    _minuterie?.cancel();
    super.dispose();
  }

  void _montrer(Cible c) {
    _traite = c.jeton;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _allumee = true);
      _minuterie?.cancel();
      _minuterie = Timer(duree, () {
        if (mounted) setState(() => _allumee = false);
      });
      unawaited(Scrollable.ensureVisible(context, alignment: 0.3, duration: const Duration(milliseconds: 300), curve: Curves.easeOut));
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = ciblePour(ref.watch(cibleProvider), widget.section);
    if (c != null && c.jeton != _traite && widget.ids.contains(c.id)) _montrer(c);
    // Par-dessus la ligne (et non autour) : les effets de clic des lignes restent visibles.
    return Stack(
      key: _allumee ? Key('cible-${c?.id}') : null,
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: AppColors.ambre.withValues(alpha: _allumee ? 0.22 : 0),
                border: Border.all(color: AppColors.orange.withValues(alpha: _allumee ? 1 : 0), width: 2),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Amène la ligne n° `index` d'une liste paresseuse (hauteurs variables) dans la zone
/// construite ; [LigneCiblable] finit le travail (position exacte, surbrillance).
class GuideListe {
  final controleur = ScrollController();

  /// Clé de la ligne visée : elle existe dès que la ligne est construite.
  final cle = GlobalKey();
  int? _min, _max;
  int? _jetonTraite;

  /// À appeler dans `itemBuilder` : note les lignes construites.
  void note(int i) {
    if (_min == null || i < _min!) _min = i;
    if (_max == null || i > _max!) _max = i;
  }

  /// Lance le défilement vers la cible une seule fois par demande.
  void guider(Cible? c, int index, int total) {
    if (c == null || index < 0 || c.jeton == _jetonTraite) return;
    _jetonTraite = c.jeton;
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_aller(index, total)));
  }

  Future<void> _aller(int index, int total) async {
    for (var essai = 0; essai < 25; essai++) {
      if (!controleur.hasClients || !controleur.position.hasContentDimensions) return;
      if (cle.currentContext != null) return;
      final p = controleur.position;
      final vue = p.viewportDimension;
      final double but;
      if (essai < 4) {
        but = (p.maxScrollExtent + vue) * index / total - vue / 3;
      } else {
        // L'estimation oscille : avancer d'un écran dans la bonne direction.
        but = p.pixels + (_max != null && index > _max! ? vue * 0.8 : -vue * 0.8);
      }
      _min = _max = null;
      controleur.jumpTo(but.clamp(p.minScrollExtent, p.maxScrollExtent));
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  void dispose() => controleur.dispose();
}

/// Liste défilante d'un écran dont les lignes peuvent être visées par « Aller à la pièce ».
class ListeCiblable extends ConsumerStatefulWidget {
  const ListeCiblable({
    super.key,
    required this.section,
    required this.ids,
    required this.itemBuilder,
    this.pied,
    this.separateur,
    this.tete,
    this.groupes,
  });
  final Section section;

  /// Identifiant de chaque ligne (pièce, commande, BL).
  final List<String> ids;
  final IndexedWidgetBuilder itemBuilder;

  /// Dernière ligne (« Afficher plus »).
  final Widget? pied;
  final Widget? separateur;

  /// Affiché au-dessus de la première ligne (boutons, totaux) et défile avec la liste.
  final Widget? tete;

  /// Une carte par ligne contenant plusieurs éléments visables (pièces d'un client) : la
  /// liste amène la carte à l'écran, les [LigneCiblable] de la carte entourent l'élément.
  final List<List<String>>? groupes;

  @override
  ConsumerState<ListeCiblable> createState() => _ListeCiblableState();
}

class _ListeCiblableState extends ConsumerState<ListeCiblable> {
  final _guide = GuideListe();

  @override
  void dispose() {
    _guide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = ciblePour(ref.watch(cibleProvider), widget.section);
    final n = widget.ids.length;
    // Une pièce peut avoir deux lignes (deux opérations) : la première sert de repère.
    final groupes = widget.groupes;
    final vise = c == null ? -1 : (groupes == null ? widget.ids.indexOf(c.id) : groupes.indexWhere((g) => g.contains(c.id)));
    final tete = widget.tete;
    _guide.guider(c, vise, n);
    return ListView.separated(
      controller: _guide.controleur,
      padding: AppSizes.basDeListe,
      itemCount: n + (widget.pied == null ? 0 : 1),
      separatorBuilder: (_, _) => widget.separateur ?? const Divider(),
      itemBuilder: (context, i) {
        if (i == n) return widget.pied!;
        _guide.note(i);
        final contenu = widget.itemBuilder(context, i);
        final cle = i == vise ? _guide.cle : null;
        final ligne = groupes != null
            ? KeyedSubtree(key: cle, child: contenu)
            : LigneCiblable(key: cle, section: widget.section, ids: [widget.ids[i]], child: contenu);
        return i > 0 || tete == null ? ligne : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [tete, ligne]);
      },
    );
  }
}
