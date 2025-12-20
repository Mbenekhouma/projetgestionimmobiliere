import 'dart:io';
import '../repositories/property_repository.dart';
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
    final result = await _repo.addProperty(
      imageFile: imageFile,
      titre: titre,
      description: description,
      categorie: categorie,
      type: type,
      adresse: adresse,
      prix: prix,
      superficie: superficie,
    );

    if (result != null) {
      return PropertyModel.fromJson(result);
    } else {
      return null;
    }
  }

  /// Mise à jour d'une propriété existante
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
    return await _repo.updateProperty(
      id: id,
      imageFile: imageFile,
      titre: titre,
      description: description,
      categorie: categorie,
      type: type,
      prix: prix,
      adresse: adresse,
      superficie: superficie,
      statut: statut,
    );
  }

  /// Suppression d'une propriété
  Future<bool> deleteProperty(int id) async {
    return await _repo.deleteProperty(id);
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
}