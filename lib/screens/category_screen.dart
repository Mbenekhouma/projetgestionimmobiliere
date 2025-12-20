// ============================================================================
// FICHIER : lib/screens/category_screen.dart (VERSION CORRIGÉE)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/property_model.dart';
import '../services/property_service.dart';
import '../widgets/bottom_navbar_widget.dart';
import '../widgets/header_widget.dart';

// ============================================================================
// ✅ CONVERSION : StatefulWidget → ConsumerStatefulWidget
// ============================================================================
class CategoryScreen extends ConsumerStatefulWidget {
  final String type; // ✅ CHANGÉ : category → type (maison/studio/appartement)

  const CategoryScreen({
    super.key,
    required this.type,
  });

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  // ==========================================================================
  // VARIABLES D'ÉTAT
  // ==========================================================================
  final PropertyService _propertyService = PropertyService();

  List<PropertyModel> _properties = [];
  bool _isLoading = true;
  String? _errorMessage;

  // ==========================================================================
  // INITIALISATION - ✅ Chargement depuis l'API
  // ==========================================================================
  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  // ==========================================================================
  // MÉTHODE : Charger les propriétés filtrées par type
  // ==========================================================================
  Future<void> _loadProperties() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Charger les propriétés filtrées par type (maison/studio/appartement)
      final properties = await _propertyService.getPropertiesByType(widget.type);

      if (mounted) {
        setState(() {
          _properties = properties;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Erreur chargement propriétés par type : $e');

      if (mounted) {
        setState(() {
          _errorMessage = 'Erreur de chargement des biens';
          _isLoading = false;
        });
      }
    }
  }

  // ==========================================================================
  // MÉTHODE : Obtenir l'icône selon le type
  // ==========================================================================
  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'maison':
        return Icons.home;
      case 'studio':
        return Icons.meeting_room;
      case 'appartement':
        return Icons.apartment;
      default:
        return Icons.home_work;
    }
  }

  // ==========================================================================
  // MÉTHODE : Obtenir le titre formaté
  // ==========================================================================
  String _getFormattedTitle(String type) {
    final typeCapitalized = type[0].toUpperCase() + type.substring(1);
    return '${typeCapitalized}s'; // Maisons, Studios, Appartements
  }

  // ==========================================================================
  // BUILD : Interface utilisateur
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      body: SafeArea(
        child: Column(
          children: [
            // En-tête
            const HeaderWidget(),

            // Bannière de catégorie
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.indigo, Color(0xFF6C63FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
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
                      _getTypeIcon(widget.type),
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    _getFormattedTitle(widget.type),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  // Nombre de résultats
                  if (!_isLoading && _errorMessage == null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_properties.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Contenu principal
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),

      bottomNavigationBar: const BottomNavbarWidget(
        activeTab: 'category',
      ),
    );
  }

  // ==========================================================================
  // MÉTHODE : Construire le contenu selon l'état
  // ==========================================================================
  Widget _buildContent() {
    // État : Chargement
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.indigo),
            SizedBox(height: 16),
            Text(
              'Chargement...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    // État : Erreur
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadProperties,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
              ),
            ),
          ],
        ),
      );
    }

    // État : Liste vide
    if (_properties.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getTypeIcon(widget.type),
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun ${widget.type} trouvé',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Il n\'y a pas de ${widget.type}s disponibles pour le moment',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => context.goNamed('home'),
              icon: const Icon(Icons.home),
              label: const Text('Retour à l\'accueil'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
              ),
            ),
          ],
        ),
      );
    }

    // État : Liste avec données
    return RefreshIndicator(
      onRefresh: _loadProperties,
      color: Colors.indigo,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _properties.length,
        itemBuilder: (context, index) {
          final bien = _properties[index];
          return _buildPropertyCard(bien);
        },
      ),
    );
  }

  // ==========================================================================
  // MÉTHODE : Construire une carte de propriété - ✅ CORRIGÉE
  // ==========================================================================
  Widget _buildPropertyCard(PropertyModel bien) {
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
          // ====================================================================
          // IMAGE DU BIEN
          // ====================================================================
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Image.network(
                  bien.imageUrl,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 180,
                      color: Colors.grey[200],
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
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
              // Badge de catégorie (VENTE/LOCATION)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: bien.categorie.toLowerCase() == 'vente'
                        ? Colors.green
                        : Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    bien.categorieLabel.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              // Badge de type (en bas à gauche)
              Positioned(
                bottom: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getTypeIcon(bien.type),
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        bien.typeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ====================================================================
          // INFORMATIONS DU BIEN
          // ====================================================================
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre
                Text(
                  bien.titre,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Adresse
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: Colors.indigo,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        bien.adresseFormatee,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Caractéristiques
                Row(
                  children: [
                    const Icon(
                      Icons.square_foot,
                      size: 18,
                      color: Color(0xFF6C63FF),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      bien.superficieFormatee,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      bien.estDisponible ? Icons.check_circle : Icons.cancel,
                      size: 18,
                      color: bien.estDisponible ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      bien.statutLabel,
                      style: TextStyle(
                        fontSize: 14,
                        color: bien.estDisponible
                            ? Colors.green[700]
                            : Colors.red[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Prix et bouton
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      bien.prixFormate,
                      style: const TextStyle(
                        fontSize: 18,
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
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'Détails',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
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
  }
}

// ============================================================================
// 📝 RÉSUMÉ DES CORRECTIONS
// ============================================================================
//
// ✅ CHANGEMENTS PRINCIPAUX :
// ---------------------------
//
// 1. Paramètre renommé :
//    - final String category → final String type
//    - Pour correspondre au router_provider
//
// 2. Conversion en ConsumerStatefulWidget (Riverpod)
//
// 3. Remplacement des données statiques par appels API :
//    - _loadProperties() : Charge depuis l'API avec filtre par type
//    - Utilise PropertyService.getPropertiesByType()
//
// 4. Gestion des états :
//    - Loading, Error, Empty, Data
//    - RefreshIndicator pour pull-to-refresh
//
// 5. Affichage des données PropertyModel :
//    - bien.imageUrl (avec loadingBuilder)
//    - bien.categorieLabel (VENTE/LOCATION)
//    - bien.typeLabel (Maison/Studio/Appartement)
//    - bien.adresseFormatee (gère le null)
//    - bien.superficieFormatee (gère le null)
//    - bien.statutLabel (Disponible/Indisponible)
//    - bien.prixFormate (avec FCFA)
//
// 6. Suppression de nombreChambres :
//    - N'existe plus dans la nouvelle structure
//
// 7. Badges améliorés :
//    - Badge VENTE/LOCATION en haut à droite
//    - Badge Type en bas à gauche de l'image
//
// 8. Navigation corrigée :
//    - Passe PropertyModel (pas Map) à BienScreen
//
// 9. Compteur de résultats dans la bannière
//
// ============================================================================