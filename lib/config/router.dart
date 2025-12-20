import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:projetgestionimmobilier/screens/login_register_page.dart';

import '../providers/auth_provider.dart';

import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/admin_screen.dart';
import '../screens/user_profile.dart';
import '../screens/bien_screen.dart';
import '../screens/category_screen.dart';
import '../screens/total_list_produit_screen.dart';
import '../screens/produit_search_screen.dart';
import '../screens/property_detail_screen.dart';
import '../screens/client_profile_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // ✅ on WATCH ici (important)
  final authAsync = ref.watch(authStateChangesProvider);
  final roleAsync = ref.watch(userRoleStreamProvider);

  final refresh = GoRouterRefreshNotifier(ref);

  final user = authAsync.asData?.value;
  final isLoggedIn = user != null;

  final role = roleAsync.asData?.value ?? UserRole.unknown;

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,

    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, __) => const LoginRegisterPage(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (_, __) => const AdminProprietairesScreen(),
      ),
      GoRoute(
        path: '/profilProprio',
        name: 'profilProprio',
        builder: (_, __) => UserProfilePage(),
      ),
      GoRoute(
        path: '/clientProfile',
        name: 'clientProfile',
        builder: (_, __) => const ClientProfilePage(),
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) {
          final query = state.uri.queryParameters['q'] ?? '';
          return ProduitSearchScreen(searchText: query);
        },
      ),
      GoRoute(
        path: '/bien',
        name: 'bien',
        builder: (context, state) {
          final extra = state.extra;
          if (extra == null || extra is! Map<String, dynamic>) {
            return const Scaffold(
              body: Center(child: Text("Aucun bien fourni")),
            );
          }
          return BienScreen(bien: extra);
        },
      ),
      GoRoute(
        path: '/produits/:type',
        name: 'produits',
        builder: (context, state) {
          final type = state.pathParameters['type']!;
          return TotalListProduitScreen(type: type);
        },
      ),
      GoRoute(
        path: '/category/:category',
        name: 'category',
        builder: (context, state) {
          final category = state.pathParameters['category'];
          if (category == null || category.isEmpty) {
            return const Scaffold(
              body: Center(child: Text('Catégorie manquante')),
            );
          }
          return CategoryScreen(category: category);
        },
      ),
      GoRoute(
        path: '/property/:id',
        name: 'property_detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PropertyDetailScreen(propertyId: id);
        },
      ),
    ],

    redirect: (context, state) {
      final loc = state.matchedLocation;

      // 1) Attendre que les données initiales soient là (évite les sauts)
      if (authAsync.isLoading || (isLoggedIn && roleAsync.isLoading)) return null;

      // 🔒 PROTÉGER /admin
      if (loc == '/admin') {
        if (!isLoggedIn) return '/login';
        if (role != UserRole.admin) return '/home';
      }

      // 🔒 PROTÉGER /profilProprio (propriétaires uniquement)
      if (loc == '/profilProprio') {
        if (!isLoggedIn) return '/login';
        if (role != UserRole.proprietaire) return '/home';
      }

      // 🔒 PROTÉGER /clientProfile (utilisateurs simples uniquement)
      if (loc == '/clientProfile') {
        if (!isLoggedIn) return '/login';
        if (role != UserRole.user) return '/home';
      }

      // 🔄 ÉVITER /login si déjà connecté
      if (isLoggedIn && loc == '/login') {
        return '/home';
      }

      return null;
    },
  );
});

class GoRouterRefreshNotifier extends ChangeNotifier {
  GoRouterRefreshNotifier(Ref ref) {
    _sub1 = ref.listen(authStateChangesProvider, (_, __) => notifyListeners());
    _sub2 = ref.listen(userRoleStreamProvider, (_, __) => notifyListeners());
  }

  late final ProviderSubscription _sub1;
  late final ProviderSubscription _sub2;

  @override
  void dispose() {
    _sub1.close();
    _sub2.close();
    super.dispose();
  }
}
