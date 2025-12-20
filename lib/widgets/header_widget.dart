import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/auth_provider.dart';

class HeaderWidget extends ConsumerStatefulWidget {
  const HeaderWidget({super.key});

  @override
  ConsumerState<HeaderWidget> createState() => _HeaderWidgetState();
}

class _HeaderWidgetState extends ConsumerState<HeaderWidget> {
  bool _isLoggingOut = false;

  Future<void> _logout(BuildContext context) async {
    if (_isLoggingOut) return;

    debugPrint("!!! LOGOUT_ACTION_TRIGGERED !!!");

    setState(() => _isLoggingOut = true);

    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Déconnecté"),
          duration: Duration(seconds: 1),
        ),
      );

      // Choisis l'une des 2 lignes :
      // 1) Aller vers login directement (simple)
      context.go('/login');

      // 2) OU laisser ton redirect GoRouter gérer (si tu as un redirect auth)
      // (dans ce cas, commente context.go('/login');)
    } catch (e) {
      debugPrint("ERROR_DURING_LOGOUT: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur déconnexion: $e")),
      );
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final authAsync = ref.watch(authStateChangesProvider);
    final user = authAsync.asData?.value;

    return Material(
      color: Colors.white,
      elevation: 2, // Légère ombre pour le détacher
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // === MENU ===
            IconButton(
              onPressed: () {
                debugPrint("MENU_CLICKED");
              },
              icon: const Icon(Icons.menu, color: Colors.grey),
              tooltip: "Menu",
            ),

            // === LOGO + TEXTE ===
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                      image: const DecorationImage(
                        image: AssetImage('assets/images/logo1.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      "SenImmo",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // === CONNEXION / DECONNEXION ===
            if (user == null)
              SizedBox(
                height: size.height * 0.045,
                child: ElevatedButton(
                  onPressed: () {
                    debugPrint("LOGIN_BUTTON_CLICKED");
                    context.go('/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Connexion",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              )
            else
              IconButton(
                onPressed: _isLoggingOut ? null : () => _logout(context),
                tooltip: "Déconnexion",
                icon: _isLoggingOut
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.logout,
                        color: Colors.redAccent,
                        size: 28,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
