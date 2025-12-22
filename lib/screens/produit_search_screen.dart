import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/bottom_navbar_widget.dart';
import '../widgets/header_widget.dart';
import '../providers/properties_mysql_stream_provider.dart';
import '../models/property_model.dart';

class ProduitSearchScreen extends ConsumerWidget {
  final String searchText;

  const ProduitSearchScreen({super.key, required this.searchText});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // === Récupération des données dynamiques depuis le provider ===
    final asyncProperties = ref.watch(
      propertiesStreamProviderWithFilters(
        PropertyFilters(search: searchText),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),

      // --- AppBar ---
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text('Recherche : "$searchText"'),
      ),

      // --- Corps ---
      body: Column(
        children: [
          const HeaderWidget(),

          Expanded(
            child: asyncProperties.when(
              data: (properties) {
                if (properties.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          "Aucun bien ne correspond à votre recherche",
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: properties.length,
                  itemBuilder: (context, index) {
                    final bien = properties[index];
                    return _buildPropertyCard(context, bien);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    "Erreur lors de la recherche : $err",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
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

  Widget _buildPropertyCard(BuildContext context, PropertyModel bien) {
    return GestureDetector(
      onTap: () => context.push('/property/${bien.id}', extra: bien),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // === IMAGE + BADGE ===
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.network(
                    bien.imageUrlFormatee,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 200,
                        color: Colors.grey[100],
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint("❌ [ProduitSearchScreen] Erreur image: $error");
                      return Container(
                        height: 200,
                        color: Colors.grey[200],
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image, size: 40, color: Colors.grey),
                            SizedBox(height: 8),
                            Text("Image indisponible", style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: bien.categorie?.toLowerCase() == 'vente' 
                          ? Colors.green.withOpacity(0.9) 
                          : Colors.blue.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)
                      ],
                    ),
                    child: Text(
                      (bien.type.isNotEmpty ? bien.type : (bien.categorie ?? 'BIEN')).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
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
                    bien.titre,
                    style: const TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold, 
                      color: Colors.indigo,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 18, color: Colors.indigo),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          bien.adresse,
                          style: TextStyle(color: Colors.grey[700], fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.square_foot, size: 18, color: Colors.indigo),
                      const SizedBox(width: 4),
                      Text(
                        '${bien.surface} m²',
                        style: TextStyle(color: Colors.grey[700], fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.sell, size: 18, color: Colors.indigo),
                      const SizedBox(width: 4),
                      Text(
                        bien.statut.toUpperCase(),
                        style: TextStyle(
                          color: bien.estDisponible ? Colors.green : Colors.red, 
                          fontSize: 12, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        bien.prixFormate,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4CAF50),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          context.push('/property/${bien.id}', extra: bien);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 2,
                        ),
                        child: const Text('Détails', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
