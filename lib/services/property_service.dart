import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../models/property_model.dart';

class PropertyService {
  static const String baseUrl =
      "http://10.0.2.2/BackSenImmo/back_senImmo/proprietes";

  static Future<List<PropertyModel>> getPropertiesByUser() async {
    // ⚠️ ID utilisateur fixé à 3 pour l’instant
    const String proprietaireId = "3";

    final response = await http.get(
      Uri.parse("http://10.0.2.2/BackSenImmo/back_senImmo/proprietes/get_by_user.php?proprietaire_id=$proprietaireId"),
    );

    debugPrint("GET BY USER STATUS: ${response.statusCode}");
    debugPrint("GET BY USER BODY: ${response.body}");

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(response.body);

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
    final response = await http.post(
      Uri.parse("$baseUrl/create.php"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(property.toJson()),
    );

    debugPrint("ADD STATUS: ${response.statusCode}");
    debugPrint("ADD BODY: ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors de l'ajout");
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
