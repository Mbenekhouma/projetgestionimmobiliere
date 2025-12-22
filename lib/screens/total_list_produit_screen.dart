import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/property_model.dart';
import '../providers/properties_mysql_stream_provider.dart';
import '../widgets/header_widget.dart';
import '../widgets/bottom_navbar_widget.dart';

class TotalListProduitScreen extends ConsumerStatefulWidget {
  final String type;

  const TotalListProduitScreen({super.key, required this.type});

  @override
  ConsumerState<TotalListProduitScreen> createState() => _TotalListProduitScreenState();
}

class _TotalListProduitScreenState extends ConsumerState<TotalListProduitScreen> {
  late String selectedType;

  @override
  void initState() {
    super.initState();
    selectedType = widget.type;
  }

  @override
  Widget build(BuildContext context) {
    // Utilisation du provider unifié avec filtre par catégorie (vente ou location)
    final asyncProperties = ref.watch(propertiesStreamProviderWithFilters(
      PropertyFilters(categorie: selectedType),
    ));

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      body: SafeArea(
        child: Column(
          children: [
            const HeaderWidget(),

            // Bannière
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo, Color(0xFF6C63FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(50),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      selectedType == 'vente' ? Icons.sell : Icons.home,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    selectedType == 'vente' ? 'Biens en Vente' : 'Biens en Location',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Toggle buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => selectedType = 'vente'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedType == 'vente' ? Colors.indigo : Colors.grey[300],
                        foregroundColor: selectedType == 'vente' ? Colors.white : Colors.black,
                      ),
                      child: const Text('Vente'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => selectedType = 'location'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedType == 'location' ? Colors.indigo : Colors.grey[300],
                        foregroundColor: selectedType == 'location' ? Colors.white : Colors.black,
                      ),
                      child: const Text('Location'),
                    ),
                  ),
                ],
              ),
            ),

            // Liste
            Expanded(
              child: asyncProperties.when(
                data: (properties) {
                  if (properties.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun bien trouvé pour "$selectedType"',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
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
                error: (err, stack) => Center(child: Text("Erreur: $err")),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavbarWidget(activeTab: 'produits'),
    );
  }

  Widget _buildPropertyCard(BuildContext context, PropertyModel bien) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.network(
                  bien.imageUrlFormatee,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 180,
                    color: Colors.grey[200],
                    child: const Icon(Icons.home, size: 60, color: Colors.grey),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: selectedType == 'vente' ? Colors.green : Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    selectedType.toUpperCase(),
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bien.titre,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.indigo),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        bien.adresse,
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.square_foot, size: 18, color: Color(0xFF6C63FF)),
                    const SizedBox(width: 6),
                    Text('${bien.surface} m²', style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 16),
                    const Icon(Icons.category, size: 18, color: Color(0xFF6C63FF)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        bien.type,
                        style: const TextStyle(fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${bien.prix.toStringAsFixed(0)} FCFA',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4CAF50)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => context.push('/property/${bien.id}', extra: bien),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Détails'),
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