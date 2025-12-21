import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  final TextEditingController imageUrlController = TextEditingController();

  //final user=au.currentUser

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
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(labelText: "Titre"),
          ),
          TextField(
            controller: adresseController,
            decoration: const InputDecoration(labelText: "Adresse"),
          ),
          TextField(
            controller: categorieController,
            decoration: const InputDecoration(labelText: "Catégorie"),
          ),
          TextField(
            controller: typeController,
            decoration: const InputDecoration(labelText: "Type"),
          ),
          TextField(
            controller: surfaceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Surface (m²)"),
          ),
          TextField(
            controller: prixController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Prix"),
          ),
          TextField(
            controller: descriptionController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: "Description"),
          ),
          TextField(
            controller: imageUrlController,
            decoration: const InputDecoration(
              labelText: "URL de l'image (optionnel)",
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Annuler"),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  // ✅ Validation minimale
                  if (titleController.text.isEmpty ||
                      adresseController.text.isEmpty ||
                      categorieController.text.isEmpty ||
                      typeController.text.isEmpty ||
                      prixController.text.isEmpty ||
                      surfaceController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Veuillez remplir tous les champs obligatoires"),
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

                  Navigator.pop(
                    context,
                    PropertyModel(
                      id: "0", 
                      proprietaireId: user.uid,
                      titre: titleController.text,
                      adresse: adresseController.text,
                      categorie: categorieController.text,
                      type: typeController.text,
                      statut: "disponible",
                      prix: double.tryParse(prixController.text) ?? 0,
                      surface: int.tryParse(surfaceController.text) ?? 0,
                      description: descriptionController.text.isEmpty
                          ? null
                          : descriptionController.text,
                      imageUrl: imageUrlController.text.isEmpty
                          ? null
                          : imageUrlController.text,
                    ),
                  );
                },
                child: const Text("Ajouter"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}