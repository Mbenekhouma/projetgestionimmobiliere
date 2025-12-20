// ============================================================================
// FICHIER : lib/screens/user_profile_page.dart (VERSION CORRIGÉE)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/property_model.dart';
import '../services/property_service.dart';
import '../widgets/bottom_navbar_widget.dart';
import '../widgets/user_profile_header.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/property_list_view.dart';
import 'add_property_page.dart';
import 'edit_property_page.dart';

// ============================================================================
// ✅ CONVERSION : StatefulWidget → ConsumerStatefulWidget
// ============================================================================
class UserProfilePage extends ConsumerStatefulWidget {
  const UserProfilePage({Key? key}) : super(key: key);

  @override
  ConsumerState<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends ConsumerState<UserProfilePage> {
  // ==========================================================================
  // VARIABLES D'ÉTAT
  // ==========================================================================
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();
  final PropertyService _propertyService = PropertyService();

  List<PropertyModel> _properties = [];
  List<PropertyModel> _filteredProperties = [];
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
  // MÉTHODE : Charger les propriétés depuis l'API
  // ==========================================================================
  Future<void> _loadProperties() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final properties = await _propertyService.getProperties();

      if (mounted) {
        setState(() {
          _properties = properties;
          _filteredProperties = List.from(_properties);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Erreur chargement propriétés : $e');

      if (mounted) {
        setState(() {
          _errorMessage = 'Erreur de chargement des biens';
          _isLoading = false;
        });
      }
    }
  }

  // ==========================================================================
  // MÉTHODE : Filtrer les propriétés - ✅ CORRIGÉE
  // ==========================================================================
  void _filterProperties(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredProperties = List.from(_properties);
      } else {
        _filteredProperties = _properties.where((p) {
          final queryLower = query.toLowerCase();
          return p.titre.toLowerCase().contains(queryLower) ||
              (p.adresse?.toLowerCase().contains(queryLower) ?? false) ||
              p.type.toLowerCase().contains(queryLower) ||
              p.categorie.toLowerCase().contains(queryLower);
        }).toList();
      }
    });
  }

  // ==========================================================================
  // MÉTHODE : Ajouter une propriété - ✅ CORRIGÉE
  // ==========================================================================
  void _addProperty() async {
    final newProperty = await Navigator.push<PropertyModel>(
      context,
      MaterialPageRoute(
        builder: (context) => AddPropertyScreen(
          existingProperties: _properties,
        ),
      ),
    );

    if (newProperty != null) {
      // Recharger les propriétés depuis l'API pour avoir les données à jour
      await _loadProperties();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bien "${newProperty.titre}" ajouté avec succès'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  // ==========================================================================
  // MÉTHODE : Modifier une propriété - ✅ CORRIGÉE
  // ==========================================================================
  void _editProperty(PropertyModel property) async {
    final updatedProperty = await Navigator.push<PropertyModel>(
      context,
      MaterialPageRoute(
        builder: (context) => EditPropertyPage(property: property),
      ),
    );

    if (updatedProperty != null) {
      setState(() => _isLoading = true);

      try {
        // Appeler l'API pour mettre à jour
        final success = await _propertyService.updateProperty(
          id: updatedProperty.id,
          titre: updatedProperty.titre,
          description: updatedProperty.description,
          categorie: updatedProperty.categorie,
          type: updatedProperty.type,
          prix: updatedProperty.prix,
          adresse: updatedProperty.adresse,
          superficie: updatedProperty.superficie,
          statut: updatedProperty.statut,
        );

        if (success) {
          // Recharger les propriétés depuis l'API
          await _loadProperties();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Bien "${updatedProperty.titre}" modifié'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        } else {
          if (mounted) {
            setState(() => _isLoading = false);
            _showErrorSnackBar('Erreur lors de la modification');
          }
        }
      } catch (e) {
        print('❌ Erreur modification : $e');
        if (mounted) {
          setState(() => _isLoading = false);
          _showErrorSnackBar('Erreur : ${e.toString()}');
        }
      }
    }
  }

  // ==========================================================================
  // MÉTHODE : Supprimer une propriété - ✅ CORRIGÉE
  // ==========================================================================
  void _deleteProperty(PropertyModel property) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Text(
            'Voulez-vous vraiment supprimer "${property.titre}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Fermer le dialog
                setState(() => _isLoading = true);

                try {
                  // Appeler l'API pour supprimer
                  final success = await _propertyService.deleteProperty(property.id);

                  if (success) {
                    // Recharger les propriétés depuis l'API
                    await _loadProperties();

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Bien "${property.titre}" supprimé'),
                          backgroundColor: Colors.green,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  } else {
                    if (mounted) {
                      setState(() => _isLoading = false);
                      _showErrorSnackBar('Erreur lors de la suppression');
                    }
                  }
                } catch (e) {
                  print('❌ Erreur suppression : $e');
                  if (mounted) {
                    setState(() => _isLoading = false);
                    _showErrorSnackBar('Erreur : ${e.toString()}');
                  }
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================================
  // MÉTHODE : Afficher un message d'erreur
  // ==========================================================================
  void _showErrorSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ==========================================================================
  // BUILD : Interface utilisateur
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProperties,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // En-tête du profil utilisateur
          UserProfileHeader(
            userName: 'Jean Dupont',
            userEmail: 'jean@hotmail.com',
            propertiesCount: _properties.length,
          ),

          // Barre de recherche
          SearchBarWidget(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: _filterProperties,
          ),

          // Contenu principal
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),

      // Bouton flottant pour ajouter un bien
      floatingActionButton: _isLoading
          ? null
          : FloatingActionButton.extended(
        onPressed: _addProperty,
        icon: const Icon(Icons.add_home),
        label: const Text(
          'Ajouter un bien',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.green,
        elevation: 6,
        tooltip: 'Ajouter un nouveau bien',
      ),

      // Barre de navigation inférieure
      bottomNavigationBar: BottomNavbarWidget(
        activeTab: 'profil',
        searchFocusNode: _searchFocusNode,
      ),
    );
  }

  // ==========================================================================
  // MÉTHODE : Construire le contenu selon l'état - ✅ NOUVEAU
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
    if (_filteredProperties.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.home_work_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isEmpty
                  ? 'Aucun bien disponible'
                  : 'Aucun bien trouvé',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isEmpty
                  ? 'Ajoutez votre premier bien'
                  : 'Essayez une autre recherche',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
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
      child: PropertyListView(
        properties: _filteredProperties,
        onEdit: _editProperty,
        onDelete: _deleteProperty,
      ),
    );
  }

  // ==========================================================================
  // LIBÉRATION DES RESSOURCES
  // ==========================================================================
  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }
}

