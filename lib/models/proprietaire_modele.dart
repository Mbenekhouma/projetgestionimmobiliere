class Proprietaire {
  final String id;
  final String nom;
  final String prenom;
  final String phone;
  final String email;
  final String adresse;
  final DateTime? createdAt;

  Proprietaire({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.phone,
    required this.email,
    required this.adresse,
    this.createdAt,
  });

  factory Proprietaire.fromJson(Map<String, dynamic> j, String id) {
    DateTime? parsedDate;

    final rawDate = j['createdAt'];

    // 🟢 Cas 1 : string MySQL "2025-02-15 13:45:20"
    if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate);
    }

    // 🟢 Cas 2 : timestamp Unix (int)
    else if (rawDate is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(rawDate * 1000);
    }

    return Proprietaire(
      id: id,
      nom: (j['nom'] ?? '').toString(),
      prenom: (j['prenom'] ?? '').toString(),
      phone: (j['phone'] ?? '').toString(),
      email: (j['email'] ?? '').toString(),
      adresse: (j['adresse'] ?? '').toString(),
      createdAt: parsedDate,
    );
  }
}
