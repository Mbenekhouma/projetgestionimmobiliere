// ============================================================================
// FICHIER : lib/providers/router_provider.dart (VERSION CORRIGÉE)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/property_model.dart';
import '../screens/home_screen.dart';
import '../screens/total_list_produit_screen.dart';
import '../screens/produit_search_screen.dart';
import '../screens/bien_screen.dart';
import '../screens/category_screen.dart';
import '../screens/user_profile.dart';

// ============================================================================
// PROVIDER : Configuration des routes GoRouter
// ============================================================================
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    debugLogDiagnostics: true, // ✅ Ajout pour debug en développement
    routes: [
      // ======================================================================
      // ROUTE : Page d'accueil
      // ======================================================================
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      // ======================================================================
      // ROUTE : Page de recherche
      // ======================================================================
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) {
          // Récupération du paramètre de recherche "q" depuis l'URL
          final query = state.uri.queryParameters['q'] ?? '';
          return ProduitSearchScreen(searchText: query);
        },
      ),

      // ======================================================================
      // ROUTE : Détails d'un bien - ✅ CORRIGÉE
      // ======================================================================
      GoRoute(
        path: '/bien',
        name: 'bien',
        builder: (context, state) {
          final extra = state.extra;

          // Vérification que extra est bien un PropertyModel
          if (extra == null || extra is! PropertyModel) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Erreur'),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red[300],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Aucun bien fourni',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.goNamed('home'),
                      icon: const Icon(Icons.home),
                      label: const Text('Retour à l\'accueil'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Passer le PropertyModel au BienScreen
          return BienScreen(bien: extra);
        },
      ),

      // ======================================================================
      // ROUTE : Liste complète des produits par catégorie - ✅ CORRIGÉE
      // ======================================================================
      // Note : Le paramètre s'appelle maintenant "categorie" au lieu de "type"
      // pour correspondre à la structure de la BDD
      GoRoute(
        path: '/produits/:categorie',
        name: 'produits',
        builder: (context, state) {
          final categorie = state.pathParameters['categorie'];

          // Validation de la catégorie
          if (categorie == null ||
              !['vente', 'location'].contains(categorie.toLowerCase())) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Erreur'),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Catégorie invalide : $categorie',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Valeurs acceptées : vente, location',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.goNamed('home'),
                      icon: const Icon(Icons.home),
                      label: const Text('Retour à l\'accueil'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return TotalListProduitScreen(categorie: categorie);
        },
      ),

      // ======================================================================
      // ROUTE : Filtrage par type (maison, studio, appartement) - ✅ CORRIGÉE
      // ======================================================================
      GoRoute(
        path: '/category/:type',
        name: 'category',
        builder: (context, state) {
          final type = state.pathParameters['type'];

          // Validation du type
          if (type == null || type.isEmpty) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Erreur'),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red[300],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Type de bien manquant',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Valeurs acceptées : maison, studio, appartement',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.goNamed('home'),
                      icon: const Icon(Icons.home),
                      label: const Text('Retour à l\'accueil'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Validation des valeurs acceptées
          if (!['maison', 'studio', 'appartement'].contains(type.toLowerCase())) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Erreur'),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Type invalide : $type',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Valeurs acceptées : maison, studio, appartement',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.goNamed('home'),
                      icon: const Icon(Icons.home),
                      label: const Text('Retour à l\'accueil'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return CategoryScreen(type: type);
        },
      ),

      // ======================================================================
      // ROUTE : Profil utilisateur
      // ======================================================================
      GoRoute(
        path: '/profil',
        name: 'profil',
        builder: (context, state) => const UserProfilePage(),
      ),
    ],

    // ========================================================================
    // GESTION DES ERREURS 404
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
              Icon(
                Icons.error_outline,
                size: 80,
                color: Colors.red[300],
              ),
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
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'La page "${state.matchedLocation}" n\'existe pas',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => context.goNamed('home'),
                icon: const Icon(Icons.home),
                label: const Text('Retour à l\'accueil'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
});

// ============================================================================
// 📝 RÉSUMÉ DES CORRECTIONS
// ============================================================================
//
// ✅ CHANGEMENTS PRINCIPAUX :
// ---------------------------
//
// 1. Route /bien :
//    - Vérification stricte du type PropertyModel (au lieu de Map)
//    - Page d'erreur améliorée avec bouton retour
//    - Passage direct du PropertyModel au BienScreen
//
// 2. Route /produits/:categorie :
//    - Renommage du paramètre : type → categorie
//    - Validation des valeurs acceptées : 'vente', 'location'
//    - Page d'erreur avec message explicite
//    - Passage du paramètre categorie au TotalListProduitScreen
//
// 3. Route /category/:type :
//    - Paramètre conservé comme "type" (car filtre par type de bien)
//    - Validation des valeurs : 'maison', 'studio', 'appartement'
//    - Pages d'erreur cohérentes
//    - Passage du paramètre type au CategoryScreen
//
// 4. Amélioration générale :
//    - Ajout de debugLogDiagnostics pour le debug
//    - Ajout d'un errorBuilder pour les 404
//    - Messages d'erreur explicites et cohérents
//    - Boutons de retour à l'accueil sur toutes les erreurs
//    - const sur UserProfilePage
//
// 5. Clarification de la terminologie :
//    - categorie = vente/location (pour /produits)
//    - type = maison/studio/appartement (pour /category)
//
// ============================================================================
//
// UTILISATION DES ROUTES :
// ------------------------
//
// Navigation vers la liste des biens en vente :
//   context.pushNamed('produits', pathParameters: {'categorie': 'vente'});
//   // ou
//   context.push('/produits/vente');
//
// Navigation vers la liste des maisons :
//   context.pushNamed('category', pathParameters: {'type': 'maison'});
//   // ou
//   context.push('/category/maison');
//
// Navigation vers les détails d'un bien :
//   context.pushNamed('bien', extra: propertyModel);
//
// Navigation vers la recherche :
//   context.pushNamed('search', queryParameters: {'q': 'dakar'});
//   // ou
//   context.push('/search?q=dakar');
//
// ============================================================================