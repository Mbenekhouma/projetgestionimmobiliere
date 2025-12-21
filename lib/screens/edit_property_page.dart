import 'package:flutter/material.dart';
import '../models/property_model.dart';

class EditPropertyPage extends StatefulWidget {
  final PropertyModel property;

  const EditPropertyPage({
    Key? key,
    required this.property,
  }) : super(key: key);

  @override
  State<EditPropertyPage> createState() => _EditPropertyPageState();
}

class _EditPropertyPageState extends State<EditPropertyPage> {
  late TextEditingController titleController;
  late TextEditingController adresseController;
  late TextEditingController categorieController;
  late TextEditingController typeController;
  late TextEditingController prixController;
  late TextEditingController surfaceController;
  late TextEditingController descriptionController;
  late TextEditingController imageUrlController;

  @override
  void initState() {
    super.initState();

    titleController =
        TextEditingController(text: widget.property.titre);
    adresseController =
        TextEditingController(text: widget.property.adresse);
    categorieController =
        TextEditingController(text: widget.property.categorie);
    typeController =
        TextEditingController(text: widget.property.type);
    prixController =
        TextEditingController(text: widget.property.prix.toString());
    surfaceController =
        TextEditingController(text: widget.property.surface.toString());
    descriptionController =
        TextEditingController(text: widget.property.description ?? "");
    imageUrlController =
        TextEditingController(text: widget.property.imageUrl ?? "");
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
            decoration:
            const InputDecoration(labelText: "URL de l'image"),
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
                  Navigator.pop(
                    context,
                    PropertyModel(
                      id: widget.property.id,
                      proprietaireId: widget.property.proprietaireId,
                      titre: titleController.text,
                      adresse: adresseController.text,
                      categorie: categorieController.text,
                      type: typeController.text,
                      statut: widget.property.statut,
                      prix: double.tryParse(prixController.text) ??
                          widget.property.prix,
                      surface: int.tryParse(surfaceController.text) ??
                          widget.property.surface,
                      description: descriptionController.text.isEmpty
                          ? null
                          : descriptionController.text,
                      imageUrl: imageUrlController.text.isEmpty
                          ? null
                          : imageUrlController.text,
                    ),
                  );
                },
                child: const Text("Sauvegarder"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
