class PropertyModel {
  final String id;
  final String proprietaireId;
  final String titre;
  final String? categorie;
  final String type;
  final String? statut;
  final double prix;
  final String? description;
  final String adresse;
  final int surface;
  final String? imageUrl;

  PropertyModel({
    required this.id,
    required this.proprietaireId,
    required this.titre,
    this.categorie,
    required this.type,
    this.statut,
    required this.prix,
    this.description,
    required this.adresse,
    required this.surface,
    this.imageUrl,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: json['id']?.toString() ?? '',
      proprietaireId: json['proprietaire_id']?.toString() ?? '',
      titre: json['titre'] ?? 'Sans titre',
      categorie: json['categorie'],
      type: json['type'] ?? 'Inconnu',
      statut: json['statut'],
      prix: double.tryParse(json['prix']?.toString() ?? '0') ?? 0.0,
      description: json['description'],
      adresse: json['adresse'] ?? 'Adresse non spécifiée',
      surface: int.tryParse(json['surface']?.toString() ?? '0') ?? 0,
      imageUrl: json['image'],
    );
  }
}
