import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'device/config_appareil.dart';
import 'features/auth/login_pc_page.dart';
import 'features/auth/login_telephone_page.dart';
import 'features/phone/accueil_telephone_page.dart';
import 'features/production/ecran_atelier_page.dart';
import 'features/setup/assistant_serveur_page.dart';
import 'features/setup/connexion_serveur_page.dart';
import 'features/setup/mode_page.dart';
import 'features/shell/desktop_shell.dart';
import 'features/shell/section_page.dart';
import 'features/shell/sections.dart';
import 'providers.dart';

/// Chemins de l'application.
abstract final class Routes {
  static const mode = '/mode';
  static const assistant = '/assistant';
  static const connexionServeur = '/connexion-serveur';
  static const login = '/login';
  static const telephone = '/m';
  static const ecranAtelier = '/ecran-atelier';
}

/// Décide où aller selon l'état de l'appareil (logique pure, testée).
String? redirection({
  required ConfigAppareil config,
  required bool adminExiste,
  required bool connecte,
  required Section accueil,
  required String chemin,
}) {
  final setup = {Routes.mode, Routes.assistant, Routes.connexionServeur};
  String? vers(String cible) => chemin == cible ? null : cible;

  if (config.mode == null) return vers(Routes.mode);
  if (config.mode == ModeAppareil.serveur && !adminExiste) return vers(Routes.assistant);
  if (config.mode != ModeAppareil.serveur && !config.estAppaire) return vers(Routes.connexionServeur);
  if (!connecte) return vers(Routes.login);
  final accueilChemin = config.mode == ModeAppareil.telephone ? Routes.telephone : accueil.route;
  if (chemin == Routes.login || setup.contains(chemin) || chemin == '/') return accueilChemin;
  if (config.mode == ModeAppareil.telephone && chemin.startsWith('/app')) return Routes.telephone;
  if (config.mode != ModeAppareil.telephone && chemin.startsWith(Routes.telephone)) return accueilChemin;
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final rafraichir = ValueNotifier<int>(0);
  ref.listen(configAppareilProvider, (_, _) => rafraichir.value++);
  ref.listen(sessionProvider, (_, _) => rafraichir.value++);
  ref.listen(adminExisteProvider, (_, _) => rafraichir.value++);
  ref.onDispose(rafraichir.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: rafraichir,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      return redirection(
        config: ref.read(configAppareilProvider),
        adminExiste: ref.read(adminExisteProvider),
        connecte: session != null,
        accueil: session == null ? Section.todo : Section.accueil(session.permissions),
        chemin: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
      GoRoute(path: Routes.mode, builder: (_, _) => const ModePage()),
      GoRoute(path: Routes.assistant, builder: (_, _) => const AssistantServeurPage()),
      GoRoute(path: Routes.connexionServeur, builder: (_, _) => const ConnexionServeurPage()),
      GoRoute(
        path: Routes.login,
        builder: (_, _) =>
            ref.read(configAppareilProvider).mode == ModeAppareil.telephone ? const LoginTelephonePage() : const LoginPcPage(),
      ),
      GoRoute(path: Routes.telephone, builder: (_, _) => const AccueilTelephonePage()),
      GoRoute(path: Routes.ecranAtelier, builder: (_, _) => const EcranAtelierPage()),
      ShellRoute(
        builder: (context, state, child) => DesktopShell(chemin: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/app/:section',
            pageBuilder: (context, state) {
              final s = Section.depuisChemin(state.pathParameters['section']!) ?? Section.todo;
              // Passage doux d'un écran à l'autre (fondu + léger glissement).
              return CustomTransitionPage(
                key: ValueKey(s),
                transitionDuration: const Duration(milliseconds: 200),
                reverseTransitionDuration: const Duration(milliseconds: 120),
                child: SectionPage(section: s),
                transitionsBuilder: (_, animation, _, child) => FadeTransition(
                  opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.015),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                    child: child,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ],
  );
});
