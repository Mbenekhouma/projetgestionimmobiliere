import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/property_model.dart';
import 'api_config.dart';

// Service provider
final propertyRepositoryProvider = Provider<PropertyRepository>((ref) => PropertyRepository());

class PropertyRepository {
  Future<PropertyModel> fetchPropertyDetail(String id) async {
    final url = ApiConfig.propertyDetailUrl(id);
    print("Fetching property detail from: $url");
    
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      
      Map<String, dynamic> data;
      if (json is Map) {
        final map = Map<String, dynamic>.from(json);
        if (map.containsKey('data') && map['data'] is Map) {
           data = Map<String, dynamic>.from(map['data']);
        } else {
           data = map;
        }
      } else {
        throw Exception('Format JSON inattendu');
      }

      return PropertyModel.fromJson(data);
    } else {
      throw Exception('Erreur chargement propriété: ${response.statusCode}');
    }
  }

  Future<List<PropertyModel>> fetchPropertiesByType(String type) async {
    final url = ApiConfig.propertiesByTypeUrl(type);
    print("Fetching properties for type $type from: $url");

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      
      List<dynamic> listData = [];
      
      if (json is Map) {
        final map = Map<String, dynamic>.from(json);
        if (map.containsKey('data') && map['data'] is List) {
           listData = map['data'];
        } else if (map.containsKey('ok') && map['ok'] == true && map['data'] is List) {
           listData = map['data'];
        }
      } else if (json is List) {
        listData = json;
      } else {
        throw Exception('Format JSON inattendu (attendu liste)');
      }

      return listData.map((e) {
        if (e is Map) {
           return PropertyModel.fromJson(Map<String, dynamic>.from(e));
        }
        return PropertyModel.fromJson(Map<String, dynamic>.from(jsonDecode(e.toString())));
      }).toList();
      
    } else {
      throw Exception('Erreur chargement propriétés par type: ${response.statusCode}');
    }
  }
}
