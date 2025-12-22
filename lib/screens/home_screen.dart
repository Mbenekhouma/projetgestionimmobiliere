import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../widgets/header_widget.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/category_widget.dart';
import '../widgets/type_buttons_widget.dart';
import '../widgets/bottom_navbar_widget.dart';
import '../providers/properties_mysql_stream_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String selectedType = 'vente';
  String selectedCategory = '';
  final FocusNode _searchFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    debugPrint("🔥 HomeScreen build() appelé");

    // ✅ IMPORTANT: écouter le stream auth (rebuild auto quand signOut)
    final authAsync = ref.watch(authStateChangesProvider);
    final user = authAsync.asData?.value; // User? (null si déconnecté)

    // Rôle (optionnel)
    final roleAsync = ref.watch(userRoleStreamProvider);
    final roleStr = roleAsync.when(
      data: (r) => r.name,
      loading: () => "loading...",
      error: (_, __) => "error",
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      body: SafeArea(
        child: ListView(
          children: [
            // ✅ DEBUG
            if (user != null)
              Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(8),
                child: Text(
                  "DEBUG: Logged as ${user.email}\nUID: ${user.uid}\nRole: $roleStr",
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),

            const HeaderWidget(),

            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/fond3.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
              child: Column(
                children: [
                  const Text(
                    "Trouvez votre bien idéal",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    "chez SenImmo",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SearchBarWidget(focusNode: _searchFocusNode),
                  const SizedBox(height: 16),
                  TypeButtonsWidget(
                    selectedType: selectedType,
                    onChange: (type) => setState(() => selectedType = type),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            CategoryWidget(
              selectedCategory: selectedCategory,
              onSelect: (id) {
                setState(() => selectedCategory = id);
                context.goNamed('category', pathParameters: {'category': id});
              },
            ),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start, // Align "Nos Produits" to left
                children: [
                   const Text(
                    "Nos Produits",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Consumer(builder: (context, ref, _) {
                    final asyncProps = ref.watch(propertiesStreamProviderWithFilters(
                      PropertyFilters(categorie: selectedType),
                    ));
                    return asyncProps.when(
                      data: (properties) {
                        if (properties.isEmpty) {
                          return const SizedBox(
                              height: 100,
                              child: Center(child: Text('Aucun bien trouvé'))
                          );
                        }

                        // Use PageController for the slider
                        final PageController _pageController = PageController();

                        return SizedBox(
                          height: 500, // Increased height significantly to prevent overflow
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              PageView.builder(
                                controller: _pageController,
                                itemCount: properties.length,
                                itemBuilder: (context, index) {
                                  final bien = properties[index];

                                  return Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.symmetric(horizontal: 16), // Padding for arrows
                                    child: Card(
                                      elevation: 4,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            flex: 1, // Balanced flex to give more space to text
                                            child: ClipRRect(
                                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                              child: Image.network(
                                                bien.imageUrlFormatee,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Container(
                                                  color: Colors.grey[200],
                                                  child: const Icon(Icons.image, size: 50, color: Colors.grey),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 1, // Balanced flex
                                            child: Padding(
                                              padding: const EdgeInsets.all(12.0),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    bien.titre,
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    bien.adresseFormatee,
                                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Row(
                                                    children: [
                                                      const Icon(Icons.square_foot, size: 14, color: Colors.indigo),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        '${bien.surface} m²',
                                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    bien.prixFormate,
                                                    style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 16),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 10),
                                                  SizedBox(
                                                    width: double.infinity,
                                                    child: ElevatedButton(
                                                      onPressed: () => context.pushNamed(
                                                        'property_detail',
                                                        pathParameters: {'id': bien.id},
                                                        extra: bien, // Passe l'objet complet
                                                      ),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: Colors.indigo,
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                      ),
                                                      child: const Text('Détails', style: TextStyle(color: Colors.white)),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },

                              ),
                              
                              // Left Arrow
                              Positioned(
                                left: 0,
                                child: CircleAvatar(
                                  backgroundColor: Colors.white.withOpacity(0.8),
                                  child: IconButton(
                                    icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.indigo),
                                    onPressed: () {
                                      _pageController.previousPage(
                                        duration: const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    },
                                  ),
                                ),
                              ),

                              // Right Arrow
                              Positioned(
                                right: 0,
                                child: CircleAvatar(
                                  backgroundColor: Colors.white.withOpacity(0.8),
                                  child: IconButton(
                                    icon: const Icon(Icons.arrow_forward_ios, size: 20, color: Colors.indigo),
                                    onPressed: () {
                                      _pageController.nextPage(
                                        duration: const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      loading: () => const SizedBox(height: 300, child: Center(child: CircularProgressIndicator())),
                      error: (err, stack) => Center(child: Text('Erreur: $err')),
                    );
                  }),

                  const SizedBox(height: 16),

                  // 🔹 Bouton "Voir plus"
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/produits/$selectedType');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      icon: const Icon(Icons.arrow_forward, color: Colors.white),
                      label: const Text(
                        "Voir plus",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavbarWidget(
        activeTab: 'accueil',
        searchFocusNode: _searchFocusNode,
      ),
    );
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }
}
