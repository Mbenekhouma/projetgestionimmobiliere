// ============================================================================
// FICHIER : lib/services/api_config.dart
// ============================================================================

class ApiConfig {
  // ==========================================================================
  // 1. URL DE BASE DE L'API
  // ==========================================================================

  /// ⚠️ À MODIFIER SELON L'ENVIRONNEMENT
  ///
  /// Android Emulator : http://10.0.2.2/back_senImmo
  /// iOS Simulator    : http://127.0.0.1/back_senImmo
  /// Téléphone réel   : http://192.168.X.X/back_senImmo
  ///
  static const String baseUrl = 'http://10.0.2.2/back_senImmo';

  // ==========================================================================
  // 2. URL DES IMAGES (uploads/properties)
  // ==========================================================================

  static const String uploadsUrl = 'http://10.0.2.2/back_senImmo/uploads/properties';

  // ==========================================================================
  // 3. ENDPOINTS API PHP - PROPRIÉTÉS
  // ==========================================================================

  /// Lister les propriétés
  static String getPropertiesUrl() => '$baseUrl/api/get_properties.php';

  /// Ajouter une propriété
  static String addPropertyUrl() => '$baseUrl/api/add_property.php';

  /// Mettre à jour une propriété
  static String updatePropertyUrl() => '$baseUrl/api/update_property.php';

  /// Supprimer une propriété
  static String deletePropertyUrl() => '$baseUrl/api/delete_property.php';

  /// Détail d'une propriété - ✅ Utilise désormais get_properties avec ID
  static String propertyDetailUrl(String id) =>
      '$baseUrl/api/get_properties.php?id=$id';

  /// Propriétés par type - ✅ Utilise désormais get_properties avec filtre type
  static String propertiesByTypeUrl(String type) =>
      '$baseUrl/api/get_properties.php?type=$type';

  // ==========================================================================
  // 4. ENDPOINTS API PHP - PROPRIÉTAIRES
  // ==========================================================================

  /// Créer un propriétaire
  static String createProprietaireUrl() => '$baseUrl/proprietaire_create.php';

  /// Lister les propriétaires
  static String listProprietaire() => '$baseUrl/proprietaire_list.php';

  /// Supprimer un propriétaire
  static String deleteProprietaireUrl() => '$baseUrl/proprietaire_delete.php';

  /// Sync Firebase -> MySQL
  static String ensureProprietaireUrl() => '$baseUrl/proprietaire_ensure.php';

  // ==========================================================================
  // 5. MÉTHODE UTILITAIRE : URL IMAGE COMPLÈTE
  // ==========================================================================

  static String getImageUrl(String imageName) {
    if (imageName.isEmpty) return '';
    if (imageName.startsWith('http')) return imageName;
    
    // Clean up if the name already contains the path (to avoid double paths)
    String cleanName = imageName;
    if (cleanName.contains('uploads/properties/')) {
      cleanName = cleanName.split('uploads/properties/').last;
    }
    
    // Ensure no leading slash to avoid double slash in concatenation
    if (cleanName.startsWith('/')) {
      cleanName = cleanName.substring(1);
    }
    
    return '$uploadsUrl/$cleanName';
  }

  // ==========================================================================
  // 6. LABELS
  // ==========================================================================

  static const Map<String, String> categoryLabels = {
    'vente': 'Vente',
    'location': 'Location',
  };

  static const Map<String, String> typeLabels = {
    'maison': 'Maison',
    'appartement': 'Appartement',
    'studio': 'Studio',
  };

  static const Map<String, String> statusLabels = {
    'disponible': 'Disponible',
    'vendu': 'Vendu',
    'loue': 'Loué',
  };

  static String getCategoryLabel(String category) =>
      categoryLabels[category] ?? category;

  static String getTypeLabel(String type) =>
      typeLabels[type] ?? type;

  static String getStatusLabel(String status) =>
      statusLabels[status] ?? status;
}