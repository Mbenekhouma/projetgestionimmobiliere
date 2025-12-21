// ============================================================================
// FICHIER : lib/config/api_config.dart  (ou lib/services/api_config.dart)
// ============================================================================
//
// Ce fichier définit **toutes les URLs de l’API PHP / MySQL**.
// C’est une “couche de configuration” essentielle pour :
//   - centraliser toutes les adresses de votre backend PHP,
//   - éviter de dupliquer les URLs dans le code Flutter (mauvaise pratique),
//   - faciliter la maintenance (si l’URL change → on ne modifie qu’ici),
//   - structurer une architecture API propre,
//   - garder une logique claire dans votre cours.
//
// Ce fichier est un support pédagogique EXCELLENT pour enseigner :
//   • les environnements réseau (localhost, simulateur Android, iOS, réseau local),
//   • comment organiser une architecture propre client / serveur,
//   • comment factoriser les endpoints d’une API REST,
//   • comment rendre le code plus propre et évolutif.
//
// ============================================================================

class ApiConfig {
  // ==========================================================================
  // 1. URL DE BASE (baseUrl)
  // ==========================================================================
  //
  // Cette URL représente la racine de votre API PHP.
  // Explication pédagogique essentielle :
  //
  //  → Flutter **ne peut pas appeler "localhost" directement** sur Android.
  //     Il faut utiliser des adresses spécifiques selon le device :
  //
  //     • Android Emulator (AVD) :
  //          http://10.0.2.2/api
  //
  //     • iOS Simulator :
  //          http://127.0.0.1/api
  //
  //     • Appareil physique :
  //          http://192.168.X.X/api   (IP du PC sur le réseau WiFi)
  //
  //     • Serveur distant en production :
  //          https://votre-domaine.com/api
  //
  // Le but est d’indiquer clairement dans votre cours **où mettre l’URL**,
  // et pourquoi cette différence existe entre chaque plateforme.
  //
  static const String baseUrl = 'http://10.0.2.2/back_senImmo';

  // ==========================================================================
  // 2. ENDPOINTS API : construction d’URLs à partir de baseUrl
  // ==========================================================================
  //
  // Chaque méthode retourne l’URL complète vers un fichier PHP spécifique.
  //
  // BUT pédagogique : éviter de dupliquer les chemins partout dans le code.
  // Ainsi, lorsqu’on changera l’emplacement du backend (ou si on passe sur un
  // serveur en ligne), une seule ligne sera modifiée → baseUrl.
  //

  /// Endpoint pour créer un propriétaire.
  /// Côté serveur : fichier PHP "proprietaire_create.php".
  ///
  /// Utilisation côté Flutter :
  ///    final url = ApiConfig.createProprietaireUrl();
  ///
  static String createProprietaireUrl() => '$baseUrl/proprietaire_create.php';

  /// Endpoint pour lister tous les propriétaires (JSON).
  /// Côté serveur : fichier "proprietaire_list.php".
  ///
  /// Exemple pédagogique :
  ///   - Flutter fait un GET sur cette URL,
  ///   - PHP récupère les données MySQL,
  ///   - renvoie un JSON,
  ///   - Flutter convertit ce JSON en liste d'objets Proprietaire.
  ///
  static String listProprietaire()   => '$baseUrl/proprietaire_list.php';

  /// Endpoint pour supprimer un propriétaire.
  /// Côté serveur : fichier "proprietaire_delete.php".
  ///
  /// Exemple pédagogique :
  ///   - Flutter envoie un POST avec un ID,
  ///   - PHP supprime l'entrée MySQL correspondante,
  ///   - renvoie un message de confirmation.
  ///
  static String deleteProprietaireUrl()  => '$baseUrl/proprietaire_delete.php';

  /// Endpoint pour le détail d'une propriété.
  /// Dossier: back_senImmo/propriete_detail.php
  static String propertyDetailUrl(String id) {
    // Si baseUrl finit par /api, on remonte d'un cran pour aller chercher back_senImmo
    // ou on suppose que baseUrl est la racine.
    // Pour l'instant, hardcodons une URL relative à la racine du serveur (10.0.2.2)
    // si on suit la logique "back_senImmo" est un dossier frère de "api".
    // On va supposer que c'est sur le même host.
    
    // Hack pour remonter si baseUrl contient "/api"
    final rootUrl = baseUrl;
    return '$rootUrl/propriete_detail.php?propriete_id=$id';
  }

  /// Endpoint pour lister les propriétés par type.
  /// Dossier: back_senImmo/proprietes_par_type.php
  static String propertiesByTypeUrl(String type) {
    final rootUrl = baseUrl; // baseUrl est déjà .../back_senImmo
    return '$rootUrl/proprietes_par_type.php?type=$type';
  }

  /// Endpoint pour s'assurer qu'un propriétaire existe en base (sync Firebase -> MySQL).
  /// Dossier: back_senImmo/proprietaire_ensure.php
  static String ensureProprietaireUrl() => '$baseUrl/proprietaire_ensure.php';
}

