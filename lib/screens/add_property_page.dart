import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../models/property_model.dart';

class AddPropertyPage extends StatefulWidget {
  const AddPropertyPage({Key? key}) : super(key: key);

  @override
  State<AddPropertyPage> createState() => _AddPropertyPageState();
}

class _AddPropertyPageState extends State<AddPropertyPage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController adresseController = TextEditingController();
  final TextEditingController categorieController = TextEditingController();
  final TextEditingController typeController = TextEditingController();
  final TextEditingController prixController = TextEditingController();
  final TextEditingController surfaceController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Ajouter une propriété",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          
          // Image Selection & Preview
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!, width: 2, style: BorderStyle.solid),
              ),
              child: _imageFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(_imageFile!, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.add_a_photo, size: 40, color: Colors.indigo),
                        SizedBox(height: 8),
                        Text("Cliquez pour ajouter une photo", style: TextStyle(color: Colors.indigo)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: titleController,
            decoration: const InputDecoration(labelText: "Titre"),
          ),
          TextField(
            controller: adresseController,
            decoration: const InputDecoration(labelText: "Adresse"),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: categorieController,
                  decoration: const InputDecoration(labelText: "Catégorie (vente/location)", hintText: "vente"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: typeController,
                  decoration: const InputDecoration(labelText: "Type (maison/studio...)", hintText: "maison"),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: surfaceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Surface (m²)"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: prixController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Prix (FCFA)"),
                ),
              ),
            ],
          ),
          TextField(
            controller: descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: "Description"),
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Annuler"),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  if (titleController.text.isEmpty ||
                      adresseController.text.isEmpty ||
                      categorieController.text.isEmpty ||
                      typeController.text.isEmpty ||
                      prixController.text.isEmpty ||
                      surfaceController.text.isEmpty ||
                      _imageFile == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Veuillez remplir tous les champs et ajouter une photo"),
                      ),
                    );
                    return;
                  }

                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Vous devez être connecté")),
                    );
                    return;
                  }

                  // On retourne un Map contenant le modèle ET le fichier image
                  Navigator.pop(context, {
                    'model': PropertyModel(
                      id: "0", 
                      proprietaireId: user.uid,
                      titre: titleController.text,
                      adresse: adresseController.text,
                      categorie: categorieController.text.toLowerCase(),
                      type: typeController.text.toLowerCase(),
                      statut: "disponible",
                      prix: double.tryParse(prixController.text) ?? 0,
                      surface: int.tryParse(surfaceController.text) ?? 0,
                      description: descriptionController.text.isEmpty ? null : descriptionController.text,
                      imageUrl: null, // Sera défini par le backend
                    ),
                    'file': _imageFile,
                  });
                },
                child: const Text("Ajouter", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}