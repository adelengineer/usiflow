import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/util/disque_plein.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// Logo UsiFlow : engrenage à 12 dents avec moyeu et rainure de clavette.
/// Même géométrie que les icônes Windows/Android (`tool/generer_icones.py`).
class LogoUsiFlow extends StatelessWidget {
  const LogoUsiFlow({super.key, this.taille = 30, this.couleur = AppColors.ambre, this.fond = AppColors.bleuNuit, this.badge});
  final double taille;
  final Color couleur;

  /// Couleur vue à travers l'alésage (celle du fond sur lequel le logo est posé).
  final Color fond;

  /// Petite icône en bas à droite (ex. le métier de l'utilisateur connecté).
  final IconData? badge;

  @override
  Widget build(BuildContext context) {
    final logo = SizedBox.square(
      dimension: taille,
      child: CustomPaint(painter: _Engrenage(couleur, fond)),
    );
    if (badge == null) return logo;
    final b = taille * 0.5;
    return SizedBox.square(
      dimension: taille + b * 0.25,
      child: Stack(
        children: [
          logo,
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              width: b,
              height: b,
              decoration: BoxDecoration(
                color: AppColors.bleuAcier,
                shape: BoxShape.circle,
                border: Border.all(color: fond, width: 1.5),
              ),
              child: Icon(badge, size: b * 0.62, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _Engrenage extends CustomPainter {
  _Engrenage(this.couleur, this.fond);
  final Color couleur;
  final Color fond;

  static const dents = 12;
  static const rTete = 0.36, rPied = 0.285, rAlesage = 0.12, largTete = 0.42, largPied = 0.62;

  @override
  void paint(Canvas canvas, Size size) {
    // Proportions exprimées pour une icône de côté 1 : l'engrenage remplit 72 % du carré ;
    // on l'agrandit pour qu'il occupe tout le widget.
    final e = size.width / (2 * rTete);
    final c = Offset(size.width / 2, size.height / 2);
    Offset pt(double a, double r) => c + Offset(math.cos(a), math.sin(a)) * r * e;
    const pas = 2 * math.pi / dents;
    final p = Path();
    for (var i = 0; i < dents; i++) {
      final a = i * pas - math.pi / 2;
      final pts = [
        pt(a - largPied * pas / 2, rPied),
        pt(a - largTete * pas / 2, rTete),
        pt(a + largTete * pas / 2, rTete),
        pt(a + largPied * pas / 2, rPied),
      ];
      if (i == 0) {
        p.moveTo(pts[0].dx, pts[0].dy);
      } else {
        p.lineTo(pts[0].dx, pts[0].dy);
      }
      for (final q in pts.skip(1)) {
        p.lineTo(q.dx, q.dy);
      }
      p.arcTo(Rect.fromCircle(center: c, radius: rPied * e), a + largPied * pas / 2, pas * (1 - largPied), false);
    }
    p.close();
    canvas.drawPath(
      p,
      Paint()
        ..color = couleur
        ..isAntiAlias = true,
    );
    // Moyeu en relief.
    canvas.drawCircle(c, 0.215 * e, Paint()..color = Color.lerp(couleur, Colors.black, 0.12)!);
    canvas.drawCircle(c, 0.19 * e, Paint()..color = couleur);
    // Alésage + rainure de clavette.
    final trou = Paint()..color = fond;
    canvas.drawCircle(c, rAlesage * e, trou);
    final k = 0.035 * e;
    canvas.drawRect(Rect.fromLTRB(c.dx - k, c.dy - rAlesage * e - 0.045 * e, c.dx + k, c.dy - rAlesage * e + k), trou);
  }

  @override
  bool shouldRepaint(_Engrenage old) => old.couleur != couleur || old.fond != fond;
}

/// Logo dans sa tuile bleu nuit arrondie : identique à l'icône de l'application.
class TuileLogo extends StatelessWidget {
  const TuileLogo({super.key, this.taille = 38});
  final double taille;

  @override
  Widget build(BuildContext context) => Container(
    width: taille,
    height: taille,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(taille * 0.22),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.bleuNuit, Color(0xFF163A5C)],
      ),
    ),
    child: LogoUsiFlow(taille: taille * 0.72),
  );
}

/// En-tête de marque (logo + nom du produit).
class EnteteMarque extends StatelessWidget {
  const EnteteMarque({super.key, this.sombre = false});
  final bool sombre;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const TuileLogo(),
      const SizedBox(width: 10),
      Text(
        AppConfig.nomProduit,
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: sombre ? Colors.white : AppColors.bleuNuit),
      ),
    ],
  );
}

