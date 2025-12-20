import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../widgets/header_widget.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/category_widget.dart';
import '../widgets/type_buttons_widget.dart';
import '../widgets/bottom_navbar_widget.dart';
import '../widgets/nos_produits_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String selectedType = 'vente';
  String selectedCategory = '';
  final FocusNode _searchFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    debugPrint("🔥 HomeScreen build() appelé");

    // ✅ IMPORTANT: écouter le stream auth (rebuild auto quand signOut)
    final authAsync = ref.watch(authStateChangesProvider);
    final user = authAsync.asData?.value; // User? (null si déconnecté)

    // Rôle (optionnel)
    final roleAsync = ref.watch(userRoleStreamProvider);
    final roleStr = roleAsync.when(
      data: (r) => r.name,
      loading: () => "loading...",
      error: (_, __) => "error",
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      body: SafeArea(
        child: ListView(
          children: [
            // ✅ DEBUG
            if (user != null)
              Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(8),
                child: Text(
                  "DEBUG: Logged as ${user.email}\nUID: ${user.uid}\nRole: $roleStr",
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),

            const HeaderWidget(),

            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/fond3.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
              child: Column(
                children: [
                  const Text(
                    "Trouvez votre bien idéal",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    "chez SenImmo",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SearchBarWidget(focusNode: _searchFocusNode),
                  const SizedBox(height: 16),
                  TypeButtonsWidget(
                    selectedType: selectedType,
                    onChange: (type) => setState(() => selectedType = type),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            CategoryWidget(
              selectedCategory: selectedCategory,
              onSelect: (id) {
                setState(() => selectedCategory = id);
                context.goNamed('category', pathParameters: {'category': id});
              },
            ),

            NosProduitsWidget(selectedType: selectedType),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavbarWidget(activeTab: 'accueil'),
    );
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }
}
