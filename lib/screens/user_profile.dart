import 'package:flutter/material.dart';
import '../models/property_model.dart';
import '../widgets/bottom_navbar_widget.dart';
import '../widgets/header_widget.dart';
import '../widgets/user_profile_header.dart';
import '../widgets/search_and_add_bar.dart';
import '../widgets/property_list_view.dart';
import 'home_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/auth_provider.dart';

class UserProfilePage extends ConsumerStatefulWidget {
  const UserProfilePage({Key? key}) : super(key: key);

  @override
  ConsumerState<UserProfilePage> createState() => _UserProfilePageState();
}


class _UserProfilePageState extends ConsumerState<UserProfilePage> {
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();


  String activeTab = 'accueil';
  String selectedType = 'vente';
  String selectedCategory = '';

  List<PropertyModel> _properties = [
    PropertyModel(
      id: '1',
      proprietaireId: 'user1',
      titre: 'Appartement moderne',
      adresse: 'Dakar, Plateau',
      prix: 150000,
      type: 'Appartement',
      surface: 70,
      imageUrl: 'https://via.placeholder.com/150',
    ),
    PropertyModel(
        id: '2',
        proprietaireId: 'user1',
        titre: 'Maison familiale',
        adresse: 'Dakar, Mermoz',
        prix: 250000,
        type: 'Maison',
        surface: 120,
        imageUrl: 'assets/images/studio10.jpg',
    ),
    PropertyModel(
        id: '3',
        proprietaireId: 'user1',
        titre: 'Studio cosy',
        adresse: 'Dakar, Almadies',
        prix: 90000,
        type: 'Studio',
        surface: 35,
        imageUrl: 'assets/images/studio10.jpg' ,
    ),
  ];

  List<PropertyModel> _filteredProperties = [];

  @override
  void initState() {
    super.initState();
    _filteredProperties = _properties;
  }

  void _filterProperties(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredProperties = _properties;
      } else {
        _filteredProperties = _properties
            .where((p) =>
        p.titre.toLowerCase().contains(query.toLowerCase()) ||
            p.adresse.toLowerCase().contains(query.toLowerCase()) ||
            p.type.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _addProperty() {
    setState(() {
      final newProperty = PropertyModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        proprietaireId: 'user1',
        titre: "Nouvelle propriété",
        adresse: "Adresse inconnue",
        prix: 100000,
        type: "Appartement",
        surface: 50,
        imageUrl: null,
      );
      _properties.add(newProperty);
      _filteredProperties = _properties;
    });
  }

  void _editProperty(PropertyModel property) {
    // Exemple simple
    setState(() {
      final index = _properties.indexWhere((p) => p.id == property.id);
      if (index != -1) {
        _properties[index] = PropertyModel(
          id: property.id,
          proprietaireId: property.proprietaireId,
          titre: "${property.titre} (modifié)",
          adresse: property.adresse,
          prix: property.prix,
          type: property.type,
          surface: property.surface,
          imageUrl: property.imageUrl,
        );
      }
      _filteredProperties = _properties;
    });
  }

  void _deleteProperty(PropertyModel property) {
    setState(() {
      _properties.removeWhere((p) => p.id == property.id);
      _filteredProperties = _properties;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final roleAsync = ref.watch(userRoleStreamProvider);
    final userRole = roleAsync.asData?.value ?? UserRole.unknown;
    final isProprietaire = userRole == UserRole.proprietaire;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const HeaderWidget(),
            const SizedBox(height: 10),
            Expanded(
              child: Column(
                children: [
                  UserProfileHeader(
                    userName: user?.displayName ?? 'Utilisateur',
                    userEmail: user?.email ?? '',
                    propertiesCount: isProprietaire ? _properties.length : 0,
                  ),
                  if (isProprietaire) ...[
                    SearchAndAddBar(
                      searchController: _searchController,
                      onSearchChanged: _filterProperties,
                      onAddPressed: _addProperty,
                    ),
                    Expanded(
                      child: PropertyListView(
                        properties: _filteredProperties,
                        onEdit: _editProperty,
                        onDelete: _deleteProperty,
                      ),
                    ),
                  ] else
                    const Expanded(
                      child: Center(
                        child: Text(
                          "Vous n'avez pas de propriétés à gérer.\nContactez un administrateur pour devenir propriétaire.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      // Appel du widget bottom_navbar_widget
      bottomNavigationBar: BottomNavbarWidget(
        activeTab: 'profil',
        searchFocusNode: _searchFocusNode,
      ),
    );


  }
  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }
}

