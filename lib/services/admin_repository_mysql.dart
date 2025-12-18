import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/proprietaire_modele.dart';
import 'api_config.dart';

/// ============================================================================
/// ADMIN REPOSITORY (PHP / MySQL)
/// Gestion des propriétaires immobiliers
/// ============================================================================
class AdminRepositoryMySql {

  // --------------------------------------------------------------------------
  // AJOUT D’UN PROPRIÉTAIRE
  // --------------------------------------------------------------------------
  Future<void> addProprietaire({
    required String nom,
    required String prenom,
    required String phone,
    required String email,
    required String adresse,
  }) async {
    final uri = Uri.parse(ApiConfig.createProprietaireUrl());

    final req = http.MultipartRequest('POST', uri)
      ..fields['nom'] = nom.trim()
      ..fields['prenom'] = prenom.trim()
      ..fields['phone'] = phone.trim()
      ..fields['email'] = email.trim()
      ..fields['adresse'] = adresse.trim();

    final res = await req.send();
    final body = await res.stream.bytesToString();

    if (res.statusCode != 200) {
      throw Exception('API error ${res.statusCode}: $body');
    }
  }

  // --------------------------------------------------------------------------
  // LISTE DES PROPRIÉTAIRES
  // --------------------------------------------------------------------------
  Future<List<Proprietaire>> fetchProprietaires() async {
    final uri = Uri.parse(ApiConfig.listProprietaire());
    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('API ${res.statusCode}: ${res.body}');
    }

    final json = jsonDecode(res.body);

    if (json is Map && json['ok'] == true && json['data'] is List) {
      final List data = json['data'];

      return data.map<Proprietaire>((e) {
        if (e is Map) {
          final map = Map<String, dynamic>.from(e);
          final id = map['id']?.toString() ?? '';
          return Proprietaire.fromJson(map, id);
        }
        if (e is String) {
          final map = Map<String, dynamic>.from(jsonDecode(e));
          final id = map['id']?.toString() ?? '';
          return Proprietaire.fromJson(map, id);
        }
        throw Exception('Format inattendu: $e');
      }).toList();
    }

    throw Exception('Réponse invalide: ${res.body}');
  }

  // --------------------------------------------------------------------------
  // SUPPRESSION D’UN PROPRIÉTAIRE
  // --------------------------------------------------------------------------
  Future<void> deleteProprietaire(int id) async {
    final uri = Uri.parse(ApiConfig.deleteProprietaireUrl());

    final res = await http.post(uri, body: {'id': '$id'});

    if (res.statusCode != 200) {
      throw Exception('API ${res.statusCode}: ${res.body}');
    }

    final j = jsonDecode(res.body) as Map<String, dynamic>;
    if (j['ok'] != true) {
      throw Exception('Suppression échouée: ${res.body}');
    }
  }

  // --------------------------------------------------------------------------
  // SYNC PROPRIÉTAIRE (FIREBASE -> MYSQL)
  // --------------------------------------------------------------------------
  Future<void> ensureProprietaire({
    required String uid,
    required String email,
    String? nom,
  }) async {
    final uri = Uri.parse(ApiConfig.ensureProprietaireUrl());
    print("Syncing owner to MySQL: $uid / $email");

    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'firebase_uid': uid,
        'email': email,
        'nom': nom ?? '',
      }),
    );

    if (res.statusCode != 200) {
      print("Error ensureProprietaire API: ${res.statusCode} ${res.body}");
      // On ne throw pas forcément pour ne pas bloquer le login, mais on logge
    } else {
      print("Owner sync success: ${res.body}");
    }
  }
}

/// ============================================================================
/// PROVIDER RIVERPOD
/// ============================================================================
final adminRepositoryProvider =
Provider<AdminRepositoryMySql>((ref) => AdminRepositoryMySql());
