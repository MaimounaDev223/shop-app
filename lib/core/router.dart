import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/login_page.dart';
import '../features/auth/splash_page.dart';
import '../features/cart/cart_page.dart';
import '../features/catalog/categories_page.dart';
import '../features/catalog/product_detail_page.dart';
import '../features/catalog/shop_page.dart';
import '../features/home/home_page.dart';
import '../features/profile/profile_page.dart';
import 'shell_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Prévient le routeur chaque fois que l'état de connexion change.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;

      if (auth.isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      final loggedIn = auth.value != null;
      if (!loggedIn) return location == '/login' ? null : '/login';
      if (location == '/login' || location == '/splash') return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(
        path: '/product/:id',
        builder: (_, state) => ProductDetailPage(
          productId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      ShellRoute(
        builder: (_, state, child) =>
            ShellPage(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomePage()),
          GoRoute(path: '/categories', builder: (_, _) => const CategoriesPage()),
          GoRoute(
            path: '/shop',
            builder: (_, state) => ShopPage(
              category: state.uri.queryParameters['category'],
              search: state.uri.queryParameters['search'],
            ),
          ),
          GoRoute(path: '/cart', builder: (_, _) => const CartPage()),
          GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
        ],
      ),
    ],
  );
});