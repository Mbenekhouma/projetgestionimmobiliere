import '../services/api_config.dart';

class PropertyModel {
  final String id;
  final String proprietaireId;
  final String titre;
  final String type;
  final double prix;
  final String adresse;
  final int surface;
  final String? imageUrl;
  final String? categorie;
  final String? statut;
  final String? description;

  PropertyModel({
    required this.id,
    required this.proprietaireId,
    required this.titre,
    required this.type,
    required this.prix,
    required this.adresse,
    required this.surface,
    this.imageUrl,
    this.categorie,
    this.statut,
    this.description,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: json['id']?.toString() ?? '',
      proprietaireId: json['proprietaire_id']?.toString() ?? '',
      titre: json['titre'] ?? 'Sans titre',
      type: json['type'] ?? 'Inconnu',
      prix: double.tryParse(json['prix']?.toString() ?? '0') ?? 0.0,
      adresse: json['adresse'] ?? 'Adresse non spécifiée',
      surface: int.tryParse(json['surface']?.toString() ?? '0') ?? 0,
      imageUrl: json['image'],
      categorie: json['categorie'],
      statut: json['statut'],
      description: json['description'],
    );
  }


  // ==========================================================================
  // GETTERS UTILITAIRES
  // ==========================================================================

  String get imageUrlFormatee {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return 'https://via.placeholder.com/400x300.png?text=Pas+d\'image';
    }
    return ApiConfig.getImageUrl(imageUrl!);
  }

  String get categorieLabel => ApiConfig.getCategoryLabel(categorie ?? type);

  String get typeLabel => ApiConfig.getTypeLabel(type);

  String get statutLabel => ApiConfig.getStatusLabel(statut ?? 'disponible');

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

  String get superficieFormatee => '$surface m²';

  String get adresseFormatee => adresse;

  bool get estDisponible => statut == 'disponible';

  @override
  String toString() {
    return 'PropertyModel(id: $id, titre: $titre, type: $type, prix: $prixFormate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PropertyModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

}