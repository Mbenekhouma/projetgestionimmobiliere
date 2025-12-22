import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:projetgestionimmobilier/screens/login_register_page.dart';

import '../providers/auth_provider.dart';
import '../screens/home_screen.dart';
import '../screens/admin_screen.dart';
import '../screens/user_profile.dart';
import '../screens/bien_screen.dart';
import '../screens/category_screen.dart';
import '../screens/total_list_produit_screen.dart';
import '../screens/produit_search_screen.dart';
import '../screens/property_detail_screen.dart';
import '../screens/client_profile_page.dart';
import '../models/property_model.dart';

// ============================================================================
// PROVIDER : Configuration des routes GoRouter
// ============================================================================
final routerProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(authStateChangesProvider);
  final roleAsync = ref.watch(userRoleStreamProvider);

  final refresh = GoRouterRefreshNotifier(ref);

  final user = authAsync.asData?.value;
  final isLoggedIn = user != null;

  final role = roleAsync.asData?.value ?? UserRole.unknown;

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    debugLogDiagnostics: true,

    routes: [
      // === Login ===
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, __) => const LoginRegisterPage(),
      ),

      // === Home ===
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (_, __) => const HomeScreen(),
      ),

      // === Admin ===
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (_, __) => const AdminProprietairesScreen(),
      ),

      // === Profil Propriétaire ===
      GoRoute(
        path: '/profilProprio',
        name: 'profilProprio',
        builder: (_, __) => const UserProfilePage(),
      ),

      // === Profil Client ===
      GoRoute(
        path: '/clientProfile',
        name: 'clientProfile',
        builder: (_, __) => const ClientProfilePage(),
      ),

      // === Recherche ===
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) {
          final query = state.uri.queryParameters['q'] ?? '';
          return ProduitSearchScreen(searchText: query);
        },
      ),

      // === Détail d'un bien ===
      GoRoute(
        path: '/bien',
        name: 'bien',
        builder: (context, state) {
          final extra = state.extra;
          // Accept Map OR PropertyModel
          if (extra == null || (extra is! Map<String, dynamic> && extra is! PropertyModel)) {
            return const Scaffold(
              body: Center(child: Text("Aucun bien fourni ou format incorrect")),
            );
          }
          return BienScreen(bien: extra);
        },
      ),

      // === Liste produits par type (vente/location) ===
      GoRoute(
        path: '/produits/:type',
        name: 'produits',
        builder: (context, state) {
          final type = state.pathParameters['type']!;
          return TotalListProduitScreen(type: type);
        },
      ),

      // === Catégorie (maison/appartement/studio) ===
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

      // === Détail propriété ===
       GoRoute(
        path: '/property/:id',
        name: 'property_detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final property = state.extra is PropertyModel ? state.extra as PropertyModel : null;
          return PropertyDetailScreen(propertyId: id, property: property);
        },
      ),
    ],

    // ========================================================================
    // REDIRECTIONS
    // ========================================================================
    redirect: (context, state) {
      final loc = state.matchedLocation;

      // Attendre que les données initiales soient là
      if (authAsync.isLoading || (isLoggedIn && roleAsync.isLoading)) {
        return null;
      }

      // 🔒 PROTÉGER /admin (admin uniquement)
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

    // ========================================================================
    // ERREUR 404
    // ========================================================================
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Page introuvable'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
              const SizedBox(height: 24),
              const Text(
                '404',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Page introuvable',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => context.goNamed('home'),
                icon: const Icon(Icons.home),
                label: const Text('Retour à l\'accueil'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
              ),
            ],
          ),
        ),
      );
    },
  );
});

// ============================================================================
// REFRESH NOTIFIER
// ============================================================================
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