/// Texte sur une ligne, un peu réduit s'il manque de place : jamais coupé par « … ».
class TexteAjuste extends StatelessWidget {
  const TexteAjuste(this.texte, {super.key, this.style});
  final String texte;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(texte, maxLines: 1, style: style),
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
    child: Text(
      '$valeur',
      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}

/// Étiquette arrondie (états, rôles, étapes).
class Etiquette extends StatelessWidget {
  const Etiquette(this.texte, {super.key, this.fond = AppColors.infoFond, this.couleur = AppColors.bleuNuit, this.icone});
  final String texte;
  final Color fond;
  final Color couleur;

  /// Petite icône avant le texte (au lieu d'un symbole Unicode absent des polices).
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final t = Text(
      texte,
      style: TextStyle(color: couleur, fontSize: 12, fontWeight: FontWeight.w600),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(999)),
      child: icone == null
          ? t
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icone, size: 14, color: couleur),
                const SizedBox(width: 4),
                Flexible(child: t),
              ],
            ),
    );
  }
}

/// Bandeau d'information ou d'alerte.
class Bandeau extends StatelessWidget {
  const Bandeau(
    this.texte, {
    super.key,
    this.icone = Icons.info_outline,
    this.fond = AppColors.infoFond,
    this.couleur = AppColors.bleuNuit,
  });
  const Bandeau.alerte(this.texte, {super.key})
    : icone = Icons.warning_amber_rounded,
      fond = AppColors.alerteFond,
      couleur = AppColors.alerteTexte;
  const Bandeau.erreur(this.texte, {super.key}) : icone = Icons.error_outline, fond = AppColors.erreurFond, couleur = AppColors.rouge;
  const Bandeau.succes(this.texte, {super.key}) : icone = Icons.check_circle_outline, fond = AppColors.succesFond, couleur = AppColors.vert;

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
        Expanded(
          child: Text(texte, style: TextStyle(color: couleur, fontSize: 13, height: 1.35)),
        ),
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
            child: Row(
              children: [
                SizedBox(width: 24, child: c == actuelle ? const Icon(Icons.check, size: 18) : null),
                Text(
                  l.nomLangue(c),
                  style: const TextStyle(fontFamily: AppFonts.latin, fontFamilyFallback: [AppFonts.arabe]),
                ),
              ],
            ),
          ),
      ],
      // Zone de clic plus haute que le dessin.
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Container(
          key: const Key('selecteur-langue'),
          height: 30,
          padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 4, 0),
          decoration: BoxDecoration(
            color: sombre ? Colors.white.withValues(alpha: 0.08) : Colors.white,
            border: Border.all(color: sombre ? Colors.white24 : AppColors.bordure),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.language, size: 15, color: sombre ? AppColors.navTexte : AppColors.texteSecondaire),
              const SizedBox(width: 5),
              Text(
                codeLangue(actuelle),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: sombre ? Colors.white : AppColors.bleuNuit,
                  fontFamilyFallback: const [AppFonts.arabe, AppFonts.latin],
                ),
              ),
              Icon(Icons.arrow_drop_down, size: 18, color: sombre ? AppColors.navTexte : AppColors.texteSecondaire),
            ],
          ),
        ),
      ),
    );
  }
}

/// Code court affiché dans le sélecteur : FR, ع, EN.
String codeLangue(String code) => switch (code) {
  'ar' => 'ع',
  'en' => 'EN',
  _ => 'FR',
};

