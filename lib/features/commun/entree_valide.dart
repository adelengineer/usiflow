import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Touche Entrée dans une fenêtre : appuie sur son bouton principal (« Confirmer »,
/// « Enregistrer »…), au lieu de seulement quitter le champ. Posé une fois autour de
/// l'application, il vaut pour toutes les fenêtres. Ne fait rien :
/// - dans un texte sur plusieurs lignes, ou un champ qui traite déjà Entrée (recherche, PIN) ;
/// - si la fenêtre n'a pas UN bouton principal actif, ou s'il est rouge (suppression).
class EntreeValide extends StatelessWidget {
  const EntreeValide({super.key, required this.child});
  final Widget child;

  static VoidCallback? _action(BuildContext? champ) {
    final saisie =
        champ?.findAncestorWidgetOfExactType<EditableText>() ?? (champ?.widget is EditableText ? champ!.widget as EditableText : null);
    if (champ == null || saisie == null || saisie.maxLines != 1 || saisie.onSubmitted != null) return null;
    Element? fenetre;
    champ.visitAncestorElements((e) {
      if (e.widget is AlertDialog) fenetre = e;
      return fenetre == null;
    });
    final actions = (fenetre?.widget as AlertDialog?)?.actions;
    if (fenetre == null || actions == null) return null;
    final trouves = <FilledButton>[];
    var dansActions = false;
    void chercher(Element e) {
      final avant = dansActions;
      dansActions = dansActions || actions.contains(e.widget);
      if (dansActions && e.widget is FilledButton) trouves.add(e.widget as FilledButton);
      e.visitChildren(chercher);
      dansActions = avant;
    }

    fenetre!.visitChildren(chercher);
    if (trouves.length != 1) return null;
    final rouge = trouves.single.style?.backgroundColor?.resolve(const {}) == AppColors.rouge;
    return rouge ? null : trouves.single.onPressed;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, e) {
      if (e is! KeyDownEvent || (e.logicalKey != LogicalKeyboardKey.enter && e.logicalKey != LogicalKeyboardKey.numpadEnter)) {
        return KeyEventResult.ignored;
      }
      final action = _action(FocusManager.instance.primaryFocus?.context);
      if (action == null) return KeyEventResult.ignored;
      action();
      return KeyEventResult.handled;
    },
    child: child,
  );
}
