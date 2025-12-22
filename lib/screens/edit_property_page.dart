import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.property.titre);
    adresseController = TextEditingController(text: widget.property.adresse);
    categorieController =
        TextEditingController(text: widget.property.categorie ?? '');
    typeController = TextEditingController(text: widget.property.type);
    prixController =
        TextEditingController(text: widget.property.prix.toString());
    surfaceController =
        TextEditingController(text: widget.property.surface.toString());
    descriptionController =
        TextEditingController(text: widget.property.description ?? "");
  }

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
            "Modifier la propriété",
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.indigo),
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
                border: Border.all(
                    color: Colors.grey[300]!, width: 2, style: BorderStyle.solid),
              ),
              child: _imageFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(_imageFile!, fit: BoxFit.cover),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        widget.property.imageUrlFormatee,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.add_a_photo,
                                size: 40, color: Colors.indigo),
                            SizedBox(height: 8),
                            Text("Cliquez pour changer la photo",
                                style: TextStyle(color: Colors.indigo)),
                          ],
                        ),
                      ),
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
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                ),
                onPressed: () {
                  Navigator.pop(context, {
                    'model': PropertyModel(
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
                      imageUrl: widget.property.imageUrl,
                    ),
                    'file': _imageFile,
                  });
                },
                child: const Text("Sauvegarder",
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
