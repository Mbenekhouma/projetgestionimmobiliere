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
  final PropertyModel? property; // Optionnel : passé depuis la liste pour affichage immédiat

  const PropertyDetailScreen({
    Key? key, 
    required this.propertyId, 
    this.property
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Si l'objet 'property' est passé, on l'utilise directement.
    // Sinon, on utilise le provider pour le charger depuis le réseau.
    final asyncProperty = property != null 
        ? AsyncData(property!) 
        : ref.watch(propertyDetailProvider(propertyId));
    
    final authState = ref.watch(authStateChangesProvider);
    final isLoggedIn = authState.asData?.value != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CircleAvatar(
          backgroundColor: Colors.white.withOpacity(0.9),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.indigo),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),

      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        width: double.infinity,
        child: FloatingActionButton.extended(
          onPressed: isLoggedIn
              ? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Contact propriétaire: Fonctionnalité à venir"),
                    ),
                  );
                }
              : null, // Désactive le bouton si non connecté
          label: Text(
            isLoggedIn ? "Contacter le propriétaire" : "Connectez-vous pour contacter",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          icon: Icon(isLoggedIn ? Icons.phone : Icons.lock_outline),
          backgroundColor: isLoggedIn ? Colors.indigo : Colors.grey.shade400,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      body: asyncProperty.when(
        data: (property) {
          final isVente = property.categorie?.toLowerCase() == 'vente';

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Image Header section
                Stack(
                  children: [
                    _buildImage(property),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8F9FE),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 100,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isVente ? Colors.green : Colors.blue,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
                        ),
                        child: Text(
                          (property.categorie ?? 'BIEN').toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Header: Title & Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  property.titre,
                                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.indigo),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on, color: Colors.indigo, size: 18),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        property.adresse,
                                        style: TextStyle(fontSize: 15, color: Colors.grey[700], fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          _buildStatusBadge(property.statut),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 3. Price Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.indigo, Colors.indigo.shade800],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 28),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Prix du bien",
                                  style: TextStyle(color: Colors.white70, fontSize: 14),
                                ),
                                Text(
                                  property.prixFormate,
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // 4. Specification Grid
                      const Text(
                        "Spécifications",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 16),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        childAspectRatio: 2.5,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: [
                          _buildGridItem(Icons.home_work_outlined, "Type habitation", property.type),
                          _buildGridItem(Icons.square_foot, "Superficie", "${property.surface} m²"),
                          _buildGridItem(Icons.category, "Destination", property.categorie ?? "N/A"),
                          _buildGridItem(Icons.check_circle_outline, "État", property.statut),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // 5. Description
                      if (property.description != null && property.description!.isNotEmpty) ...[
                        const Text(
                          "Description",
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          property.description!,
                          style: TextStyle(fontSize: 15, color: Colors.grey[800], height: 1.7),
                        ),
                      ],
                      
                      const SizedBox(height: 32),
                      
                      // 6. Extra Info (Owner placeholder)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.indigo.shade50,
                              radius: 24,
                              child: const Icon(Icons.person, color: Colors.indigo),
                            ),
                            const SizedBox(width: 16),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Vendeur certifié", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text("Propriétaire vérifié SenImmo", style: TextStyle(color: Colors.grey, fontSize: 14)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 60),
                const SizedBox(height: 16),
                Text(
                  "Erreur : $err",
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => ref.refresh(propertyDetailProvider(propertyId)),
                  child: const Text("Réessayer"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // HELPER BUILDERS
  // =========================

  Widget _buildStatusBadge(String statut) {
    final isDisp = statut.toLowerCase() == 'disponible';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDisp ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        statut.toUpperCase(),
        style: TextStyle(
          color: isDisp ? Colors.green.shade700 : Colors.red.shade700,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildGridItem(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: Colors.indigo),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(PropertyModel property) {
    final url = property.imageUrlFormatee.trim();

    return Container(
      height: 350,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
      ),
      child: url.startsWith('assets/')
          ? Image.asset(url, height: 350, width: double.infinity, fit: BoxFit.cover)
          : Image.network(
              url,
              height: 350,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 350,
                width: double.infinity,
                color: Colors.grey.shade200,
                child: const Icon(Icons.home, size: 100, color: Colors.indigo),
              ),
            ),
    );
  }
}
