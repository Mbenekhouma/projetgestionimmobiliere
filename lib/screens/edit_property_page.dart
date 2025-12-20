import 'package:flutter/material.dart';
import '../models/property_model.dart';

class EditPropertyPage extends StatefulWidget {
  final PropertyModel property;

  const EditPropertyPage({Key? key, required this.property}) : super(key: key);

  @override
  State<EditPropertyPage> createState() => _EditPropertyPageState();
}

class _EditPropertyPageState extends State<EditPropertyPage> {
  late TextEditingController titreController;
  late TextEditingController descriptionController;
  late TextEditingController adresseController;
  late TextEditingController prixController;
  late TextEditingController superficieController;

  // ✅ CHANGÉ : ordre inversé
  late String selectedCategorie; // vente ou location
  late String selectedType; // maison, studio ou appartement
  late String selectedStatut;

  @override
  void initState() {
    super.initState();

    titreController = TextEditingController(text: widget.property.titre);
    descriptionController = TextEditingController(text: widget.property.description ?? '');
    adresseController = TextEditingController(text: widget.property.adresse ?? '');
    prixController = TextEditingController(text: widget.property.prix.toString());

    // ✅ CORRIGÉ : gère la superficie null
    superficieController = TextEditingController(
      text: widget.property.superficie?.toString() ?? '',
    );

    // ✅ CHANGÉ : ordre inversé
    selectedCategorie = widget.property.categorie;
    selectedType = widget.property.type;
    selectedStatut = widget.property.statut;
  }

  @override
  void dispose() {
    titreController.dispose();
    descriptionController.dispose();
    adresseController.dispose();
    prixController.dispose();
    superficieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier le bien"),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titreController,
              decoration: const InputDecoration(
                labelText: "Titre *",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),

            const SizedBox(height: 16),

            TextField(
              controller: adresseController,
              decoration: const InputDecoration(
                labelText: "Adresse",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: prixController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Prix (FCFA) *",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: superficieController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Superficie (m²)",
                border: OutlineInputBorder(),
                hintText: "Optionnel",
              ),
            ),

            const SizedBox(height: 16),

            // ✅ CHANGÉ : Catégorie en premier (vente/location)
            DropdownButtonFormField<String>(
              value: selectedCategorie,
              decoration: const InputDecoration(
                labelText: "Catégorie *",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'vente', child: Text('Vente')),
                DropdownMenuItem(value: 'location', child: Text('Location')),
              ],
              onChanged: (value) => setState(() => selectedCategorie = value!),
            ),

            const SizedBox(height: 16),

            // ✅ CHANGÉ : Type en second (maison/studio/appartement)
            DropdownButtonFormField<String>(
              value: selectedType,
              decoration: const InputDecoration(
                labelText: "Type *",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'maison', child: Text('Maison')),
                DropdownMenuItem(value: 'studio', child: Text('Studio')),
                DropdownMenuItem(value: 'appartement', child: Text('Appartement')),
              ],
              onChanged: (value) => setState(() => selectedType = value!),
            ),

            const SizedBox(height: 16),

            // ✅ CHANGÉ : Statut mis à jour (disponible/indisponible)
            DropdownButtonFormField<String>(
              value: selectedStatut,
              decoration: const InputDecoration(
                labelText: "Statut *",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'disponible',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 20),
                      SizedBox(width: 8),
                      Text('Disponible'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'indisponible',
                  child: Row(
                    children: [
                      Icon(Icons.cancel, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Indisponible'),
                    ],
                  ),
                ),
              ],
              onChanged: (value) => setState(() => selectedStatut = value!),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Validation basique
                  if (titreController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Le titre est requis'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  if (prixController.text.trim().isEmpty ||
                      double.tryParse(prixController.text) == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Le prix est invalide'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // ✅ CORRIGÉ : Construction du PropertyModel mis à jour
                  Navigator.pop(
                    context,
                    PropertyModel(
                      id: widget.property.id,
                      proprietaireId: widget.property.proprietaireId,
                      titre: titreController.text.trim(),
                      categorie: selectedCategorie, // vente ou location
                      type: selectedType, // maison, studio ou appartement
                      statut: selectedStatut,
                      prix: double.parse(prixController.text.trim()),
                      adresse: adresseController.text.trim().isEmpty
                          ? null
                          : adresseController.text.trim(),
                      superficie: superficieController.text.trim().isEmpty
                          ? null
                          : double.tryParse(superficieController.text.trim()),
                      description: descriptionController.text.trim().isEmpty
                          ? null
                          : descriptionController.text.trim(),
                      imageurl: widget.property.imageurl, // inchangé
                      createdAt: widget.property.createdAt,
                      updatedAt: DateTime.now(), // ✅ Mise à jour du timestamp
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Sauvegarder",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}