import 'package:material_ui/material_ui.dart';
import 'package:frontal/features/auth/auth_screen.dart';
import 'package:frontal/theme/app_page_transitions.dart';
import 'package:frontal/features/chat/chat_screen.dart';
import 'package:frontal/features/model_install/model_install_screen.dart';
import 'package:frontal/features/splash/splash_screen.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const auth = '/auth';
  static const modelInstall = '/setup/model';
  static const chat = '/chat';
}

GoRouter buildRouter({String initialLocation = AppRoutes.splash}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _fade(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.auth,
        pageBuilder: (context, state) => _fade(state, const AuthScreen()),
      ),
      GoRoute(
        path: AppRoutes.modelInstall,
        pageBuilder: (context, state) =>
            _fade(state, const ModelInstallScreen()),
      ),
      GoRoute(
        path: AppRoutes.chat,
        pageBuilder: (context, state) => _fade(state, const ChatScreen()),
      ),
    ],
  );
}

CustomTransitionPage<void> _fade(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: kAppPageTransitionDuration,
    reverseTransitionDuration: kAppPageReverseDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return buildAppPageTransition(animation, secondaryAnimation, child);
    },
  );
}
