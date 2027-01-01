import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'device/fenetre.dart';
import 'features/assistance/assistance_providers.dart';
import 'features/commun/choix_periode.dart' show appliquerMoisAlgeriens;
import 'features/commun/double_clic.dart';
import 'features/commun/entree_valide.dart';
import 'l10n/l10n.dart';
import 'providers.dart';
import 'router.dart';

/// Racine de l'application : thème, langue (RTL automatique en arabe), navigation.
class UsiFlowApp extends ConsumerWidget {
  const UsiFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    // Démarre le serveur local si cet appareil est le Serveur.
    ref.watch(serveurLocalProvider);
    ref.watch(planificateurSauvegardeProvider);
    // Contrôle de santé au démarrage (sans redessiner l'application à chaque résultat).
    ref.listen(santeProvider, (_, _) {});
    // Démarre la synchronisation si cet appareil est un client appairé.
    ref.watch(syncServiceProvider);
    return MaterialApp.router(
      title: AppConfig.nomProduit,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: languesSupportees,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildAppTheme(locale),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        appliquerMoisAlgeriens();
        final contenu = CallbackShortcuts(
          bindings: {const SingleActivator(LogicalKeyboardKey.f11): basculerPleinEcran},
          child: GardeDoubleClic(child: EntreeValide(child: child ?? const SizedBox.shrink())),
        );
        if (!fenetrePersonnalisee) return contenu;
        return Column(
          children: [
            const BarreTitre(),
            Expanded(child: contenu),
          ],
        );
      },
    );
  }
}
