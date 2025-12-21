import '../services/api_config.dart';

class PropertyModel {
  final String id;
  final String proprietaireId;
  final String titre;
  final String type;
  final double prix;
  final String adresse;
  final String statut;
  final int surface;
  final String? description;
  final String? imageUrl;
  final String? categorie;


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

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    // Gestion de la surface / superficie
    final surfaceVal = json["surface"] ?? json["superficie"];
    final surfaceInt = (surfaceVal is String)
        ? (int.tryParse(surfaceVal) ?? 0)
        : (surfaceVal as num?)?.toInt() ?? 0;

    // Gestion de l'image
    final imageUrlVal = json["imageurl"] ?? json["image"] ?? json["imageUrl"] ?? json['image_url'];

    return PropertyModel(
      id: json["id"].toString(),
      proprietaireId: (json["proprietaire_id"] ?? json["firebase_uid"] ?? '').toString(),
      titre: json["titre"] ?? '',
      adresse: json["adresse"] ?? '',
      categorie: json["categorie"] ?? '',
      type: json["type"] ?? '',
      statut: json["statut"] ?? 'disponible',
      prix: (json["prix"] is String)
          ? (double.tryParse(json["prix"]) ?? 0)
          : (json["prix"] as num?)?.toDouble() ?? 0,
      surface: surfaceInt,
      description: json["description"],
      imageUrl: imageUrlVal?.toString(),
    );
  }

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

  // ==========================================================================
  // GETTERS UTILITAIRES
  // ==========================================================================

  String get imageUrlFormatee {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return 'https://via.placeholder.com/400x300.png?text=Pas+d\'image';
    }
    // Si c'est un chemin local ou network, on le retourne tel quel
    // (Ajustez selon votre logique ApiConfig si besoin)
    return imageUrl!;
  }

  String get adresseFormatee => adresse;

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


  bool get estDisponible => statut == 'disponible';
  /*
  @override
  String toString() {
    return 'PropertyModel(id: $id, titre: $titre, type: $type, prix: $prixFormate)';
  }*/

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PropertyModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

}
