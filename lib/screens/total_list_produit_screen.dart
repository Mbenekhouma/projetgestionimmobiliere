// ============================================================================
// FICHIER : lib/screens/total_list_produit_screen.dart (VERSION STREAMPROVIDER)
// ============================================================================
//
// Version convertie avec StreamProvider pour mise à jour automatique.
//
// Changements principaux :
//   ❌ StatefulWidget → ✅ ConsumerWidget
//   ❌ FutureBuilder   → ✅ StreamProvider
//   ❌ setState()      → ✅ Réactivité automatique
//   ✅ Mise à jour automatique toutes les 10 secondes
//   ✅ Filtres dynamiques (categorie, recherche)
//
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/property_model.dart';
import '../providers/properties_mysql_stream_provider.dart';
import '../widgets/header_widget.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/type_buttons_widget.dart';
import '../widgets/bottom_navbar_widget.dart';

// ============================================================================
// CONVERSION : StatefulWidget → ConsumerStatefulWidget
// ============================================================================
//
// Pourquoi ConsumerStatefulWidget et pas ConsumerWidget ?
//   → On a besoin de garder l'état local pour :
//     - selectedCategorie (vente/location)
//     - _searchController (contrôleur de recherche)
//     - _searchFocusNode (focus du champ de recherche)
//
// ConsumerStatefulWidget permet de :
//   ✅ Garder l'état local (comme StatefulWidget)
//   ✅ Accéder aux providers Riverpod (via ref)
//
// ============================================================================

class TotalListProduitScreen extends ConsumerStatefulWidget {
  final String categorie; // ✅ CHANGÉ : type → categorie (vente ou location)
  const TotalListProduitScreen({super.key, required this.categorie});

  @override
  ConsumerState<TotalListProduitScreen> createState() =>
      _TotalListProduitScreenState();
}

