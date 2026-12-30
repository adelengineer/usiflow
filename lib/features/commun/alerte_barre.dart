import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// Une alerte de l'appareil dans la barre du haut du PC (licence, copie USB, disque, sauvegarde).
class AlerteBarre {
  const AlerteBarre({
    required this.cle,
    required this.icone,
    required this.texte,
    required this.aide,
    required this.couleur,
    required this.fond,
    Color? couleurTexte,
    this.action,
  }) : couleurTexte = couleurTexte ?? couleur;

  final String cle;
  final IconData icone;
  final String texte;

  /// Explication complète, dans l'info-bulle.
  final String aide;
  final Color couleur;
  final Color fond;
  final Color couleurTexte;
  final VoidCallback? action;
}

/// La recherche et, sur la même ligne, les alertes. Les alertes sont écrites en entier s'il
/// y a la place ; sinon un seul bouton « ⚠ n » ouvre leur liste. La recherche garde toujours
/// au moins [largeurRecherche], et rien ne passe sous elle.
class RechercheEtAlertes extends StatelessWidget {
  const RechercheEtAlertes({super.key, required this.recherche, required this.alertes});
  final Widget recherche;
  final List<AlerteBarre> alertes;

  static const largeurRecherche = 340.0;
  static const _style = TextStyle(fontWeight: FontWeight.w600, fontSize: 14);

  double _largeur(BuildContext context, AlerteBarre a) {
    final p = TextPainter(
      text: TextSpan(text: a.texte, style: DefaultTextStyle.of(context).style.merge(_style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final l = p.width;
    p.dispose();
    // Icône, marges de la pastille et espace avant la suivante.
    return l + 66;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final besoin = alertes.fold(0.0, (s, a) => s + _largeur(context, a));
        final entier = c.maxWidth - besoin >= largeurRecherche;
        return Row(
          children: [
            Expanded(child: recherche),
            const SizedBox(width: 10),
            if (alertes.isNotEmpty)
              if (entier)
                for (final a in alertes)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: Tooltip(
                      message: a.aide,
                      child: ActionChip(
                        key: Key(a.cle),
                        backgroundColor: a.fond,
                        side: BorderSide(color: a.couleur.withValues(alpha: 0.5)),
                        avatar: Icon(a.icone, color: a.couleur, size: 18),
                        label: Text(a.texte, style: _style.copyWith(color: a.couleurTexte)),
                        onPressed: a.action,
                      ),
                    ),
                  )
              else
                Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: _BoutonAlertes(alertes)),
          ],
        );
      },
    );
  }
}

class _BoutonAlertes extends StatelessWidget {
  const _BoutonAlertes(this.alertes);
  final List<AlerteBarre> alertes;

  @override
  Widget build(BuildContext context) {
    // La couleur de la plus grave.
    final a = alertes.firstWhere((x) => x.couleur == AppColors.rouge, orElse: () => alertes.first);
    // Une seule alerte : son bouton agit tout de suite, sans menu.
    if (alertes.length == 1) {
      return Tooltip(
        message: '${a.texte}\n${a.aide}',
        child: IconButton(
          key: Key(a.cle),
          onPressed: a.action,
          style: IconButton.styleFrom(
            backgroundColor: a.fond,
            disabledBackgroundColor: a.fond,
            side: BorderSide(color: a.couleur.withValues(alpha: 0.5)),
          ),
          icon: Icon(a.icone, color: a.couleur, size: 20),
        ),
      );
    }
    return PopupMenuButton<AlerteBarre>(
      key: const Key('alertes-appareil'),
      tooltip: context.l10n.alertesAppareil,
      position: PopupMenuPosition.under,
      onSelected: (x) => x.action?.call(),
      itemBuilder: (context) => [
        for (final x in alertes)
          PopupMenuItem(
            key: Key(x.cle),
            value: x,
            enabled: x.action != null,
            child: Row(
              children: [
                Icon(x.icone, color: x.couleur, size: 20),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(x.texte, style: _BoutonAlertes._style.copyWith(color: x.couleurTexte)),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: a.fond,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: a.couleur.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notification_important_outlined, color: a.couleur, size: 20),
            const SizedBox(width: 6),
            Text('${alertes.length}', style: _style.copyWith(color: a.couleurTexte)),
            Icon(Icons.arrow_drop_down, color: a.couleur, size: 20),
          ],
        ),
      ),
    );
  }

  static const _style = RechercheEtAlertes._style;
}
