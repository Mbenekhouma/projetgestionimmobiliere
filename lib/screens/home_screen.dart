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
                        return SizedBox(
                          height: 300,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: properties.length,
                            itemBuilder: (context, index) {
                              final bien = properties[index];
                              return Container(
                                width: 250,
                                margin: const EdgeInsets.symmetric(horizontal: 8),
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                        child: Image.network(
                                          bien.imageUrlFormatee,
                                          height: 150,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            height: 150,
                                            color: Colors.grey[200],
                                            child: const Icon(Icons.image, size: 40),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(bien.titre, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                            const SizedBox(height: 4),
                                            Text(bien.adresseFormatee, style: const TextStyle(color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                                            const SizedBox(height: 4),
                                            Text(bien.prixFormate, style: const TextStyle(color: Colors.indigo)),
                                            const SizedBox(height: 8),
                                            ElevatedButton(
                                              onPressed: () => context.pushNamed('bien', extra: bien),
                                              child: const Text('Détails'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      loading: () => const SizedBox(height: 300, child: Center(child: CircularProgressIndicator())),
                      error: (err, stack) => Center(child: Text('Erreur: $err')),
                    );
                  }),

                  const SizedBox(height: 16),

                  // 🔹 Bouton "Voir plus"
                  ElevatedButton.icon(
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
