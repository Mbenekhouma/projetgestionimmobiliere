import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseSessionStatus {
  final bool isLoggedIn;
  final String role; // "admin" ou "user"

  const FirebaseSessionStatus({
    required this.isLoggedIn,
    required this.role,
  });
}

final firebaseStatusProvider = FutureProvider<FirebaseSessionStatus>((ref) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    return const FirebaseSessionStatus(isLoggedIn: false, role: 'user');
  }

  // lire le rôle Firestore
  final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
  final role = (doc.data()?['role'] as String?) ?? 'user';

  return FirebaseSessionStatus(isLoggedIn: true, role: role);
});
