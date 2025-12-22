import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/property_model.dart';
import '../services/property_service.dart';
import '../widgets/bottom_navbar_widget.dart';
import '../widgets/user_profile_header.dart';
import '../widgets/header_widget.dart'; // Added import
import '../widgets/property_list_view.dart';
import 'add_property_page.dart';
import 'edit_property_page.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class UserProfilePage extends ConsumerStatefulWidget {
  const UserProfilePage({Key? key}) : super(key: key);

  @override
  ConsumerState<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends ConsumerState<UserProfilePage> {
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  List<PropertyModel> _properties = [];
  List<PropertyModel> _filteredProperties = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchProperties();
  }

  // ================= FETCH =================
  Future<void> _fetchProperties() async {
    setState(() => _isLoading = true);

    try {
      // Récupère les propriétés de l'utilisateur connecté via le service mis à jour
      final user = FirebaseAuth.instance.currentUser;
      final properties = await PropertyService.getPropertiesByUser(user);


        setState(() {
          _properties = properties;
          _filteredProperties = properties;
        });

    } catch (e) {
      debugPrint("Erreur chargement propriétés : $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }


  // ================= FILTER =================
  void _filterProperties(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredProperties = _properties;
      } else {
        _filteredProperties = _properties.where((p) {
          return p.titre.toLowerCase().contains(query.toLowerCase()) ||
              p.type.toLowerCase().contains(query.toLowerCase()) ||
              p.categorie!.toLowerCase().contains(query.toLowerCase()) ||
              p.adresse.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  // ================= ADD =================
  Future<void> _openAddPropertyPopup() async {
    final dynamic result =
    await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddPropertyPage(),
    );

    if (result != null && result is Map) {
      final PropertyModel model = result['model'];
      final File? file = result['file'];

      if (file == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Une photo est obligatoire")),
        );
        return;
      }

      setState(() => _isLoading = true);
      try {
        final service = PropertyService();
        await service.createProperty(
          titre: model.titre,
          description: model.description ?? '',
          categorie: model.categorie ?? 'location',
          type: model.type,
          adresse: model.adresse,
          prix: model.prix,
          superficie: model.surface.toDouble(),
          imageFile: file,
        );
        await _fetchProperties();
      } catch (e) {
        debugPrint("Erreur ajout propriété : $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur lors de l'ajout : $e")),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  // ================= EDIT =================
  Future<void> _editProperty(PropertyModel property) async {
    final dynamic result = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditPropertyPage(property: property),
    );

    if (result != null && result is Map) {
      try {
        final PropertyModel model = result['model'];
        final File? file = result['file'];

        setState(() => _isLoading = true);
        final service = PropertyService();
        await service.updateProperty(model, imageFile: file);
        await _fetchProperties();
      } catch (e) {
        debugPrint("Erreur modification propriété : $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur lors de la modification : $e")),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  // ================= DELETE =================
  Future<void> _deleteProperty(PropertyModel property) async {
    try {
      await PropertyService.deleteProperty(property.id);
      await _fetchProperties();
    } catch (e) {
      debugPrint("Erreur suppression propriété : $e");
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateChangesProvider);
    final user = authState.value;

    // Récupérer les données Firestore (nom complet, etc)
    final userDataAsync = ref.watch(userDataStreamProvider);
    final userData = userDataAsync.value;

    // Logique d'affichage du nom :
    // 1. Nom dans Firestore (si dispo)
    // 2. Nom dans FirebaseAuth
    // 3. Fallback "Utilisateur"
    String displayName = 'Utilisateur';

    if (userData != null &&
        userData['prenom'] != null &&
        userData['nom'] != null &&
        userData['prenom'].toString().isNotEmpty &&
        userData['nom'].toString().isNotEmpty) {
      displayName = '${userData['prenom']} ${userData['nom']}';
    }
    else if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      displayName = user!.displayName!;
    }




    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF), // Harmonized background
      // appBar: Removed to use HeaderWidget
      body: SafeArea(
        child: Column(
          children: [
            const HeaderWidget(), // Consistent Header
            
            UserProfileHeader(
              userName: displayName,
              userEmail: user?.email ?? 'Email inconnu',
              propertiesCount: _properties.length,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: _filterProperties,
                decoration: InputDecoration(
                  hintText: 'Rechercher un bien...',
                  prefixIcon: const Icon(Icons.search, color: Colors.indigo), // Harmonized icon
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : PropertyListView(
                properties: _filteredProperties,
                onEdit: _editProperty,
                onDelete: _deleteProperty,
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo, // Harmonized color
        child: const Icon(Icons.add, color: Colors.white,),
        onPressed: _openAddPropertyPopup,
      ),

      bottomNavigationBar: BottomNavbarWidget(
        activeTab: 'profil',
        searchFocusNode: _searchFocusNode,
      ),
    );
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }
}