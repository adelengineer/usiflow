import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// Logo UsiFlow : engrenage ambre (repris de la maquette).
class LogoUsiFlow extends StatelessWidget {
  const LogoUsiFlow({super.key, this.taille = 30, this.couleur = AppColors.ambre});
  final double taille;
  final Color couleur;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: taille,
        child: CustomPaint(painter: _Engrenage(couleur)),
      );
}

class _Engrenage extends CustomPainter {
  _Engrenage(this.couleur);
  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final p = Paint()
      ..color = couleur
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round;
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(c, 3.2 * s, p);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final r1 = (i.isEven ? 7.0 : 7.0) * s;
      final r2 = (i.isEven ? 10.0 : 10.0) * s;
      canvas.drawLine(c + Offset(math.cos(a), math.sin(a)) * r1, c + Offset(math.cos(a), math.sin(a)) * r2, p);
    }
  }

  @override
  bool shouldRepaint(_Engrenage old) => old.couleur != couleur;
}

/// En-tête de marque (logo + nom du produit).
class EnteteMarque extends StatelessWidget {
  const EnteteMarque({super.key, this.sombre = false});
  final bool sombre;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const LogoUsiFlow(taille: 34),
          const SizedBox(width: 10),
          Text(
            AppConfig.nomProduit,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: sombre ? Colors.white : AppColors.bleuNuit),
          ),
        ],
      );
}

/// Pastille de compteur (barre latérale, onglets).
class Pastille extends StatelessWidget {
  const Pastille(this.valeur, {super.key, this.couleur = AppColors.badge});
  final int valeur;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(999)),
        child: Text('$valeur', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      );
}

/// Étiquette arrondie (états, rôles, étapes).
class Etiquette extends StatelessWidget {
  const Etiquette(this.texte, {super.key, this.fond = AppColors.infoFond, this.couleur = AppColors.bleuNuit});
  final String texte;
  final Color fond;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(999)),
        child: Text(texte, style: TextStyle(color: couleur, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

/// Bandeau d'information ou d'alerte.
class Bandeau extends StatelessWidget {
  const Bandeau(this.texte, {super.key, this.icone = Icons.info_outline, this.fond = AppColors.infoFond, this.couleur = AppColors.bleuNuit});
  const Bandeau.alerte(this.texte, {super.key})
      : icone = Icons.warning_amber_rounded,
        fond = AppColors.alerteFond,
        couleur = AppColors.alerteTexte;
  const Bandeau.erreur(this.texte, {super.key})
      : icone = Icons.error_outline,
        fond = AppColors.erreurFond,
        couleur = AppColors.rouge;
  const Bandeau.succes(this.texte, {super.key})
      : icone = Icons.check_circle_outline,
        fond = AppColors.succesFond,
        couleur = AppColors.vert;

  final String texte;
  final IconData icone;
  final Color fond;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(AppSizes.rayon)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, size: 20, color: couleur),
            const SizedBox(width: 10),
            Expanded(child: Text(texte, style: TextStyle(color: couleur, fontSize: 13, height: 1.35))),
          ],
        ),
      );
}

/// Sélecteur de langue FR / AR / EN.
class SelecteurLangue extends ConsumerWidget {
  const SelecteurLangue({super.key, required this.actuelle, required this.onChoisir, this.sombre = false});
  final String actuelle;
  final ValueChanged<String> onChoisir;
  final bool sombre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return PopupMenuButton<String>(
      tooltip: l.langue,
      initialValue: actuelle,
      onSelected: onChoisir,
      itemBuilder: (_) => [
        for (final c in const ['fr', 'ar', 'en'])
          PopupMenuItem(
            value: c,
            child: Row(children: [
              SizedBox(width: 24, child: c == actuelle ? const Icon(Icons.check, size: 18) : null),
              Text(l.nomLangue(c), style: const TextStyle(fontFamily: AppFonts.latin, fontFamilyFallback: [AppFonts.arabe])),
            ]),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.hauteurBouton),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: sombre ? Colors.transparent : Colors.white,
          border: Border.all(color: sombre ? AppColors.navTexte : AppColors.bleuAcier),
          borderRadius: BorderRadius.circular(AppSizes.rayon),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.translate, size: 18, color: sombre ? Colors.white : AppColors.bleuAcier),
          const SizedBox(width: 8),
          Text(l.nomLangue(actuelle),
              style: TextStyle(fontWeight: FontWeight.w700, color: sombre ? Colors.white : AppColors.bleuAcier, fontFamilyFallback: const [AppFonts.arabe, AppFonts.latin])),
        ]),
      ),
    );
  }
}

/// Message bref en bas d'écran, avec « Annuler » optionnel (au lieu de « Êtes-vous sûr ? », § 5).
void afficherMessage(BuildContext context, String texte, {VoidCallback? onAnnuler, bool erreur = false}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(texte),
    backgroundColor: erreur ? AppColors.rouge : null,
    duration: AppConfig.dureeAnnuler,
    action: onAnnuler == null ? null : SnackBarAction(label: context.l10n.actionAnnulerToast, onPressed: onAnnuler),
  ));
}

/// Page de configuration centrée (choix du mode, assistant, connexion).
class PageCentree extends StatelessWidget {
  const PageCentree({super.key, required this.child, this.largeurMax = 640, this.actions});
  final Widget child;
  final double largeurMax;
  final Widget? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(children: [const EnteteMarque(), const Spacer(), ?actions]),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(constraints: BoxConstraints(maxWidth: largeurMax), child: child),
                ),
              ),
            ),
          ]),
        ),
      );
}

/// Titre + sous-titre de page (comme la maquette).
class TitrePage extends StatelessWidget {
  const TitrePage(this.titre, {super.key, this.sousTitre});
  final String titre;
  final String? sousTitre;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.bleuNuit)),
          if (sousTitre != null) ...[
            const SizedBox(height: 2),
            Text(sousTitre!, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
          ],
        ],
      );
}

/// Initiales pour l'avatar d'un utilisateur sans photo.
String initiales(String nom) {
  final parts = nom.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
}

/// Petite fenêtre de saisie d'un texte (renommer une étape, un motif…).
/// Renvoie le texte saisi, ou null si annulé.
Future<String?> demanderTexte(BuildContext context, {required String titre, String? initial, String? aide, String? libelle}) {
  final c = TextEditingController(text: initial);
  final l = context.l10n;
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titre),
      content: SizedBox(
        width: 440,
        child: TextField(
          key: const Key('texte-saisie'),
          controller: c,
          autofocus: true,
          decoration: InputDecoration(labelText: libelle, helperText: aide, helperMaxLines: 3),
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l.actionAnnuler)),
        FilledButton(key: const Key('texte-valider'), onPressed: () => Navigator.of(ctx).pop(c.text), child: Text(l.actionEnregistrer)),
      ],
    ),
  ).whenComplete(c.dispose);
}

/// En-tête d'onglet Paramètres : bouton principal + filtres, puis texte d'aide.
class BarreOnglet extends StatelessWidget {
  const BarreOnglet({super.key, required this.actions, this.aide});
  final List<Widget> actions;
  final String? aide;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
        if (aide != null) ...[
          const SizedBox(height: 10),
          Text(aide!, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
        ],
        const SizedBox(height: 10),
      ]);
}
