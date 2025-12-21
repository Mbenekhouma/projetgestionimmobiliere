import 'package:flutter/material.dart';

/// Widget pour sélectionner la catégorie (Vente / Location)
///
/// ✅ CHANGEMENTS :
/// - selectedType → selectedCategorie (sémantiquement)
/// - Mais garde le nom "selectedType" pour compatibilité avec le code existant
/// - Les valeurs sont 'vente' et 'location' (catégories dans la BDD)
class TypeButtonsWidget extends StatelessWidget {
  final String selectedType; // Représente la catégorie (vente/location)
  final Function(String) onChange;

  const TypeButtonsWidget({
    super.key,
    required this.selectedType,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: _buildButton(
              context,
              'vente',
              Icons.sell,
              'Vente',
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildButton(
              context,
              'location',
              Icons.home_work,
              'Location',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
      BuildContext context,
      String categorie,
      IconData icon,
      String label,
      ) {
    final isSelected = selectedType == categorie;

    return SizedBox(
      height: 50, // ✅ Légèrement plus grand pour meilleur confort tactile
      child: ElevatedButton.icon(
        onPressed: () {
          print('📂 [TypeButtons] Catégorie sélectionnée: $categorie');
          onChange(categorie);
        },
        icon: Icon(
          icon,
          color: isSelected ? Colors.white : Colors.indigo,
          size: 22,
        ),
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.indigo,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.indigo : Colors.white,
          elevation: isSelected ? 4 : 0,
          shadowColor: Colors.black26,
          side: BorderSide(
            color: Colors.indigo.shade300,
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          // ✅ Ajout de padding pour meilleur espacement
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }
}