import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../features/commun/widgets.dart';

/// Fenêtre Windows sans barre de titre système : UsiFlow dessine la sienne,
/// aux couleurs de l'application, et démarre agrandi (plein écran de travail).
bool get fenetrePersonnalisee => !kIsWeb && Platform.isWindows;

Future<void> preparerFenetre() async {
  if (!fenetrePersonnalisee) return;
  await windowManager.ensureInitialized();
  const options = WindowOptions(
    title: AppConfig.nomProduit,
    minimumSize: Size(1100, 700),
    titleBarStyle: TitleBarStyle.hidden,
    backgroundColor: AppColors.bleuNuit,
  );
  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.maximize();
    await windowManager.show();
    await windowManager.focus();
  });
}

/// F11 : plein écran total (sans barre des tâches) / retour.
Future<void> basculerPleinEcran() async {
  if (!fenetrePersonnalisee) return;
  await windowManager.setFullScreen(!await windowManager.isFullScreen());
}

/// Barre de titre intégrée (bleu nuit) : logo, nom, déplacement, réduire / agrandir / fermer.
class BarreTitre extends StatefulWidget {
  const BarreTitre({super.key});

  static const hauteur = 34.0;

  @override
  State<BarreTitre> createState() => _BarreTitreState();
}

class _BarreTitreState extends State<BarreTitre> with WindowListener {
  bool _agrandie = true;
  bool _pleinEcran = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _lireEtat();
  }

  Future<void> _lireEtat() async {
    final a = await windowManager.isMaximized();
    final p = await windowManager.isFullScreen();
    if (mounted) {
      setState(() {
        _agrandie = a;
        _pleinEcran = p;
      });
    }
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowMaximize() => _lireEtat();
  @override
  void onWindowUnmaximize() => _lireEtat();
  @override
  void onWindowEnterFullScreen() => _lireEtat();
  @override
  void onWindowLeaveFullScreen() => _lireEtat();

  @override
  Widget build(BuildContext context) {
    if (_pleinEcran) return const SizedBox.shrink();
    return Material(
      color: AppColors.bleuNuit,
      child: SizedBox(
        height: BarreTitre.hauteur,
        child: Directionality(
          textDirection: TextDirection.ltr, // boutons de fenêtre toujours à droite, comme Windows
          child: Row(
            children: [
              Expanded(
                child: DragToMoveArea(
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      const LogoUsiFlow(taille: 16),
                      const SizedBox(width: 8),
                      const Text(
                        AppConfig.nomProduit,
                        style: TextStyle(color: AppColors.navTexte, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.3),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
              _BoutonFenetre(icone: Icons.remove, onTap: windowManager.minimize),
              _BoutonFenetre(
                icone: _agrandie ? Icons.filter_none : Icons.crop_square,
                taille: _agrandie ? 13 : 15,
                onTap: () async => await windowManager.isMaximized() ? windowManager.unmaximize() : windowManager.maximize(),
              ),
              _BoutonFenetre(icone: Icons.close, survol: const Color(0xFFC42B1C), onTap: windowManager.close),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoutonFenetre extends StatelessWidget {
  const _BoutonFenetre({required this.icone, required this.onTap, this.survol = const Color(0x22FFFFFF), this.taille = 16});
  final IconData icone;
  final Future<void> Function() onTap;
  final Color survol;
  final double taille;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    hoverColor: survol,
    child: SizedBox(
      width: 46,
      height: BarreTitre.hauteur,
      child: Icon(icone, size: taille, color: Colors.white),
    ),
  );
}
