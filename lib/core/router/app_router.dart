import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/book.dart';
import '../../providers/auth_provider.dart';
import '../../screens/book_details_screen.dart';
import '../../screens/favorites_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/settings_screen.dart';

/// Named route paths used across the app.
class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String home = '/home';
  static const String details = '/details';
  static const String favorites = '/favorites';
  static const String settings = '/settings';
}

/// Provides a single [GoRouter] instance with a reactive route guard.
final routerProvider = Provider<GoRouter>((ref) {
  final authRefresh = ValueNotifier<bool>(ref.read(authProvider).isLoggedIn);

  ref.listen<AuthState>(authProvider, (_, next) {
    authRefresh.value = next.isLoggedIn;
  });

  ref.onDispose(authRefresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final isLoggedIn = ref.read(authProvider).isLoggedIn;
      final isGoingToLogin = state.matchedLocation == AppRoutes.login;

      // Route guard: block unauthenticated users from entering app screens.
      if (!isLoggedIn && !isGoingToLogin) {
        return AppRoutes.login;
      }
      if (isLoggedIn && isGoingToLogin) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.details,
        redirect: (context, state) =>
            state.extra is Book ? null : AppRoutes.home,
        builder: (context, state) => BookDetailsScreen(
          book: state.extra as Book,
        ),
      ),
      GoRoute(
        path: AppRoutes.favorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
