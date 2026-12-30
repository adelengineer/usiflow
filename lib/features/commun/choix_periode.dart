import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/util/periode.dart';
import '../../l10n/l10n.dart';

/// Noms des mois comme on les dit en Algérie (جانفي, et non يناير).
const moisAlgeriens = ['جانفي', 'فيفري', 'مارس', 'أفريل', 'ماي', 'جوان', 'جويلية', 'أوت', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];

/// Les mêmes noms dans TOUTES les dates en arabe (listes, documents imprimés). À appeler une
/// fois les données de langue chargées.
void appliquerMoisAlgeriens() {
  // Chiffres 0-9 comme partout ailleurs dans l'application (et en Algérie), pas ٠-٩.
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
  final s = DateFormat.yMMMd('ar').dateSymbols;
  if (identical(s.MONTHS, moisAlgeriens)) return;
  s
    ..MONTHS = moisAlgeriens
    ..STANDALONEMONTHS = moisAlgeriens
    ..SHORTMONTHS = moisAlgeriens
    ..STANDALONESHORTMONTHS = moisAlgeriens;
}

String nomMois(String langue, int mois) {
  if (langue == 'ar') return moisAlgeriens[mois - 1];
  final n = DateFormat.MMMM(langue).format(DateTime(2024, mois));
  return n[0].toUpperCase() + n.substring(1);
}

/// « Janvier 2026 », « 2026 », « 3 janv. 2026 → 10 févr. 2026 ».
String libellePeriode(BuildContext context, Periode p) {
  final langue = Localizations.localeOf(context).languageCode;
  String jour(DateTime d) => DateFormat.yMMMd(langue).format(d);
  return switch (p.genre) {
    GenrePeriode.mois => '${nomMois(langue, p.debut.month)} ${p.debut.year}',
    GenrePeriode.annee => '${p.debut.year}',
    GenrePeriode.jours => p.debut == p.dernierJour ? jour(p.debut) : '${jour(p.debut)} – ${jour(p.dernierJour)}',
  };
}

/// Bouton « Date : toutes » : ouvre le choix d'un mois, d'une année ou de deux dates.
class FiltrePeriode extends StatelessWidget {
  const FiltrePeriode({super.key, required this.libelle, required this.valeur, required this.onChange, required this.maintenant});

  /// Ce que la date désigne dans cette liste (« Date de livraison », « Date de commande »…).
  final String libelle;
  final Periode? valeur;
  final ValueChanged<Periode?> onChange;
  final DateTime maintenant;

  @override
  Widget build(BuildContext context) {
    final v = valeur;
    return InputChip(
      avatar: Icon(Icons.calendar_month_outlined, size: 18, color: v == null ? AppColors.texteSecondaire : AppColors.bleuNuit),
      label: Text(v == null ? libelle : libellePeriode(context, v), overflow: TextOverflow.ellipsis),
      selected: v != null,
      showCheckmark: false,
      deleteIconBoxConstraints: const BoxConstraints(minWidth: 36),
      deleteButtonTooltipMessage: context.l10n.effacerFiltre,
      onDeleted: v == null ? null : () => onChange(null),
      onPressed: () async {
        final r = await showDialog<Periode>(
          context: context,
          builder: (_) => _DialogPeriode(titre: libelle, valeur: v, maintenant: maintenant.toLocal()),
        );
        if (r != null) onChange(r);
      },
    );
  }
}

class _DialogPeriode extends StatefulWidget {
  const _DialogPeriode({required this.titre, required this.valeur, required this.maintenant});
  final String titre;
  final Periode? valeur;
  final DateTime maintenant;

  @override
  State<_DialogPeriode> createState() => _DialogPeriodeState();
}

class _DialogPeriodeState extends State<_DialogPeriode> {
  late int _annee = widget.valeur?.debut.year ?? widget.maintenant.year;

  Future<void> _dates() async {
    final v = widget.valeur;
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(widget.maintenant.year + 2, 12, 31),
      initialDateRange: v == null || v.genre != GenrePeriode.jours ? null : DateTimeRange(start: v.debut, end: v.dernierJour),
      builder: (context, child) => Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480, maxHeight: 640), child: child),
      ),
    );
    if (r != null && mounted) Navigator.of(context).pop(Periode.jours(r.start, r.end));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final langue = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: Text(widget.titre),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  key: const Key('periode-annee-moins'),
                  tooltip: l.anneePrecedente,
                  onPressed: () => setState(() => _annee--),
                  icon: const Icon(Icons.chevron_left),
                ),
                SizedBox(
                  width: 90,
                  child: Text(
                    '$_annee',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.bleuNuit),
                  ),
                ),
                IconButton(
                  key: const Key('periode-annee-plus'),
                  tooltip: l.anneeSuivante,
                  onPressed: () => setState(() => _annee++),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (var r = 0; r < 4; r++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    for (var m = r * 3 + 1; m <= r * 3 + 3; m++) ...[
                      if (m > r * 3 + 1) const SizedBox(width: 8),
                      Expanded(child: _mois(langue, m)),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              key: const Key('periode-annee'),
              onPressed: () => Navigator.of(context).pop(Periode.annee(_annee)),
              icon: const Icon(Icons.event_repeat_outlined, size: 18),
              label: Text(l.touteLAnnee('$_annee')),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('periode-dates'),
              onPressed: _dates,
              icon: const Icon(Icons.date_range_outlined, size: 18),
              label: Text(l.entreDeuxDates),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler))],
    );
  }

  Widget _mois(String langue, int m) {
    final p = Periode.mois(_annee, m);
    final choisi = p == widget.valeur;
    final style = ButtonStyle(
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
      minimumSize: const WidgetStatePropertyAll(Size(0, 42)),
      backgroundColor: choisi ? const WidgetStatePropertyAll(AppColors.bleuNuit) : null,
      foregroundColor: choisi ? const WidgetStatePropertyAll(Colors.white) : null,
    );
    return FilledButton.tonal(
      key: Key('periode-mois-$m'),
      style: style,
      onPressed: () => Navigator.of(context).pop(p),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(nomMois(langue, m))),
    );
  }
}
