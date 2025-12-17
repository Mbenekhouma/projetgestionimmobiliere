import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/header_widget.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/type_buttons_widget.dart';
import '../widgets/bottom_navbar_widget.dart';

class TotalListProduitScreen extends StatefulWidget {
  final String type; // vente | location

  const TotalListProduitScreen({super.key, required this.type});

  @override
  State<TotalListProduitScreen> createState() =>
      _TotalListProduitScreenState();
}

class _TotalListProduitScreenState extends State<TotalListProduitScreen> {
  late String selectedType;
  final FocusNode _searchFocusNode = FocusNode();

  final List<Map<String, dynamic>> allProduits = [
    {
      'image': 'assets/images/maison1.jpg',
      'description': 'Belle maison moderne avec jardin',
      'prix': '45 000 000 FCFA',
      'type': 'vente',
      'categorie': 'maison',
      'superficie': '250 m²',
      'chambres': 4,
    },
    {
      'image': 'assets/images/app1.jpg',
      'description': 'Appartement spacieux au centre-ville',
      'prix': '30 000 000 FCFA',
      'type': 'vente',
      'categorie': 'appartement',
      'superficie': '120 m²',
      'chambres': 3,
    },
    {
      'image': 'assets/images/studio1.jpg',
      'description': 'Studio moderne',
      'prix': '130 000 FCFA / mois',
      'type': 'location',
      'categorie': 'studio',
      'superficie': '35 m²',
      'chambres': 1,
    },
  ];

  @override
  void initState() {
    super.initState();
    selectedType = widget.type;
  }

  @override
  Widget build(BuildContext context) {
    final produits = allProduits
        .where((p) => p['type'] == selectedType)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      body: SafeArea(
        child: Column(
          children: [
            const HeaderWidget(),
            SearchBarWidget(focusNode: _searchFocusNode),
            TypeButtonsWidget(
              selectedType: selectedType,
              onChange: (type) => setState(() => selectedType = type),
            ),
            const SizedBox(height: 10),

            // === LISTE DES BIENS ===
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: produits.length,
                itemBuilder: (context, index) {
                  final bien = produits[index];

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
                                errorBuilder: (_, __, ___) => Container(
                                  height: 180,
                                  color: Colors.grey[200],
                                  child: Icon(
                                    Icons.home,
                                    size: 60,
                                    color: Colors.grey[400],
                                  ),
                                ),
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
                                  bien['categorie'].toString().toUpperCase(),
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
                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  const Icon(Icons.square_foot,
                                      size: 18, color: Colors.indigo),
                                  const SizedBox(width: 6),
                                  Text(bien['superficie']),
                                  const SizedBox(width: 16),
                                  const Icon(Icons.bed,
                                      size: 18, color: Colors.indigo),
                                  const SizedBox(width: 6),
                                  Text('${bien['chambres']}'),
                                ],
                              ),

                              const SizedBox(height: 12),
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
                                      style: TextStyle(color: Colors.white),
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
      ),

      // === BOTTOM NAVBAR ===
      bottomNavigationBar: BottomNavbarWidget(
        activeTab: 'produits',
        hasSearchBar: true,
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
