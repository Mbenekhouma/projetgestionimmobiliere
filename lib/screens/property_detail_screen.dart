import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/property_repository_mysql.dart';
import '../models/property_model.dart';
import '../providers/auth_provider.dart';

// FutureProvider pour récupérer les détails de la propriété
final propertyDetailProvider =
FutureProvider.family<PropertyModel, String>((ref, id) async {
  final repo = ref.watch(propertyRepositoryProvider);
  return repo.fetchPropertyDetail(id);
});

class PropertyDetailScreen extends ConsumerWidget {
  final String propertyId;

  const PropertyDetailScreen({Key? key, required this.propertyId})
      : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProperty = ref.watch(propertyDetailProvider(propertyId));
    final authState = ref.watch(authStateChangesProvider);
    final isLoggedIn = authState.asData?.value != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),

      appBar: AppBar(
        title: const Text("Détails du bien"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: isLoggedIn
            ? () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Contact propriétaire: Fonctionnalité à venir"),
                  ),
                );
              }
            : null, // Désactive le bouton si non connecté
        label: const Text("Contacter le propriétaire"),
        icon: const Icon(Icons.phone),
        backgroundColor: isLoggedIn ? Colors.indigo : Colors.grey,
        foregroundColor: Colors.white,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      body: asyncProperty.when(
        data: (property) {
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 90), // place pour le FAB
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // =========================
                // IMAGE (header)
                // =========================
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  child: _buildImage(property),
                ),

                const SizedBox(height: 12),

                // =========================
                // CARD INFOS
                // =========================
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 4,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // TITRE
                          Text(
                            property.titre,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // PRIX
                          Text(
                            "${property.prix} FCFA",
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 16),

                          // INFOS
                          _buildInfoRow(
                            Icons.category,
                            "Catégorie: ${property.categorie ?? 'N/A'}",
                          ),
                          _buildInfoRow(
                            Icons.home_work_outlined,
                            "Type: ${property.type}",
                          ),
                          if (property.statut != null && property.statut!.isNotEmpty)
                            _buildInfoRow(
                              Icons.flag_outlined,
                              "Statut: ${property.statut}",
                            ),
                          _buildInfoRow(
                            Icons.location_on_outlined,
                            property.adresse,
                          ),
                          _buildInfoRow(
                            Icons.square_foot_outlined,
                            "Surface: ${property.surface} m²",
                          ),

                          const SizedBox(height: 20),

                          // DESCRIPTION
                          if (property.description != null &&
                              property.description!.trim().isNotEmpty) ...[
                            const Text(
                              "Description",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              property.description!,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.5,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Erreur : $err",
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // IMAGE BUILDER
  // =========================
  Widget _buildImage(PropertyModel property) {
    if (property.imageUrl != null && property.imageUrl!.isNotEmpty) {
      final url = property.imageUrl!.trim();

      // Si c'est un asset
      if (url.startsWith('assets/')) {
        return Image.asset(
          url,
          height: 260,
          width: double.infinity,
          fit: BoxFit.cover,
        );
      }

      // Sinon network
      return Image.network(
        url,
        height: 260,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            height: 260,
            width: double.infinity,
            color: Colors.grey.shade300,
            child: const Icon(Icons.image_not_supported, size: 50),
          );
        },
      );
    }

    // fallback
    return Container(
      height: 260,
      width: double.infinity,
      color: Colors.grey.shade300,
      child: const Icon(Icons.home, size: 80, color: Colors.indigo),
    );
  }

  // =========================
  // INFO ROW UI
  // =========================
  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.indigo),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
