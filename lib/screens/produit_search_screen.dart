import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/bottom_navbar_widget.dart';
import '../widgets/header_widget.dart';

class ProduitSearchScreen extends StatelessWidget {
  final String searchText;

  const ProduitSearchScreen({super.key, required this.searchText});

  // === Données statiques simulées ===
  final List<Map<String, dynamic>> produits = const [
    {
      'image': 'assets/images/maison1.jpg',
      'description': 'Belle maison moderne avec jardin',
      'prix': '45 000 000 FCFA',
      'type': 'vente',
      'categorie': 'maison',
      'lieu': 'Dakar',
      'superficie': '250 m²',
      'chambres': 4,
    },
    {
      'image': 'assets/images/app2.jpg',
      'description': 'Appartement 3 chambres à Mermoz',
      'prix': '250 000 FCFA / mois',
      'type': 'location',
      'categorie': 'appartement',
      'lieu': 'Mermoz',
      'superficie': '120 m²',
      'chambres': 3,
    },
    {
      'image': 'assets/images/studio6.jpg',
      'description': 'Studio très stylé à Mermoz',
      'prix': '250 000 FCFA / mois',
      'type': 'location',
      'categorie': 'studio',
      'lieu': 'Mermoz',
      'superficie': '35 m²',
      'chambres': 1,
    },
    {
      'image': 'assets/images/studio1.jpg',
      'description': 'Studio meublé à Ngor',
      'prix': '100 000 FCFA / mois',
      'type': 'location',
      'categorie': 'studio',
      'lieu': 'Ngor',
      'superficie': '30 m²',
      'chambres': 1,
    },
    {
      'image': 'assets/images/studio10.jpg',
      'description': 'Studio chic à Mermoz',
      'prix': '250 000 FCFA / mois',
      'type': 'location',
      'categorie': 'studio',
      'lieu': 'Mermoz',
      'superficie': '40 m²',
      'chambres': 1,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // === Filtrage local (simulation de recherche) ===
    final produitsFiltres = produits
        .where((p) =>
    p['categorie']
        .toLowerCase()
        .contains(searchText.toLowerCase()) ||
        p['lieu']
            .toLowerCase()
            .contains(searchText.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),

      // --- AppBar ---
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Résultats de recherche'),
      ),

      // --- Corps ---
      body: Column(
        children: [
          const HeaderWidget(),

          Expanded(
            child: produitsFiltres.isEmpty
                ? const Center(
              child: Text(
                "Aucun résultat trouvé",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: produitsFiltres.length,
              itemBuilder: (context, index) {
                final bien = produitsFiltres[index];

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
                      // === IMAGE + BADGE ===
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                            child: Image.asset(
                              bien['image'],
                              width: double.infinity,
                              height: 180,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.indigo,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                bien['categorie']
                                    .toString()
                                    .toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // === INFOS ===
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bien['description'],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),

                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 18,
                                    color: Colors.indigo),
                                const SizedBox(width: 6),
                                Text(bien['lieu']),
                                const SizedBox(width: 16),
                                const Icon(Icons.square_foot,
                                    size: 18,
                                    color: Colors.indigo),
                                const SizedBox(width: 6),
                                Text(bien['superficie']),
                              ],
                            ),

                            const SizedBox(height: 10),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  bien['prix'],
                                  style: const TextStyle(
                                    fontSize: 16,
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
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'Détails',
                                    style:
                                    TextStyle(color: Colors.white),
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
              },
            ),
          ),
        ],
      ),

      // --- Bottom Navigation ---
      bottomNavigationBar: const BottomNavbarWidget(
        activeTab: 'recherche',
      ),
    );
  }
}
