// ============================================================================
// FICHIER : lib/screens/add_property_screen.dart (VERSION CORRIGÉE)
// ============================================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import '../models/property_model.dart';
import '../repositories/property_repository.dart';

class AddPropertyScreen extends StatefulWidget {
  final List<PropertyModel> existingProperties;

  const AddPropertyScreen({
    Key? key,
    required this.existingProperties,
  }) : super(key: key);

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  // ==========================================================================
  // VARIABLES D'ÉTAT
  // ==========================================================================

  final _formKey = GlobalKey<FormState>();
  final _repository = PropertyRepository();

  // Contrôleurs de texte
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _prixController = TextEditingController();
  final TextEditingController _superficieController = TextEditingController();

  // Sélections dropdown - ✅ CORRIGÉ : ordre inversé
  String _categorie = 'vente'; // vente ou location
  String _type = 'maison'; // maison, studio ou appartement
  String _statut = 'disponible'; // disponible ou indisponible

  // Image sélectionnée
  XFile? _imageFile;

  // État de chargement
  bool _isLoading = false;

  // Image picker
  final ImagePicker _picker = ImagePicker();

  // ==========================================================================
  // MÉTHODE : Sélection d'une image depuis la galerie
  // ==========================================================================
  Future<void> _pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (picked != null) {
        setState(() => _imageFile = picked);
        print('📷 Image sélectionnée : ${picked.name}');
      }
    } catch (e) {
      print('❌ Erreur sélection image : $e');
      _showSnackBar('Erreur lors de la sélection de l\'image', isError: true);
    }
  }

  // ==========================================================================
  // MÉTHODE : Vérification des doublons côté client - ✅ CORRIGÉ
  // ==========================================================================
  bool _checkDuplicate() {
    final titre = _titreController.text.trim().toLowerCase();
    final adresse = _adresseController.text.trim().toLowerCase();
    final type = _type.toLowerCase();

    final exists = widget.existingProperties.any((p) =>
    p.titre.toLowerCase() == titre &&
        p.adresse?.toLowerCase() == adresse &&
        p.type.toLowerCase() == type);

    return exists;
  }

  // ==========================================================================
  // MÉTHODE : Soumettre le formulaire - ✅ CORRIGÉE
  // ==========================================================================
  Future<void> _submitProperty() async {
    // -----------------------------------------------------------------------
    // 1. Validation du formulaire
    // -----------------------------------------------------------------------
    if (!_formKey.currentState!.validate()) {
      _showSnackBar('Veuillez remplir tous les champs requis', isError: true);
      return;
    }

    // -----------------------------------------------------------------------
    // 2. Vérification de l'image
    // -----------------------------------------------------------------------
    if (_imageFile == null) {
      _showSnackBar('Veuillez sélectionner une image', isError: true);
      return;
    }

    // -----------------------------------------------------------------------
    // 3. Vérification des doublons
    // -----------------------------------------------------------------------
    if (_checkDuplicate()) {
      _showSnackBar('Ce bien existe déjà !', isError: true);
      return;
    }

    // -----------------------------------------------------------------------
    // 4. Affichage du loader
    // -----------------------------------------------------------------------
    setState(() => _isLoading = true);

    try {
      // -----------------------------------------------------------------------
      // 5. Création de la propriété via API - ✅ CORRIGÉ
      // -----------------------------------------------------------------------
      print('🔷 Envoi de la propriété vers l\'API...');

      final result = await _repository.addProperty(
        imageFile: File(_imageFile!.path),
        titre: _titreController.text.trim(),
        description: _descriptionController.text.trim(),
        categorie: _categorie, // vente ou location
        type: _type, // maison, studio ou appartement
        prix: double.parse(_prixController.text.trim()),
        adresse: _adresseController.text.trim(),
        superficie: _superficieController.text.isNotEmpty
            ? double.parse(_superficieController.text.trim())
            : null, // optionnelle
      );

      // -----------------------------------------------------------------------
      // 6. ✅ CORRECTION : Vérification du résultat et redirection
      // -----------------------------------------------------------------------
      if (result != null) {
        print('✅ Propriété créée avec succès : ID ${result['id']}');

        // ✅ Vérifier que le widget est toujours monté
        if (!mounted) return;

        // ✅ Masquer le loader AVANT la redirection
        setState(() => _isLoading = false);

        // ✅ Message de succès
        _showSnackBar('Bien ajouté avec succès !', isError: false);

        // ✅ Attendre que le message s'affiche
        await Future.delayed(const Duration(milliseconds: 800));

        // ✅ Redirection vers la page d'accueil
        if (mounted) {
          // Option 1 : Avec GoRouter (route nommée)
          context.goNamed('home');

          // Option 2 : Avec GoRouter (chemin direct)
          // context.go('/');

          // Option 3 : Avec Navigator classique
          // Navigator.pushNamedAndRemoveUntil(
          //   context,
          //   '/home',
          //   (route) => false,
          // );

          // Option 4 : Si c'est une modal/dialog
          // Navigator.pop(context, true);
        }
      } else {
        // ❌ Échec de la création
        print('❌ Échec de la création : result est null');

        if (mounted) {
          setState(() => _isLoading = false);
          _showSnackBar('Erreur lors de l\'ajout du bien', isError: true);
        }
      }
    } catch (e) {
      // -----------------------------------------------------------------------
      // 7. Gestion des erreurs
      // -----------------------------------------------------------------------
      print('❌ Erreur lors de la création : $e');

      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar('Erreur : ${e.toString()}', isError: true);
      }
    }
  }

  // ==========================================================================
  // MÉTHODE : Afficher un SnackBar
  // ==========================================================================
  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: Duration(seconds: isError ? 4 : 2),
      ),
    );
  }

  // ==========================================================================
  // MÉTHODE : Libération des ressources
  // ==========================================================================
  @override
  void dispose() {
    _titreController.dispose();
    _descriptionController.dispose();
    _adresseController.dispose();
    _prixController.dispose();
    _superficieController.dispose();
    super.dispose();
  }

  // ==========================================================================
  // BUILD : Interface utilisateur
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un bien'),
        centerTitle: true,
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Ajout en cours...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildImagePicker(),
              const SizedBox(height: 24),
              _buildTextField(
                controller: _titreController,
                label: 'Titre *',
                icon: Icons.title,
                validator: (v) =>
                v?.isEmpty == true ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _descriptionController,
                label: 'Description *',
                icon: Icons.description,
                maxLines: 4,
                validator: (v) =>
                v?.isEmpty == true ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _adresseController,
                label: 'Adresse *',
                icon: Icons.location_on,
                validator: (v) =>
                v?.isEmpty == true ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown(
                      value: _categorie,
                      label: 'Catégorie *',
                      icon: Icons.sell,
                      items: const [
                        DropdownMenuItem(
                            value: 'vente', child: Text('Vente')),
                        DropdownMenuItem(
                            value: 'location', child: Text('Location')),
                      ],
                      onChanged: (v) => setState(() => _categorie = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdown(
                      value: _type,
                      label: 'Type *',
                      icon: Icons.home,
                      items: const [
                        DropdownMenuItem(
                            value: 'maison', child: Text('Maison')),
                        DropdownMenuItem(
                            value: 'studio', child: Text('Studio')),
                        DropdownMenuItem(
                            value: 'appartement',
                            child: Text('Appartement')),
                      ],
                      onChanged: (v) => setState(() => _type = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildDropdown(
                value: _statut,
                label: 'Statut *',
                icon: Icons.info_outline,
                items: const [
                  DropdownMenuItem(
                    value: 'disponible',
                    child: Row(
                      children: [
                        Icon(Icons.check_circle,
                            color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Text('Disponible'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'indisponible',
                    child: Row(
                      children: [
                        Icon(Icons.cancel,
                            color: Colors.red, size: 20),
                        SizedBox(width: 8),
                        Text('Indisponible'),
                      ],
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _statut = v!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _prixController,
                      label: 'Prix (FCFA) *',
                      icon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v?.isEmpty == true) return 'Champ requis';
                        if (double.tryParse(v!) == null)
                          return 'Nombre invalide';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _superficieController,
                      label: 'Superficie (m²)',
                      icon: Icons.square_foot,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v?.isNotEmpty == true &&
                            double.tryParse(v!) == null) {
                          return 'Nombre invalide';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submitProperty,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  'Ajouter le bien',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // WIDGETS HELPER
  // ==========================================================================

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: _imageFile == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate,
                size: 64, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Ajouter une photo',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              'Requis',
              style: TextStyle(color: Colors.red[400], fontSize: 12),
            ),
          ],
        )
            : Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(_imageFile!.path),
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.edit,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
    );
  }

  Widget _buildDropdown({
    required String value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      items: items,
      onChanged: onChanged,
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
// 1. Inversion de `_type` et `_categorie` :
//    - _categorie = 'vente' (vente ou location)
//    - _type = 'maison' (maison, studio ou appartement)
//
// 2. Suppression de `_chambresController` :
//    - Le champ nombre_chambres n'existe plus dans la BDD
//
// 3. Superficie maintenant optionnelle :
//    - Validation modifiée pour accepter valeur vide
//    - Label sans astérisque
//
// 4. Statut mis à jour :
//    - Suppression de 'loue' et 'vendu'
//    - Ajout de 'indisponible'
//
// 5. Ordre des dropdowns ajusté :
//    - Catégorie (vente/location) en premier
//    - Type (maison/studio/appartement) en second
//
// 6. Vérification des doublons corrigée :
//    - Utilise `p.adresse?` car adresse peut être null
//
// ============================================================================