// ============================================================================
// 📝 RÉSUMÉ DES CORRECTIONS
// ============================================================================
//
// ✅ CHANGEMENTS PRINCIPAUX :
// ---------------------------
//
// 1. Conversion StatefulWidget → ConsumerStatefulWidget (Riverpod)
//
// 2. Remplacement des données statiques par appels API :
//    - _loadProperties() : Charge depuis l'API
//    - _addProperty() : Recharge après ajout
//    - _editProperty() : Appelle updateProperty() puis recharge
//    - _deleteProperty() : Appelle deleteProperty() puis recharge
//
// 3. Gestion des états :
//    - _isLoading : Affiche un loader pendant les opérations
//    - _errorMessage : Affiche les erreurs
//    - _buildContent() : Gère tous les états (loading, error, empty, data)
//
// 4. Correction du PropertyModel :
//    - type/categorie : Ordre inversé conforme à la BDD
//    - Gestion du null pour adresse
//    - Suppression de nombre_chambres
//
// 5. Filtrage :
//    - Gère les valeurs null (adresse)
//    - Recherche sur type ET categorie
//
// 6. UI améliorée :
//    - RefreshIndicator pour pull-to-refresh
//    - Bouton refresh dans l'AppBar
//    - Messages de succès/erreur
//    - Loader pendant les opérations
//
// 7. Sécurité :
//    - Vérification mounted avant setState
//    - Try-catch sur toutes les opérations API
//    - Gestion des erreurs avec messages utilisateur
//
// ============================================================================