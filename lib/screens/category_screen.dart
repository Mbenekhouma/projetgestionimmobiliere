import 'package:flutter/material.dart';
import 'package:projetgestionimmobilier/widgets/bottom_navbar_widget.dart';
import 'package:projetgestionimmobilier/widgets/header_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/property_model.dart';
import '../services/property_repository_mysql.dart';

final propertiesByTypeProvider = FutureProvider.family<List<PropertyModel>, String>((ref, type) async {
  final repo = ref.watch(propertyRepositoryProvider);
  return repo.fetchPropertiesByType(type);
});

class CategoryScreen extends ConsumerStatefulWidget {
  final String category;

  const CategoryScreen({
    super.key,
    required this.category,
  });

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  String activeTab = 'accueil';

  @override
  Widget build(BuildContext context) {
    final asyncProperties = ref.watch(propertiesByTypeProvider(widget.category));
    final category = widget.category;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      body: SafeArea(
        child: Column(
          children: [
            HeaderWidget(),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.indigo, Colors.white],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      category == 'maison'
                          ? Icons.home
                          : category == 'appartement'
                          ? Icons.apartment
                          : Icons.meeting_room,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${category[0].toUpperCase()}${category.substring(1)}s',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: asyncProperties.when(
                data: (properties) {
                  if (properties.isEmpty) {
                    return const Center(child: Text("Aucun bien trouvé pour cette catégorie."));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: properties.length,
                    itemBuilder: (context, index) {
                      final bien = properties[index];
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
                            )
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
                                  child: Image.network(
                                    bien.imageUrl ?? 'https://via.placeholder.com/400x200',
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
                                      category.toUpperCase(),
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
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.square_foot,
                                        size: 18,
                                        color: Color(0xFF6C63FF),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${bien.surface} m²',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                      /*const SizedBox(width: 16),
                                      const Icon(
                                        Icons.bed,
                                        size: 18,
                                        color: Color(0xFF6C63FF),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${bien.chambres ?? "N/A"}', // Chambres pas encore dans le modele
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700],
                                        ),
                                      ),*/
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${bien.prix} FCFA',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF4CAF50),
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          /*
                                          context.pushNamed(
                                            'property_detail',
                                             pathParameters: {'id': bien.id},
                                          );
                                          */
                                          // Ou si la route 'bien' attend un objet, on adapte.
                                          // Mais mieux vaut utiliser la nouvelle route detail
                                          context.push('/property/${bien.id}');
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.indigo,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          elevation: 0,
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
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text("Erreur: $err")),
              ),
            ),
          ],
        ),
      ),
      // Appel du widget bottom_navbar_widget
      bottomNavigationBar: BottomNavbarWidget(
        activeTab: 'category',
        //searchFocusNode: _searchFocusNode,
      ),

    );
  }

}
