// ============================================================================
// FICHIER : lib/models/property_model.dart (VERSION CORRIGÉE & SÉCURISÉE)
// ============================================================================

import '../services/api_config.dart';

class PropertyModel {
  final int id;
  final int proprietaireId;
  final String titre;
  final String categorie; // vente ou location
  final String type; // maison, studio ou appartement
  final String statut; // disponible ou indisponible
  final double prix;
  final String? adresse;
  final double? superficie;
  final String? description;
  final String? imageurl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PropertyModel({
    required this.id,
    required this.proprietaireId,
    required this.titre,
    required this.categorie,
    required this.type,
    required this.statut,
    required this.prix,
    this.adresse,
    this.superficie,
    this.description,
    this.imageurl,
    required this.createdAt,
    required this.updatedAt,
  });

  // ============================================================================
  // FROM JSON (PHP / MySQL -> Flutter)
  // ============================================================================
  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      proprietaireId: int.tryParse(json['proprietaire_id']?.toString() ?? '') ?? 0,
      titre: json['titre'] ?? '',
      categorie: json['categorie'] ?? '',
      type: json['type'] ?? '',
      statut: json['statut'] ?? 'disponible',
      prix: json['prix'] != null
          ? double.tryParse(json['prix'].toString()) ?? 0.0
          : 0.0,
      adresse: json['adresse'],
      superficie: json['superficie'] != null
          ? double.tryParse(json['superficie'].toString())
          : null,
      description: json['description'],
      imageurl: json['imageurl'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  // ============================================================================
  // TO JSON (Flutter -> API / Debug)
  // ============================================================================
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'proprietaire_id': proprietaireId,
      'titre': titre,
      'categorie': categorie,
      'type': type,
      'statut': statut,
      'prix': prix,
      'adresse': adresse,
      'superficie': superficie,
      'description': description,
      'imageurl': imageurl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // ============================================================================
  // GETTERS UTILITAIRES
  // ============================================================================

  String get imageUrl {
    if (imageurl == null || imageurl!.isEmpty) {
      return 'https://via.placeholder.com/400x300.png?text=Pas+d\'image';
    }
    return ApiConfig.getImageUrl(imageurl!);
  }

  String get categorieLabel => ApiConfig.getCategoryLabel(categorie);

  String get typeLabel => ApiConfig.getTypeLabel(type);

  String get statutLabel => ApiConfig.getStatusLabel(statut);

  String get prixFormate {
    final prixEntier = prix.toInt();
    final str = prixEntier.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(str[i]);
    }
    return '$buffer FCFA';
  }

  String get superficieFormatee {
    if (superficie == null) return 'Non spécifiée';
    return '${superficie!.toStringAsFixed(0)} m²';
  }

  String get adresseFormatee => adresse ?? 'Adresse non spécifiée';

  bool get estDisponible => statut == 'disponible';
  bool get estIndisponible => statut == 'indisponible';

  // ============================================================================
  // COPY WITH
  // ============================================================================
  PropertyModel copyWith({
    int? id,
    int? proprietaireId,
    String? titre,
    String? categorie,
    String? type,
    String? statut,
    double? prix,
    String? adresse,
    double? superficie,
    String? description,
    String? imageurl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PropertyModel(
      id: id ?? this.id,
      proprietaireId: proprietaireId ?? this.proprietaireId,
      titre: titre ?? this.titre,
      categorie: categorie ?? this.categorie,
      type: type ?? this.type,
      statut: statut ?? this.statut,
      prix: prix ?? this.prix,
      adresse: adresse ?? this.adresse,
      superficie: superficie ?? this.superficie,
      description: description ?? this.description,
      imageurl: imageurl ?? this.imageurl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'PropertyModel(id: $id, titre: $titre, categorie: $categorie, type: $type, prix: $prixFormate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PropertyModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}