import 'package:flutter/material.dart';
import '../models/property_model.dart';
import '../services/api_config.dart';

class BienScreen extends StatelessWidget {
  final dynamic bien; // Accept both PropertyModel and Map

  const BienScreen({super.key, required this.bien});

  @override
  Widget build(BuildContext context) {
    // Handle both PropertyModel and Map<String, dynamic>
    final String titre;
    final String? imageUrl;
    final String adresse;
    final double prix;
    final String type;
    final int surface;
    final String? description;
    final String? categorie;

    if (bien is PropertyModel) {
      titre = bien.titre;
      imageUrl = bien.imageUrl;
      adresse = bien.adresse;
      prix = bien.prix;
      type = bien.type;
      surface = bien.surface;
      description = bien.description;
      categorie = bien.categorie;
    } else if (bien is Map<String, dynamic>) {
      titre = bien['titre'] ?? 'Sans titre';
      imageUrl = bien['image'] ?? bien['imageUrl'];
      adresse = bien['adresse'] ?? 'Adresse non spécifiée';
      prix = double.tryParse(bien['prix']?.toString() ?? '0') ?? 0.0;
      type = bien['type'] ?? 'Inconnu';
      surface = int.tryParse(bien['surface']?.toString() ?? '0') ?? 0;
      description = bien['description'];
      categorie = bien['categorie'];
    } else {
      titre = 'Erreur';
      imageUrl = null;
      adresse = '';
      prix = 0;
      type = '';
      surface = 0;
      description = null;
      categorie = null;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      appBar: AppBar(
        title: Text(titre, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Stack(
              children: [
                Image.network(
                  (bien is PropertyModel) 
                      ? bien.imageUrlFormatee 
                      : ApiConfig.getImageUrl(imageUrl ?? ''),
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 300,
                    color: Colors.grey[300],
                    child: const Center(
                      child: Icon(Icons.image, size: 80, color: Colors.grey),
                    ),
                  ),
                ),
                if (categorie != null)
                  Positioned(
                    top: 16,
                    right: 16,
                    child: _buildBadge(
                      categorie!.toUpperCase(),
                      categorie!.toLowerCase() == 'vente' ? Colors.green : Colors.blue,
                    ),
                  ),
              ],
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.indigo),
                      const SizedBox(width: 8),
                      Expanded(child:Text(adresse, style: TextStyle(color: Colors.grey[700]))),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Prix
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.green.shade400, Colors.green.shade600]),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text('Prix', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 6),
                        Text(
                          '${prix.toStringAsFixed(0)} FCFA',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Caractéristiques
                  const Text('Caractéristiques', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _caracteristique(Icons.category, 'Type', type)),
                      const SizedBox(width: 12),
                      Expanded(child: _caracteristique(Icons.square_foot, 'Superficie', '$surface m²')),
                    ],
                  ),

                  // Description
                  if (description != null && description.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text('Description', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(description, style: TextStyle(color: Colors.grey[800], height: 1.5)),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Contact Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showContactDialog(context),
                      icon: const Icon(Icons.phone),
                      label: const Text('Contacter le propriétaire', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  Widget _caracteristique(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: Colors.indigo),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(value, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Contacter le propriétaire'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📞 Téléphone : +221 XX XXX XX XX'),
            SizedBox(height: 8),
            Text('📧 Email : contact@example.com'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
        ],
      ),
    );
  }
}
