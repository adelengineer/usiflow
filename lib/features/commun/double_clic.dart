import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Deux clics rapides (ou Entrée gardée appuyée) = UNE action. Sans cela, un double clic sur
/// « Créer le BL » faisait deux BL, et sur « Étape suivante » pouvait faire avancer deux fois.
/// Posé une fois autour de l'application ; `executer` demande [refuse] avant chaque action.
class GardeDoubleClic extends StatefulWidget {
  const GardeDoubleClic({super.key, required this.child});
  final Widget child;

  static const _delai = Duration(milliseconds: 400);
  static const _distance = 20.0;

  static DateTime? _quand;
  static Offset? _ou;
  static bool _rebond = false, _lance = false, _lanceAvant = false, _enAppel = false;

  static void _geste(Offset? ou, {bool repete = false}) {
    final t = clock.now();
    final avant = _quand, lieu = _ou;
    final proche = ou == null || lieu == null ? ou == lieu : (ou - lieu).distance <= _distance;
    _rebond = repete || (avant != null && proche && t.difference(avant).abs() < _delai);
    _lanceAvant = _rebond && (_lance || _lanceAvant);
    _lance = false;
    _quand = t;
    _ou = ou;
  }

  static void _appel() {
    _enAppel = true;
    scheduleMicrotask(() => _enAppel = false);
  }

  /// Vrai si l'action vient du 2e clic d'un double clic dont le 1er a déjà lancé une action.
  /// Seulement pour une action lancée directement par le clic (pas après une question).
  static bool refuse() {
    if (!_enAppel) return false;
    if (_rebond && _lanceAvant) return true;
    _lance = true;
    return false;
  }

  @override
  State<GardeDoubleClic> createState() => _GardeDoubleClicState();
}

class _GardeDoubleClicState extends State<GardeDoubleClic> {
  static final _valider = {LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter, LogicalKeyboardKey.space};

  KeyEventResult _touche(KeyEvent e) {
    if (e is! KeyUpEvent && _valider.contains(e.logicalKey)) {
      GardeDoubleClic._geste(null, repete: e is KeyRepeatEvent);
      GardeDoubleClic._appel();
    }
    return KeyEventResult.ignored;
  }

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_touche);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_touche);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (e) => GardeDoubleClic._geste(e.position),
    onPointerUp: (_) => GardeDoubleClic._appel(),
    child: widget.child,
  );
}