/// Message bref en bas d'écran, avec « Annuler » optionnel (au lieu de « Êtes-vous sûr ? », § 5).
void afficherMessage(BuildContext context, String texte, {VoidCallback? onAnnuler, bool erreur = false}) {
  // J3 — erreur technique « database or disk is full » : message clair à la place.
  if (erreur && signalerSiDisquePlein(texte)) texte = context.l10n.disquePlein;
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Text(texte),
      backgroundColor: erreur ? AppColors.rouge : null,
      duration: onAnnuler == null ? AppConfig.dureeMessage : AppConfig.dureeAnnuler,
      // Sans cela, un message avec bouton reste à l'écran et cache ce qu'il y a dessous.
      persist: false,
      showCloseIcon: true,
      action: onAnnuler == null ? null : SnackBarAction(label: context.l10n.actionAnnulerToast, onPressed: onAnnuler),
    ),
  );
}

/// Demande avant de retirer un élément d'une liste. [archive] : il a déjà servi et sera
/// archivé, sinon il est supprimé.
Future<bool> confirmerRetrait(BuildContext context, String nom, {required bool archive}) {
  final l = context.l10n;
  return confirmerDanger(
    context,
    titre: l.retirerTitre(nom),
    texte: archive ? l.retirerArchive : l.retirerSupprime,
    bouton: archive ? l.actionArchiver : l.actionSupprimer,
  );
}

/// Question avant une action qui retire quelque chose.
Future<bool> confirmerDanger(BuildContext context, {required String titre, required String texte, required String bouton}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(titre),
        content: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Text(texte)),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(c.l10n.actionAnnuler)),
          FilledButton(
            key: const Key('confirmer-retrait'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.rouge),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(bouton),
          ),
        ],
      ),
    ) ??
    false;

/// Page de configuration centrée (choix du mode, assistant, connexion).
class PageCentree extends StatelessWidget {
  const PageCentree({super.key, required this.child, this.largeurMax = 640, this.actions});
  final Widget child;
  final double largeurMax;
  final Widget? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [const EnteteMarque(), const Spacer(), ?actions]),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: largeurMax),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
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
      Text(
        titre,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
      ),
      if (sousTitre != null) ...[
        const SizedBox(height: 2),
        Text(sousTitre!, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
      ],
    ],
  );
}

/// Initiales pour l'avatar d'un utilisateur sans photo.
String initiales(String nom) {
  final parts = nom.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty && !p.startsWith('(')).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
}

/// Petite fenêtre de saisie d'un texte (renommer une étape, un motif…).
/// Renvoie le texte saisi, ou null si annulé.
Future<String?> demanderTexte(BuildContext context, {required String titre, String? initial, String? aide, String? libelle}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _DialogTexte(titre: titre, initial: initial, aide: aide, libelle: libelle),
    );

/// Le contrôleur vit avec la fenêtre (pas de « disposed » pendant l'animation de fermeture).
class _DialogTexte extends StatefulWidget {
  const _DialogTexte({required this.titre, this.initial, this.aide, this.libelle});
  final String titre;
  final String? initial;
  final String? aide;
  final String? libelle;

  @override
  State<_DialogTexte> createState() => _DialogTexteState();
}

class _DialogTexteState extends State<_DialogTexte> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.titre),
      content: SizedBox(
        width: 440,
        child: TextField(
          key: const Key('texte-saisie'),
          controller: _c,
          autofocus: true,
          decoration: InputDecoration(labelText: widget.libelle, helperText: widget.aide, helperMaxLines: 3),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('texte-valider'),
          onPressed: () => Navigator.of(context).pop(_c.text),
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}

/// En-tête d'onglet Paramètres : bouton principal + filtres, puis texte d'aide.
class BarreOnglet extends StatelessWidget {
  const BarreOnglet({super.key, required this.actions, this.aide});
  final List<Widget> actions;
  final String? aide;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
      if (aide != null) ...[
        const SizedBox(height: 10),
        Text(aide!, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
      ],
      const SizedBox(height: 10),
    ],
  );
}

