import 'package:flutter/services.dart';

import '../../core/util/nombres.dart';

export '../../core/util/nombres.dart';

/// Clavier arabe : « ٣٥ » devient « 35 » pendant la saisie au lieu d'être effacé.
class ChiffresLatins extends TextInputFormatter {
  const ChiffresLatins();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final t = chiffresLatins(newValue.text);
    // Un caractère pour un autre : le curseur ne bouge pas.
    return t == newValue.text ? newValue : newValue.copyWith(text: t, composing: TextRange.empty);
  }
}

/// Quantité, nombre de jours… : chiffres seulement, 7 au plus.
final saisieEntier = <TextInputFormatter>[
  const ChiffresLatins(),
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(7),
];

/// Prix, mesure, temps : chiffres et virgule.
final saisieNombre = <TextInputFormatter>[
  const ChiffresLatins(),
  FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
  LengthLimitingTextInputFormatter(13),
];
