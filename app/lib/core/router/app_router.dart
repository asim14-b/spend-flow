import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/forgot_pin_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/pin_sent_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/home_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../../state/auth_controller.dart';

/// Bridges a Riverpod provider to a [Listenable] so GoRouter re-evaluates
/// `redirect` whenever auth state changes.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider).status;
      final loc = state.matchedLocation;

      const unauthRoutes = {'/login', '/signup', '/pin-sent', '/forgot-pin'};

      // While bootstrapping, stay on the splash screen.
      if (auth == AuthStatus.unknown) {
        return loc == '/' ? null : '/';
      }
      if (auth == AuthStatus.authenticated) {
        // Authenticated users never see splash/auth screens.
        if (loc == '/' || unauthRoutes.contains(loc)) return '/home';
        return null;
      }
      // Unauthenticated.
      if (loc == '/home' || loc == '/') return '/login';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
      GoRoute(
        path: '/pin-sent',
        builder: (_, state) {
          final extra = (state.extra as Map?) ?? const {};
          return PinSentScreen(
            email: extra['email'] as String? ?? '',
            message: extra['message'] as String? ?? '',
          );
        },
      ),
      GoRoute(path: '/forgot-pin', builder: (_, __) => const ForgotPinScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeShell()),
    ],
  );
});
