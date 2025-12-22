// ============================================================================
// FICHIER : lib/repositories/property_repository.dart (VERSION DEBUG)
// ============================================================================

import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/api_config.dart';


class PropertyRepository {

  // ==========================================================================
  // MÉTHODE 1 : getProperties() - ✅ AVEC EXCEPTIONS POUR DEBUG
  // ==========================================================================
  Future<List<Map<String, dynamic>>> getProperties({
    String? id,
    String? search,
    String? categorie, // vente ou location
    String? type, // maison, studio ou appartement
    String? statut,
  }) async {
    try {
      // Construction de l'URL avec les paramètres
      final uri = Uri.parse(ApiConfig.getPropertiesUrl()).replace(
        queryParameters: {
          if (id != null && id.isNotEmpty) 'id': id,
          if (search != null && search.isNotEmpty) 'search': search,
          if (categorie != null && categorie.isNotEmpty) 'categorie': categorie,
          if (type != null && type.isNotEmpty) 'type': type,
          if (statut != null && statut.isNotEmpty) 'statut': statut,
        },
      );

      print('═══════════════════════════════════════════════════════════');
      print('🔷 [PropertyRepository] GET REQUEST');
      print('   URL: $uri');
      print('   Filtres: categorie=$categorie, type=$type, search=$search, statut=$statut');
      print('═══════════════════════════════════════════════════════════');

      // Envoi de la requête HTTP
      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('⏱️ Timeout: Le serveur ne répond pas après 10 secondes');
        },
      );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      // Vérification du code HTTP
      if (response.statusCode != 200) {
        throw Exception('❌ Erreur HTTP ${response.statusCode}: ${response.reasonPhrase}');
      }

      // Parsing du JSON
      final data = jsonDecode(response.body);

      // Vérification de la structure de la réponse
      if (data is! Map<String, dynamic>) {
        throw Exception('❌ Format de réponse invalide: attendu un objet JSON, reçu ${data.runtimeType}');
      }

      // Vérification du champ 'ok'
      if (data['ok'] != true) {
        final message = data['message'] ?? 'Erreur inconnue';
        throw Exception('❌ Erreur API: $message');
      }

      // Vérification du champ 'data'
      if (data['data'] == null) {
        print('⚠️ Aucune donnée retournée (data = null)');
        return [];
      }

      if (data['data'] is! List) {
        throw Exception('❌ Format invalide: data devrait être une liste, reçu ${data['data'].runtimeType}');
      }

      final properties = List<Map<String, dynamic>>.from(data['data']);

      print('✅ [PropertyRepository] ${properties.length} propriété(s) récupérée(s)');

      // Afficher un exemple de propriété pour debug
      if (properties.isNotEmpty) {
        print('📦 Exemple de propriété: ${properties.first}');
      }

      return properties;

    } on SocketException catch (e) {
      print('❌ [PropertyRepository] Erreur de connexion: $e');
      throw Exception('🌐 Impossible de se connecter au serveur. Vérifiez votre connexion internet et que WAMP est démarré.');
    } on FormatException catch (e) {
      print('❌ [PropertyRepository] Erreur de parsing JSON: $e');
      throw Exception('📝 Erreur de format des données reçues du serveur');
    } on http.ClientException catch (e) {
      print('❌ [PropertyRepository] Erreur client HTTP: $e');
      throw Exception('🔌 Erreur de connexion HTTP');
    } catch (e) {
      print('❌ [PropertyRepository] Exception non gérée: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // MÉTHODE 2 : addProperty()
  // ==========================================================================
  Future<Map<String, dynamic>?> addProperty({
    required File imageFile,
    required String titre,
    required String description,
    required String categorie,
    required String type,
    required double prix,
    required String adresse,
    required String proprietaireUid,
    double? superficie,
    String statut = 'disponible',
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConfig.addPropertyUrl()),
      );

      print('🔷 POST REQUEST: ${ApiConfig.addPropertyUrl()}');

      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );

      request.fields['firebase_uid'] = proprietaireUid;
      request.fields['titre'] = titre.trim();
      request.fields['description'] = description.trim();
      request.fields['categorie'] = categorie;
      request.fields['type'] = type;
      request.fields['prix'] = prix.toString();
      request.fields['adresse'] = adresse.trim();

      if (superficie != null) {
        request.fields['surface'] = superficie.toString();
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📡 Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['ok'] == true) {
          print('✅ CREATE SUCCESS');

          return {
            'id': data['id'],
            'proprietaire_id': proprietaireUid,
            'titre': titre,
            'categorie': categorie,
            'type': type,
            'statut': statut,
            'prix': prix,
            'adresse': adresse,
            'surface': superficie,
            'description': description,
            'image': data['image'], // ✅ Changé de imageurl à image pour cohérence
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          };
        } else {
          throw Exception(data['message'] ?? 'Erreur lors de la création');
        }
      } else {
        throw Exception('Erreur HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ EXCEPTION addProperty: $e');
      return null;
    }
  }

  // ==========================================================================
  // MÉTHODE 3 : updateProperty()
  // ==========================================================================
  Future<bool> updateProperty({
    required int id,
    File? imageFile,
    String? titre,
    String? description,
    String? categorie,
    String? type,
    double? prix,
    String? adresse,
    double? superficie,
    String? statut,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConfig.updatePropertyUrl()),
      );

      request.fields['id'] = id.toString();

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile.path),
        );
      }

      if (titre != null) request.fields['titre'] = titre.trim();
      if (description != null) request.fields['description'] = description.trim();
      if (categorie != null) request.fields['categorie'] = categorie;
      if (type != null) request.fields['type'] = type;
      if (prix != null) request.fields['prix'] = prix.toString();
      if (adresse != null) request.fields['adresse'] = adresse.trim();
      if (superficie != null) request.fields['surface'] = superficie.toString();
      if (statut != null) request.fields['statut'] = statut;

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['ok'] == true;
      }
      return false;
    } catch (e) {
      print('❌ EXCEPTION updateProperty: $e');
      return false;
    }
  }

  // ==========================================================================
  // MÉTHODE 4 : deleteProperty()
  // ==========================================================================
  Future<bool> deleteProperty(int id) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.deletePropertyUrl()),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'id': id.toString()},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['ok'] == true;
      }
      return false;
    } catch (e) {
      print('❌ EXCEPTION deleteProperty: $e');
      return false;
    }
  }
}