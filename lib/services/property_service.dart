import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/property_repository.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../models/property_model.dart';

class PropertyService {
  final PropertyRepository _repo = PropertyRepository();

  /// Récupère toutes les propriétés
  Future<List<PropertyModel>> getProperties({
    String? search,
    String? categorie, // vente ou location
    String? type, // maison, studio ou appartement
    String? statut,
  }) async {
    final dataList = await _repo.getProperties(
      search: search,
      categorie: categorie,
      type: type,
      statut: statut,
    );

    return dataList.map((json) => PropertyModel.fromJson(json)).toList();
  }

  /// Recherche de propriétés par mot-clé
  Future<List<PropertyModel>> searchProperties(String query) async {
    final dataList = await _repo.getProperties(search: query);
    return dataList.map((json) => PropertyModel.fromJson(json)).toList();
  }

  /// Création d'un nouveau bien avec upload d'image
  Future<PropertyModel?> createProperty({
    required String titre,
    required String description,
    required String categorie, // vente ou location
    required String type, // maison, studio ou appartement
    required String adresse,
    required double prix,
    double? superficie, // optionnelle
    required File imageFile,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("Utilisateur non connecté");

    final result = await _repo.addProperty(
      imageFile: imageFile,
      titre: titre,
      description: description,
      categorie: categorie,
      type: type,
      adresse: adresse,
      prix: prix,
      superficie: superficie,
      proprietaireUid: user.uid,
    );

    if (result != null) {
      return PropertyModel.fromJson(result);
    } else {
      return null;
    }
  }





  /// Filtre les propriétés par catégorie (vente ou location)
  Future<List<PropertyModel>> getPropertiesByCategorie(String categorie) async {
    final dataList = await _repo.getProperties(categorie: categorie);
    return dataList.map((json) => PropertyModel.fromJson(json)).toList();
  }

  /// Filtre les propriétés par type (maison, studio, appartement)
  Future<List<PropertyModel>> getPropertiesByType(String type) async {
    final dataList = await _repo.getProperties(type: type);
    return dataList.map((json) => PropertyModel.fromJson(json)).toList();
  }

  /// Filtre les propriétés par statut (disponible, indisponible)
  Future<List<PropertyModel>> getPropertiesByStatut(String statut) async {
    final dataList = await _repo.getProperties(statut: statut);
    return dataList.map((json) => PropertyModel.fromJson(json)).toList();
  }

  /// Récupère uniquement les propriétés disponibles
  Future<List<PropertyModel>> getAvailableProperties() async {
    final dataList = await _repo.getProperties(statut: 'disponible');
    return dataList.map((json) => PropertyModel.fromJson(json)).toList();
  }

  // API HAMETH

  static const String baseUrl =
      "http://10.0.2.2/back_senImmo/proprietes";

  static Future<List<PropertyModel>> getPropertiesByUser(user) async {

    if (user == null) {
      throw Exception("Utilisateur non connecté");
    }
    final String proprietaireId = user.uid;

    final response = await http.get(
      Uri.parse("http://10.0.2.2/back_senImmo/proprietes/get_by_user.php?firebase_uid=$proprietaireId"),
    );

    debugPrint("GET BY USER STATUS: ${response.statusCode}");
    debugPrint("GET BY USER BODY: ${response.body}");

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data')) {
            final List data = decoded['data'];
            return data.map<PropertyModel>((e) => PropertyModel.fromJson(e)).toList();
          } else if (decoded.containsKey('proprietes')) {
            final List data = decoded['proprietes'];
            return data.map<PropertyModel>((e) => PropertyModel.fromJson(e)).toList();
          }
        }
        
        if (decoded is List) {
          return decoded
              .map<PropertyModel>((e) => PropertyModel.fromJson(e))
              .toList();
        } else {
          debugPrint("Réponse non attendue: $decoded");
          throw Exception("Format de réponse invalide");
        }
      } catch (e) {
        debugPrint("Erreur parsing JSON: $e");
        throw Exception("Erreur parsing JSON");
      }
    } else {
      throw Exception("Erreur chargement propriétés");
    }
  }


  // ================= ADD =================
  static Future<Map<String, dynamic>> addProperty(
      PropertyModel property) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("Utilisateur non connecté");
    
    final Map<String, dynamic> body = property.toJson();
    
    // Explicitly set fields required by the PHP script
    body['firebase_uid'] = user.uid;
    body['proprietaire_id'] = user.uid; 
    body['superficie'] = property.surface; 

    // Debugging payload
    debugPrint("Sending JSON Payload: ${jsonEncode(body)}");

    final response = await http.post(
      Uri.parse("$baseUrl/create.php"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    debugPrint("ADD STATUS: ${response.statusCode}");
    debugPrint("ADD BODY: ${response.body}");

    if (response.statusCode == 200) {
      try {
        return jsonDecode(response.body);
      } catch (e) {
         // Fallback just in case, but usually we prefer strict JSON parsing now
        debugPrint("CRITICAL: Server returned non-JSON response: ${response.body}");
        final preview = response.body.length > 200 ? response.body.substring(0, 200) + "..." : response.body; 
        throw Exception("Erreur serveur (non-JSON): $preview");
      }
    } else {
      debugPrint("Server Error: ${response.statusCode} - ${response.body}");
      throw Exception("Erreur HTTP ${response.statusCode}: ${response.body}");
    }
  }

  // ================= UPDATE =================
  static Future<bool> updateProperty(PropertyModel property) async {
    final response = await http.put(
      Uri.parse("$baseUrl/update.php"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "id": property.id,
        ...property.toJson(),
      }),
    );

    debugPrint("UPDATE STATUS: ${response.statusCode}");
    debugPrint("UPDATE BODY: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["success"] == true;
    } else {
      throw Exception("Erreur lors de la modification");
    }
  }

  // ================= DELETE =================
  static Future<bool> deleteProperty(String id) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/delete.php"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({"id": id}),
    );

    debugPrint("DELETE STATUS: ${response.statusCode}");
    debugPrint("DELETE BODY: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["success"] == true;
    } else {
      throw Exception("Erreur lors de la suppression");
    }
  }
}