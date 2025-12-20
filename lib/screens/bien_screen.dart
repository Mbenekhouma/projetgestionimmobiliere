import 'package:flutter/material.dart';
import '../models/property_model.dart';

class BienScreen extends StatelessWidget {
  final PropertyModel bien;

  const BienScreen({super.key, required this.bien});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),

      // =============================================================
      // APP BAR
      // =============================================================
      appBar: AppBar(
        title: Text(
          bien.titre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      // =============================================================
      // BODY
      // =============================================================
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // =========================================================
            // IMAGE + BADGES
            // =========================================================
            Stack(
              children: [
                Image.network(
                  bien.imageUrl,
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

                // Badge catégorie
                Positioned(
                  top: 16,
                  right: 16,
                  child: _buildBadge(
                    bien.categorieLabel.toUpperCase(),
                    bien.categorie.toLowerCase() == 'vente'
                        ? Colors.green
                        : Colors.blue,
                  ),
                ),

                // Badge statut
                Positioned(
                  top: 16,
                  left: 16,
                  child: _buildBadge(
                    bien.statutLabel,
                    bien.estDisponible ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),

            // =========================================================
            // CONTENU
            // =========================================================
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Titre
                  Text(
                    bien.titre,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Adresse
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.indigo),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          bien.adresseFormatee,
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Prix
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.green.shade400,
                          Colors.green.shade600,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Prix',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          bien.prixFormate,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // =====================================================
                  // CARACTÉRISTIQUES
                  // =====================================================
                  const Text(
                    'Caractéristiques',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: _caracteristique(
                          Icons.category,
                          'Type',
                          bien.typeLabel,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _caracteristique(
                          Icons.square_foot,
                          'Superficie',
                          bien.superficieFormatee,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _caracteristique(
                          Icons.swap_horiz,
                          'Transaction',
                          bien.categorieLabel,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _caracteristique(
                          Icons.access_time,
                          'Ajouté',
                          _formatDate(bien.createdAt),
                        ),
                      ),
                    ],
                  ),

                  // =====================================================
                  // DESCRIPTION
                  // =====================================================
                  if (bien.description != null &&
                      bien.description!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        bien.description!,
                        style: TextStyle(
                          color: Colors.grey[800],
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // =====================================================
                  // BOUTON CONTACT UNIQUE
                  // =====================================================
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showContactDialog(context),
                      icon: const Icon(Icons.phone),
                      label: const Text(
                        'Contacter le propriétaire',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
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

  // =============================================================
  // WIDGETS UTILITAIRES
  // =============================================================
  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _caracteristique(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.indigo),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date).inDays;
    if (diff == 0) return "Aujourd'hui";
    if (diff == 1) return "Hier";
    if (diff < 7) return "Il y a $diff jours";
    return "${date.day}/${date.month}/${date.year}";
  }

  // =============================================================
  // DIALOG CONTACT
  // =============================================================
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
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}
