// ============================================================================
// FICHIER : lib/widgets/property_card.dart (VERSION CORRIGÉE)
// ============================================================================

import 'package:flutter/material.dart';
import '../models/property_model.dart';

class PropertyCard extends StatelessWidget {
  final PropertyModel property;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PropertyCard({
    Key? key,
    required this.property,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            const imageWidth = 80.0;
            const spacing = 12.0;
            final textWidth = maxWidth - imageWidth - spacing - 24; // Marge sécurité

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ============================================================
                // IMAGE DU BIEN - ✅ CORRIGÉE
                // ============================================================
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    property.imageUrl,
                    width: imageWidth,
                    height: 80,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: imageWidth,
                        height: 80,
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                                : null,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => Container(
                      width: imageWidth,
                      height: 80,
                      color: Colors.grey[200],
                      child: const Icon(
                        Icons.home,
                        size: 40,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: spacing),

                // ============================================================
                // INFORMATIONS DU BIEN - ✅ CORRIGÉES
                // ============================================================
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ─────────────────────────────────────────────────────
                      // CATÉGORIE + PRIX - ✅ CORRIGÉ
                      // ─────────────────────────────────────────────────────
                      Text(
                        "${property.categorieLabel.toUpperCase()} - ${property.prixFormate}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF6C63FF),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),

                      // ─────────────────────────────────────────────────────
                      // TITRE
                      // ─────────────────────────────────────────────────────
                      Text(
                        property.titre,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),

                      // ─────────────────────────────────────────────────────
                      // ADRESSE - ✅ CORRIGÉ (gère le null)
                      // ─────────────────────────────────────────────────────
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              property.adresseFormatee,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // ─────────────────────────────────────────────────────
                      // CARACTÉRISTIQUES - ✅ CORRIGÉ
                      // ─────────────────────────────────────────────────────
                      Row(
                        children: [
                          // Type (maison/studio/appartement)
                          Icon(
                            _getTypeIcon(property.type),
                            size: 14,
                            color: Colors.grey[700],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            property.typeLabel,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Superficie
                          Icon(
                            Icons.square_foot,
                            size: 14,
                            color: Colors.grey[700],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            property.superficieFormatee,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // ─────────────────────────────────────────────────────
                      // STATUT + BOUTONS - ✅ CORRIGÉ
                      // ─────────────────────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Badge du statut
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: property.estDisponible
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: property.estDisponible
                                    ? Colors.green
                                    : Colors.red,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  property.estDisponible
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  size: 12,
                                  color: property.estDisponible
                                      ? Colors.green
                                      : Colors.red,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  property.statutLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: property.estDisponible
                                        ? Colors.green[700]
                                        : Colors.red[700],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Boutons d'action
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Bouton Modifier
                              InkWell(
                                onTap: onEdit,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Bouton Supprimer
                              InkWell(
                                onTap: onDelete,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ==========================================================================
  // MÉTHODE : Obtenir l'icône selon le type - ✅ NOUVEAU
  // ==========================================================================
  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'maison':
        return Icons.home;
      case 'studio':
        return Icons.apartment;
      case 'appartement':
        return Icons.business;
      default:
        return Icons.home_work;
    }
  }
}

// ============================================================================
// 📝 RÉSUMÉ DES CORRECTIONS
// ============================================================================
//
// ✅ CHANGEMENTS PRINCIPAUX :
// ---------------------------
//
// 1. Correction de l'affichage du type/catégorie :
//    - "${property.type}" → "${property.categorieLabel}" (VENTE/LOCATION)
//    - Affichage du prix avec property.prixFormate (avec FCFA)
//
// 2. Ajout de l'icône de type (maison/studio/appartement) :
//    - Méthode _getTypeIcon() pour obtenir l'icône appropriée
//    - Affichage de property.typeLabel
//
// 3. Correction de l'adresse :
//    - property.adresse → property.adresseFormatee
//    - Gère les valeurs null avec "Adresse non spécifiée"
//    - Ajout d'une icône location_on
//
// 4. Correction de la superficie :
//    - property.superficie → property.superficieFormatee
//    - Gère les valeurs null avec "Non spécifiée"
//    - Ajout d'une icône square_foot
//
// 5. Suppression de nombre_chambres :
//    - Ce champ n'existe plus dans la nouvelle structure
//
// 6. Ajout du badge de statut :
//    - Affiche "Disponible" en vert ou "Indisponible" en rouge
//    - Utilise property.estDisponible et property.statutLabel
//
// 7. Amélioration de l'image :
//    - Ajout d'un loadingBuilder pour le chargement progressif
//    - Meilleur errorBuilder avec icône centrée
//
// 8. Amélioration des boutons :
//    - Utilisation d'InkWell pour effet ripple
//    - Background coloré pour chaque bouton
//    - Meilleure visibilité et UX
//
// 9. Layout optimisé :
//    - Expanded au lieu de SizedBox fixe pour éviter les débordements
//    - maxLines avec overflow pour tous les textes
//    - Espacement cohérent
//
// 10. Couleurs et style :
//     - Couleur primaire pour la catégorie (#6C63FF)
//     - Codes couleur cohérents avec le reste de l'app
//     - Hiérarchie visuelle claire
//
// ============================================================================