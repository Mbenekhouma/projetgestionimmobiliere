class PropertyModel {
  final String id;
  final String proprietaireId;
  final String titre;
  final String adresse;
  final String categorie;
  final String type;
  final String statut;
  final double prix;
  final int surface;
  final String? description;
  final String? imageUrl;

  PropertyModel({
    required this.id,
    required this.proprietaireId,
    required this.titre,
    required this.adresse,
    required this.categorie,
    required this.type,
    required this.statut,
    required this.prix,
    required this.surface,
    this.description,
    this.imageUrl,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) => PropertyModel(
    id: json["id"].toString(),
    proprietaireId: json["proprietaire_id"].toString(),
    titre: json["titre"] ?? '',
    adresse: json["adresse"] ?? '',
    categorie: json["categorie"] ?? '',
    type: json["type"] ?? '',
    statut: json["statut"] ?? 'disponible',
    prix: (json["prix"] is String)
        ? double.tryParse(json["prix"]) ?? 0
        : (json["prix"] as num).toDouble(),
    surface: (json["surface"] is String)
        ? int.tryParse(json["surface"]) ?? 0
        : (json["surface"] as num).toInt(),
    description: json["description"],
    imageUrl: json["imageurl"],
  );

  Map<String, dynamic> toJson() => {
    "proprietaire_id": proprietaireId,
    "titre": titre,
    "adresse": adresse,
    "categorie": categorie,
    "type": type,
    "statut": statut,
    "prix": prix,
    "surface": surface,
    "description": description,
    "imageurl": imageUrl,
  };
}
