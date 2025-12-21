import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/admin_repository_mysql.dart';

/// Rôle utilisateur
enum UserRole { unknown, user, admin, proprietaire }

/// 🔐 Stream FirebaseAuth (user connecté / déconnecté)
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

/// 🔑 STREAM DU RÔLE UTILISATEUR (Firestore)
final userRoleStreamProvider = StreamProvider<UserRole>((ref) {
  final authAsync = ref.watch(authStateChangesProvider);
  final adminRepository = ref.watch(adminRepositoryProvider);

  return authAsync.when(
    data: (user) {
      // ✅ pas connecté => rôle "user" (public)
      if (user == null) return Stream.value(UserRole.unknown);

      return FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .map((snapshot) {
        final role = snapshot.data()?['role'];
        print("DEBUG: AuthProvider Stream received role: $role");
        
        if (role == 'admin') return UserRole.admin;
        if (role == 'proprietaire') {
             // Synchro MySQL
             adminRepository.ensureProprietaire(
               uid: user.uid,
               email: user.email ?? '',
               nom: user.displayName,
             );
             return UserRole.proprietaire;
        }
        return UserRole.user;
      });
    },
    loading: () => Stream.value(UserRole.unknown),
    error: (e, st) {
      print("Error fetching role: $e");
      return Stream.value(UserRole.user);
    },
  );
});

/// 👤 STREAM DONNÉES UTILISATEUR (Firestore)
/// Récupère le document users/{uid} en temps réel (pour fullName, etc.)
final userDataStreamProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final authAsync = ref.watch(authStateChangesProvider);

  return authAsync.when(
    data: (user) {
      if (user == null) return Stream.value(null);

      return FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .map((snapshot) => snapshot.data());
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});
