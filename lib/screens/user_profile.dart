import 'package:flutter/material.dart';
import '../models/property_model.dart';
import '../services/property_service.dart';
import '../widgets/bottom_navbar_widget.dart';
import '../widgets/user_profile_header.dart';
import '../widgets/property_list_view.dart';
import 'add_property_page.dart';
import 'edit_property_page.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({Key? key}) : super(key: key);

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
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
      // ⚠️ ID utilisateur fixé à 3 pour l’instant
      final properties = await PropertyService.getPropertiesByUser();

      setState(() {
        _properties = properties;
        _filteredProperties = properties;
      });
    } catch (e) {
      debugPrint("Erreur chargement propriétés : $e");
    } finally {
      setState(() => _isLoading = false);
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
              p.categorie.toLowerCase().contains(query.toLowerCase()) ||
              p.adresse.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  // ================= ADD =================
  Future<void> _openAddPropertyPopup() async {
    final PropertyModel? newProperty =
    await showModalBottomSheet<PropertyModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddPropertyPage(),
    );

    if (newProperty != null) {
      try {
        await PropertyService.addProperty(newProperty);
        await _fetchProperties();
      } catch (e) {
        debugPrint("Erreur ajout propriété : $e");
      }
    }
  }

  // ================= EDIT =================
  Future<void> _editProperty(PropertyModel property) async {
    final PropertyModel? updatedProperty =
    await showModalBottomSheet<PropertyModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditPropertyPage(property: property),
    );

    if (updatedProperty != null) {
      try {
        await PropertyService.updateProperty(updatedProperty);
        await _fetchProperties();
      } catch (e) {
        debugPrint("Erreur modification propriété : $e");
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
    return Scaffold(
      appBar: AppBar(title: const Text('Mon Profil')),

      body: Column(
        children: [
          UserProfileHeader(
            userName: 'Jean Dupont',
            userEmail: 'jean@hotmail.com',
            propertiesCount: _properties.length,
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _filterProperties,
              decoration: InputDecoration(
                hintText: 'Rechercher un bien...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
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

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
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
