// ============================================================================
// FICHIER : lib/repositories/admin_repository.dart
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart'; // Pour Firebase.initializeApp
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/proprietaire_modele.dart';

class AdminRepository {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<List<Proprietaire>> fetchProprietaires() async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'proprietaire')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Proprietaire(
          id: doc.id, // ✅ ID Firestore (String)
          nom: data['nom'] ?? '',
          prenom: data['prenom'] ?? '',
          phone: data['phone'] ?? '',
          email: data['email'] ?? '',
          adresse: data['adresse'] ?? '',
        );
      }).toList();
    } catch (e) {
      print('Erreur fetchProprietaires: $e');
      throw Exception('Impossible de charger les propriétaires.');
    }
  }

  Future<void> addProprietaire({
    required String nom,
    required String prenom,
    required String phone,
    required String email,
    required String password, // ✅ Requis pour créer l'auth
    required String adresse,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Admin non connecté.');

    FirebaseApp? secondaryApp;
    try {
      // 1. Initialiser une app secondaire pour ne pas déconnecter l'admin
      // On utilise les options de l'app par défaut
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      // 2. Créer l'utilisateur via l'auth de l'app secondaire
      final userCredential = await FirebaseAuth.instanceFor(app: secondaryApp)
          .createUserWithEmailAndPassword(email: email, password: password);

      final newUid = userCredential.user!.uid;

      // 3. Créer le document dans Firestore (via l'instance principale, c'est OK)
      await _firestore.collection('users').doc(newUid).set({
        'nom': nom.trim(),
        'prenom': prenom.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'adresse': adresse.trim(),
        'role': 'proprietaire', // ✅ Rôle important
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': currentUser.uid,
      });

      // 4. Déconnexion de l'instance secondaire (important !)
      await FirebaseAuth.instanceFor(app: secondaryApp).signOut();

    } catch (e) {
      print('Erreur addProprietaire: $e');
      // Si l'erreur vient de FirebaseAuth (ex: email déjà utilisé), on la remonte
      rethrow;
    } finally {
      // 5. Supprimer l'app secondaire pour libérer les ressources
      await secondaryApp?.delete();
    }
  }

  Future<void> deleteProprietaire(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).delete();
    } catch (e) {
      print('Erreur deleteProprietaire: $e');
      throw Exception('Impossible de supprimer le propriétaire.');
    }
  }

  Future<void> updateProprietaire({
    required String uid,
    required String nom,
    required String prenom,
    required String phone,
    required String adresse,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'nom': nom.trim(),
        'prenom': prenom.trim(),
        'phone': phone.trim(),
        'adresse': adresse.trim(),
      });
    } catch (e) {
      print('Erreur updateProprietaire: $e');
      throw Exception('Impossible de modifier le propriétaire.');
    }
  }
}

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository();
});