/// Colonnes côte à côte (Kanban, files des machines…) atteignables à la souris :
/// barre de défilement visible et déplaçable, molette (sur une zone qui ne défile pas
/// verticalement, ou Maj + molette partout) et boutons ◀ ▶.
class DefilementHorizontal extends StatefulWidget {
  const DefilementHorizontal({super.key, required this.children, this.montrer, this.jeton});
  final List<Widget> children;

  /// Colonne à amener à l'écran, une fois par [jeton] (« Aller à la pièce »).
  final int? montrer;
  final int? jeton;

  @override
  State<DefilementHorizontal> createState() => _DefilementHorizontalState();
}

class _DefilementHorizontalState extends State<DefilementHorizontal> {
  final _c = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  int? _jetonTraite;

  /// Colonnes de même largeur : la position se calcule sans les construire toutes.
  void _montrerColonne() {
    final i = widget.montrer;
    if (i == null || i < 0 || widget.jeton == null || widget.jeton == _jetonTraite) return;
    _jetonTraite = widget.jeton;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_c.hasClients || !_c.position.hasContentDimensions) return;
      final p = _c.position;
      final colonne = (p.maxScrollExtent + p.viewportDimension) / widget.children.length;
      _c.jumpTo((colonne * (i + 0.5) - p.viewportDimension / 2).clamp(p.minScrollExtent, p.maxScrollExtent));
    });
  }

  void _aller(double delta) {
    if (!_c.hasClients) return;
    final p = _c.position;
    _c.animateTo(
      (p.pixels + delta).clamp(p.minScrollExtent, p.maxScrollExtent),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    _montrerColonne();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Commandes en HAUT : boutons ◀ ▶ puis barre de défilement, pour ne jamais
    // recouvrir les cartes du bas des colonnes.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _commandes(rtl),
        Expanded(
          child: Listener(
            // Molette verticale → défilement horizontal, sauf si une colonne défile déjà (elle passe avant).
            onPointerSignal: (e) {
              if (e is! PointerScrollEvent || e.scrollDelta.dy == 0 || e.scrollDelta.dx != 0 || !_c.hasClients) return;
              final p = _c.position;
              if (p.maxScrollExtent <= 0) return;
              GestureBinding.instance.pointerSignalResolver.register(e, (ev) {
                final d = (ev as PointerScrollEvent).scrollDelta.dy;
                _c.jumpTo((p.pixels + d).clamp(p.minScrollExtent, p.maxScrollExtent));
              });
            },
            child: Scrollbar(
              controller: _c,
              thumbVisibility: true,
              trackVisibility: true,
              interactive: true,
              thickness: 12,
              radius: const Radius.circular(6),
              scrollbarOrientation: ScrollbarOrientation.top,
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: (_) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() {});
                  });
                  return false;
                },
                child: ListView(
                  key: const Key('defilement-horizontal'),
                  controller: _c,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(top: 18),
                  children: widget.children,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _commandes(bool rtl) => ListenableBuilder(
    listenable: _c,
    builder: (context, _) {
      if (!_c.hasClients || !_c.position.hasContentDimensions || _c.position.maxScrollExtent <= 0) return const SizedBox.shrink();
      final largeur = _c.position.viewportDimension * 0.8;
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          key: const Key('defilement-commandes'),
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton.filledTonal(
              key: const Key('defiler-precedent'),
              tooltip: Localizations.of<AppLocalizations>(context, AppLocalizations)?.precedent,
              visualDensity: VisualDensity.compact,
              onPressed: _c.position.pixels <= 0 ? null : () => _aller(-largeur),
              icon: Icon(rtl ? Icons.chevron_right : Icons.chevron_left),
            ),
            const SizedBox(width: 6),
            IconButton.filledTonal(
              key: const Key('defiler-suivant'),
              tooltip: Localizations.of<AppLocalizations>(context, AppLocalizations)?.suivant,
              visualDensity: VisualDensity.compact,
              onPressed: _c.position.pixels >= _c.position.maxScrollExtent ? null : () => _aller(largeur),
              icon: Icon(rtl ? Icons.chevron_left : Icons.chevron_right),
            ),
          ],
        ),
      );
    },
  );
}
