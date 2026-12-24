import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/categories/presentation/home_screen.dart';
import '../../features/deck/presentation/deck_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/paywall/presentation/paywall_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String home = '/';
  static const String deck = '/deck/:categoryId';
  static const String favorites = '/favorites';
  static const String paywall = '/paywall';
  static const String settings = '/settings';

  static String deckPath(String categoryId) => '/deck/$categoryId';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.deck,
        name: 'deck',
        builder: (context, state) {
          final categoryId = state.pathParameters['categoryId'] ?? 'rompehielos';
          return DeckScreen(categoryId: categoryId);
        },
      ),
      GoRoute(
        path: AppRoutes.favorites,
        name: 'favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.paywall,
        name: 'paywall',
        builder: (context, state) {
          return PaywallScreen(
            reason: state.uri.queryParameters['reason'],
            categoryTitle: state.uri.queryParameters['title'],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