class _TotalListProduitScreenState
    extends ConsumerState<TotalListProduitScreen> {
  // États locaux - ✅ CHANGÉ : selectedType → selectedCategorie
  late String selectedCategorie;
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedCategorie = widget.categorie; // ✅ CHANGÉ
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // ✅ NOUVEAU : Watch du StreamProvider avec filtres
    // =========================================================================
    //
    // Le provider se met à jour automatiquement toutes les 10 secondes.
    // Quand selectedCategorie ou _searchController.text changent,
    // le provider est recréé avec les nouveaux filtres.
    //
    final asyncProperties = ref.watch(
      propertiesStreamProviderWithFilters(
        PropertyFilters(
          categorie: selectedCategorie, // ✅ CHANGÉ : type → categorie
          search: _searchController.text.isEmpty
              ? null
              : _searchController.text,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      body: SafeArea(
        child: Column(
          children: [
            const HeaderWidget(),

            // Barre de recherche
            SearchBarWidget(
              focusNode: _searchFocusNode,
              controller: _searchController,
              onChanged: (query) {
                setState(() {
                  // Le simple fait de faire setState() va relancer le build()
                  // qui va re-watch le provider avec _searchController.text mis à jour
                });
              },
            ),

            // Boutons de catégorie (Location / Vente) - ✅ CHANGÉ
            TypeButtonsWidget(
              selectedType: selectedCategorie, // Le widget peut garder son nom
              onChange: (categorie) {
                setState(() {
                  selectedCategorie = categorie; // ✅ Met à jour la catégorie
                });
              },
            ),

            const SizedBox(height: 10),

            // =====================================================================
            // ✅ CHANGEMENT MAJEUR : FutureBuilder → asyncProperties.when()
            // =====================================================================
            Expanded(
              child: asyncProperties.when(
                // ─────────────────────────────────────────────────────────────
                // État : LOADING (chargement)
                // ─────────────────────────────────────────────────────────────
                loading: () => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Colors.indigo),
                      SizedBox(height: 16),
                      Text(
                        'Chargement des biens...',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                // ─────────────────────────────────────────────────────────────
                // État : ERROR (erreur)
                // ─────────────────────────────────────────────────────────────
                error: (error, stackTrace) => Center(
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
                        "Erreur de chargement",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          error.toString(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          ref.invalidate(propertiesStreamProviderWithFilters(
                            PropertyFilters(
                              categorie: selectedCategorie, // ✅ CHANGÉ
                              search: _searchController.text.isEmpty
                                  ? null
                                  : _searchController.text,
                            ),
                          ));
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                        ),
                      ),
                    ],
                  ),
                ),

                // ─────────────────────────────────────────────────────────────
                // État : DATA (données disponibles)
                // ─────────────────────────────────────────────────────────────
                data: (produits) {
                  // Liste vide
                  if (produits.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.home_work_outlined,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun bien trouvé',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            selectedCategorie == 'location'
                                ? 'Aucun bien en location disponible'
                                : 'Aucun bien en vente disponible',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Liste des biens avec RefreshIndicator
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(propertiesStreamProviderWithFilters(
                        PropertyFilters(
                          categorie: selectedCategorie, // ✅ CHANGÉ
                          search: _searchController.text.isEmpty
                              ? null
                              : _searchController.text,
                        ),
                      ));
                      await ref.read(
                        propertiesStreamProviderWithFilters(
                          PropertyFilters(
                            categorie: selectedCategorie, // ✅ CHANGÉ
                            search: _searchController.text.isEmpty
                                ? null
                                : _searchController.text,
                          ),
                        ).future,
                      );
                    },
                    color: Colors.indigo,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: produits.length,
                      itemBuilder: (context, index) {
                        final bien = produits[index];
                        return _buildPropertyCard(context, bien);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavbarWidget(
        activeTab: 'produits',
        hasSearchBar: true,
        searchFocusNode: _searchFocusNode,
      ),
    );
  }

  // ============================================================================
  // Widget de carte de propriété - ✅ CORRIGÉ
  // ============================================================================
  Widget _buildPropertyCard(BuildContext context, PropertyModel bien) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Image du bien
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Image.network(
                  bien.imageUrl,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 180,
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.home,
                      size: 60,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              // Badge de la catégorie (Location / Vente) - ✅ CHANGÉ
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: bien.categorie.toLowerCase() == 'location'
                        ? Colors.blue
                        : Colors.green,
                  ),
                  child: Text(
                    bien.categorieLabel.toUpperCase(), // ✅ Utilise le label
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Informations du bien
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre
                Text(
                  bien.titre,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Adresse - ✅ CORRIGÉ : gère le null
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: Colors.indigo,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        bien.adresseFormatee, // ✅ Utilise le getter
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Caractéristiques - ✅ CORRIGÉ : suppression chambres
                Row(
                  children: [
                    const Icon(
                      Icons.category,
                      size: 18,
                      color: Colors.indigo,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      bien.typeLabel, // ✅ Type : maison/studio/appartement
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 16),
                    const Icon(
                      Icons.square_foot,
                      size: 18,
                      color: Colors.indigo,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      bien.superficieFormatee, // ✅ Gère le null
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Prix et bouton
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      bien.prixFormate,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4CAF50),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        context.pushNamed(
                          'bien',
                          extra: bien,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Détails",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 📝 RÉSUMÉ DES CHANGEMENTS
// ============================================================================
//
// ✅ CHANGEMENTS PRINCIPAUX :
// ---------------------------
//
// 1. Renommage de la propriété :
//    - final String type → final String categorie
//    - selectedType → selectedCategorie
//
// 2. Mise à jour des filtres :
//    - PropertyFilters(type: ...) → PropertyFilters(categorie: ...)
//
// 3. Badge de la carte :
//    - bien.type → bien.categorie
//    - Ajout de bien.categorieLabel pour l'affichage
//
// 4. Caractéristiques :
//    - Suppression de bien.chambresFormatees (n'existe plus)
//    - Ajout de bien.typeLabel (maison/studio/appartement)
//
// 5. Adresse :
//    - bien.adresse → bien.adresseFormatee (gère le null)
//
// 6. Superficie :
//    - bien.superficieFormatee gère maintenant les valeurs null
//
// ============================================================================