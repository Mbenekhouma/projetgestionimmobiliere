import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../repositories/auth_repository.dart';
import '../../screens/home_screen.dart';

class RegisterForm extends StatefulWidget {
  final TabController tabController;

  const RegisterForm({super.key, required this.tabController});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final prenomController = TextEditingController();
  final nomController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final AuthRepository _authRepository = AuthRepository();

  bool _obscurePass = true;
  bool _isLoading = false;

  @override
  void dispose() {
    prenomController.dispose();
    nomController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() => _isLoading = true);

    try {
      // 🔐 Création du compte Firebase Auth
      final user = await _authRepository.register(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (user == null || !mounted) return;

      // 🧾 Création du profil Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'prenom': prenomController.text.trim(),
        'nom': nomController.text.trim(),
        'email': emailController.text.trim(),
        'role': 'client', // 🔥 ROLE PAR DÉFAUT
        'createdAt': FieldValue.serverTimestamp(),
      });

      // ✅ Message succès EN HAUT
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "Compte créé avec succès",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(top: 20, left: 20, right: 20),
          duration: const Duration(seconds: 3),
        ),
      );

      // 🔁 Redirection
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "Erreur lors de l'inscription"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(top: 20, left: 20, right: 20),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color mainColor = Colors.indigo;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 30),
          const Icon(Icons.person_add, color: mainColor, size: 80),
          const SizedBox(height: 20),
          const Text(
            "Créer un compte",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: mainColor,
            ),
          ),
          const SizedBox(height: 30),

          TextField(
            controller: prenomController,
            decoration: InputDecoration(
              labelText: "Prénom",
              prefixIcon: const Icon(Icons.person, color: mainColor),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              filled: true,
              fillColor: mainColor.withOpacity(0.05),
            ),
          ),
          const SizedBox(height: 15),

          TextField(
            controller: nomController,
            decoration: InputDecoration(
              labelText: "Nom",
              prefixIcon: const Icon(Icons.person_outline, color: mainColor),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              filled: true,
              fillColor: mainColor.withOpacity(0.05),
            ),
          ),
          const SizedBox(height: 15),

          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: "Adresse e-mail",
              prefixIcon: const Icon(Icons.email_outlined, color: mainColor),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              filled: true,
              fillColor: mainColor.withOpacity(0.05),
            ),
          ),
          const SizedBox(height: 15),

          TextField(
            controller: passwordController,
            obscureText: _obscurePass,
            decoration: InputDecoration(
              labelText: "Mot de passe",
              prefixIcon: const Icon(Icons.lock_outline, color: mainColor),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePass ? Icons.visibility_off : Icons.visibility,
                  color: mainColor,
                ),
                onPressed: () {
                  setState(() => _obscurePass = !_obscurePass);
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              filled: true,
              fillColor: mainColor.withOpacity(0.05),
            ),
          ),
          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: mainColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: _isLoading ? null : _register,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "S'inscrire",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
            ),
          ),

          TextButton(
            onPressed: () {
              widget.tabController.animateTo(0);
            },
            child: const Text(
              "Déjà un compte ? Se connecter",
              style: TextStyle(color: mainColor),
            ),
          ),
        ],
      ),
    );
  }
}
