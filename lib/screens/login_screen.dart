// ============================================================================
// FICHIER : lib/screens/login_screen.dart (Connexion + Inscription combinées)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

import '../repositories/auth_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool _isLoginMode = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  /// Récupère le rôle Firestore dans users/{uid}.role
  /// Retourne 'user' par défaut si doc/champ absent.
  Future<String> _getRole(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get()
        .timeout(const Duration(seconds: 10));

    if (!doc.exists) return 'user';

    final data = doc.data();
    final role = data?['role'];

    if (role is String && role.trim().isNotEmpty) {
      return role.trim();
    }
    return 'user';
  }

  Future<void> _submit() async {
    print("DEBUG: _submit called");
    
    // 1) Validation
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      print("DEBUG: Validation failed");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez corriger les erreurs (champs rouges)")),
      );
      return;
    }
    print("DEBUG: Validation success");

    // 2) Loading
    setState(() => _isLoading = true);

    try {
      final authRepo = ref.read(authRepositoryProvider);

      print("DEBUG: Starting Auth...");
      // 3) Auth
      if (_isLoginMode) {
        await authRepo.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        print("DEBUG: SignIn complete");
      } else {
        await authRepo.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          fullName: _fullNameController.text.trim(),
        );
      }

      // 4) Utilisateur courant
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("Utilisateur null après authentification.");
      }

      // 5) Rôle Firestore
      final roleStr = await _getRole(user.uid);

      // 6) Toujours vérifier mounted après await
      if (!mounted) return;

      // (Optionnel) debug snack
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ Connecté • rôle = $roleStr"),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );

      // 7) Redirection (pas de Future.delayed => pas de warning async gap)
      final target = (roleStr == 'admin')
          ? '/admin'
          : (roleStr == 'proprietaire')
          ? '/profilProprio'
          : '/home';

      context.go(target);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ ${e.code}: ${e.message ?? ''}"),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLoginMode ? 'Connexion' : 'Inscription'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_isLoginMode) ...[
                  TextFormField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(labelText: 'Nom complet'),
                    validator: (value) {
                      final v = (value ?? '').trim();
                      if (v.isEmpty) return 'Veuillez entrer votre nom.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    final v = (value ?? '').trim();
                    if (v.isEmpty) return 'Veuillez entrer votre email.';
                    if (!v.contains('@')) return 'Email invalide.';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Mot de passe'),
                  obscureText: true,
                  validator: (value) {
                    final v = (value ?? '').trim();
                    if (v.length < 6) {
                      return 'Le mot de passe doit faire au moins 6 caractères.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  onPressed: _submit,
                  child: Text(_isLoginMode ? 'Se connecter' : "S'inscrire"),
                ),

                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => setState(() => _isLoginMode = !_isLoginMode),
                  child: Text(
                    _isLoginMode
                        ? "Pas de compte ? S'inscrire"
                        : "Déjà un compte ? Se connecter",
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
