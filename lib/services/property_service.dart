import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../models/property_model.dart';
import '../repositories/property_repository.dart';

class PropertyService {
  final PropertyRepository _repo = PropertyRepository();

  // API PHP
  static const String baseUrl = "http://10.0.2.2/back_senImmo/proprietes";

  // ===========================================================================
  // GET LIST (général)
  // ===========================================================================
  Future<List<PropertyModel>> getProperties({
    String? search,
    String? categorie,
    String? type,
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

  Future<List<PropertyModel>> searchProperties(String query) async {
    final dataList = await _repo.getProperties(search: query);
    return dataList.map((json) => PropertyModel.fromJson(json)).toList();
  }

  // ===========================================================================
  // CREATE PROPERTY (Direct multipart upload to server)
  // ===========================================================================
  Future<PropertyModel?> createProperty({
    required String titre,
    required String description,
    required String categorie,
    required String type,
    required String adresse,
    required double prix,
    double? superficie,
    required File imageFile,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("Utilisateur non connecté");

    try {
      debugPrint("🚀 Création propriété (Direct Server Upload)...");

      // On utilise directement le repository qui gère le Multipart
      final result = await _repo.addProperty(
        imageFile: imageFile,
        titre: titre,
        description: description,
        categorie: categorie,
        type: type,
        prix: prix,
        adresse: adresse,
        proprietaireUid: user.uid,
        superficie: superficie,
      );

      if (result != null) {
        debugPrint("✅ Propriété créée avec succès sur le serveur");
        return PropertyModel.fromJson(result);
      } else {
        throw Exception("Erreur lors de la création de la propriété sur le serveur");
      }
    } catch (e) {
      debugPrint("❌ Erreur dans createProperty : $e");
      rethrow;
    }
  }

  // ===========================================================================
  // GET BY USER (firebase_uid) - parsing robuste
  // ===========================================================================
  static Future<List<PropertyModel>> getPropertiesByUser(User? user) async {
    if (user == null) {
      throw Exception("Utilisateur non connecté");
    }

    final response = await http.get(
      Uri.parse("$baseUrl/get_by_user.php?firebase_uid=${user.uid}"),
    );

    debugPrint("GET BY USER STATUS: ${response.statusCode}");
    debugPrint("GET BY USER BODY: ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Erreur chargement propriétés");
    }

    try {
      final decoded = jsonDecode(response.body);

      // ✅ cas 1: API renvoie une liste directe
      if (decoded is List) {
        return decoded
            .map((e) => PropertyModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      // ✅ cas 2: API renvoie un objet {data:[...]} ou {proprietes:[...]}
      if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);

        if (map["data"] is List) {
          final List data = map["data"];
          return data
              .map((e) => PropertyModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }

        if (map["proprietes"] is List) {
          final List data = map["proprietes"];
          return data
              .map((e) => PropertyModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }

      debugPrint("Réponse non attendue: $decoded");
      throw Exception("Format de réponse invalide");
    } catch (e) {
      debugPrint("Erreur parsing JSON: $e");
      throw Exception("Erreur parsing JSON");
    }
  }

  // ===========================================================================
  // UPDATE / DELETE
  // ===========================================================================
  Future<bool> updateProperty(PropertyModel property, {File? imageFile}) async {
    return await _repo.updateProperty(
      id: int.tryParse(property.id) ?? 0,
      imageFile: imageFile,
      titre: property.titre,
      description: property.description,
      categorie: property.categorie,
      type: property.type,
      prix: property.prix,
      adresse: property.adresse,
      superficie: property.surface.toDouble(),
      statut: property.statut,
    );
  }

  static Future<bool> deleteProperty(String id) async {
    final response = await http.post(
      Uri.parse("http://10.0.2.2/back_senImmo/api/delete_property.php"),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'id': id},
    );

    debugPrint("DELETE STATUS: ${response.statusCode}");
    debugPrint("DELETE BODY: ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Erreur lors de la suppression");
    }

    final data = jsonDecode(response.body);
    return data["ok"] == true;
  }
}
