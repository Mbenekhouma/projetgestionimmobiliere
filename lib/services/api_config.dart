// ============================================================================
// FICHIER : lib/config/api_config.dart
// ============================================================================

class ApiConfig {
  // ==========================================================================
  // 1. URL DE BASE DE L'API
  // ==========================================================================

  /// ⚠️ À MODIFIER SELON L'ENVIRONNEMENT
  ///
  /// Android Emulator : http://10.0.2.2/back_senImmo/api
  /// iOS Simulator    : http://127.0.0.1/back_senImmo/api
  /// Téléphone réel   : http://192.168.X.X/back_senImmo/api
  ///
  static const String baseUrl =
      'http://10.0.2.2/back_senImmo/api';

  // ==========================================================================
  // 2. URL DES IMAGES (uploads/properties)
  // ==========================================================================

  /// ⚠️ DOIT POINTER EXACTEMENT VERS :
  /// C:\wamp64\www\back_senImmo\uploads\properties\
  ///
  static const String uploadsUrl =
      'http://10.0.2.2/back_senImmo/uploads/properties';

  // ==========================================================================
  // 3. ENDPOINTS API PHP
  // ==========================================================================

  /// Lister les propriétés
  static String getPropertiesUrl() =>
      '$baseUrl/get_properties.php';

  /// Ajouter une propriété (multipart/form-data)
  static String addPropertyUrl() =>
      '$baseUrl/add_property.php';

  /// Mettre à jour une propriété
  static String updatePropertyUrl() =>
      '$baseUrl/update_property.php';

  /// Supprimer une propriété
  static String deletePropertyUrl() =>
      '$baseUrl/delete_property.php';

  // ==========================================================================
  // 4. MÉTHODE UTILITAIRE : URL IMAGE COMPLÈTE
  // ==========================================================================

  /// Construit l'URL complète d'une image
  static String getImageUrl(String imageName) {
    if (imageName.isEmpty) return '';

    // Si l'image est déjà une URL complète (envoyée par PHP)
    if (imageName.startsWith('http')) {
      return imageName;
    }

    // Sinon on construit l'URL depuis uploads/properties
    return '$uploadsUrl/$imageName';
  }

  // ==========================================================================
  // 5. CONSTANTES ENUM (MySQL) - ✅ CORRIGÉ
  // ==========================================================================

  /// Catégorie : vente ou location
  static const List<String> propertyCategories = [
    'vente',
    'location',
  ];

  /// Type : maison, studio ou appartement
  static const List<String> propertyTypes = [
    'maison',
    'studio',
    'appartement',
  ];

  /// Statut : disponible ou indisponible
  static const List<String> propertyStatuses = [
    'disponible',
    'indisponible',
  ];

  // ==========================================================================
  // 6. LABELS UI (FRANÇAIS) - ✅ CORRIGÉ
  // ==========================================================================

  static const Map<String, String> categoryLabels = {
    'vente': 'Vente',
    'location': 'Location',
  };

  static const Map<String, String> typeLabels = {
    'maison': 'Maison',
    'studio': 'Studio',
    'appartement': 'Appartement',
  };

  static const Map<String, String> statusLabels = {
    'disponible': 'Disponible',
    'indisponible': 'Indisponible',
  };

  // ==========================================================================
  // 7. MÉTHODES LABELS - ✅ CORRIGÉ
  // ==========================================================================

  static String getCategoryLabel(String category) {
    return categoryLabels[category] ?? category;
  }

  static String getTypeLabel(String type) {
    return typeLabels[type] ?? type;
  }

  static String getStatusLabel(String status) {
    return statusLabels[status] ?? status;
  }
}