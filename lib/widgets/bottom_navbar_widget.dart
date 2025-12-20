import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class BottomNavbarWidget extends ConsumerWidget {
  final String activeTab;
  final FocusNode? searchFocusNode;

  const BottomNavbarWidget({
    super.key,
    required this.activeTab,
    this.searchFocusNode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🔍 Observer le rôle de l'utilisateur
    final roleAsync = ref.watch(userRoleStreamProvider);
    final userRole = roleAsync.asData?.value ?? UserRole.unknown;
    final isAdmin = userRole == UserRole.admin;
    final isProprietaire = userRole == UserRole.proprietaire;

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      elevation: 8,
      currentIndex: _getIndex(activeTab),
      onTap: (index) {
        final tab = _getTab(index);

        switch (tab) {
          case 'accueil':
            context.go('/home');
            break;
          case 'produits':
            context.goNamed('produits', pathParameters: {'type': 'vente'});
            break;
          case 'recherche':
            context.goNamed('search');
            break;
          case 'profil':
            if (isAdmin) {
              context.goNamed('admin');
            } else if (isProprietaire) {
              context.goNamed('profilProprio');
            } else {
              context.goNamed('clientProfile');
            }
            break;
        }
      },
      selectedItemColor: Colors.indigo,
      unselectedItemColor: Colors.grey,
      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: "Accueil",
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.list_alt_rounded),
          label: "Produits",
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.search_rounded),
          label: "Recherche",
        ),
        BottomNavigationBarItem(
          icon: Icon(isAdmin ? Icons.dashboard : Icons.person_rounded),
          label: isAdmin ? "Admin" : "Profil",
        ),
      ],
    );
  }

  int _getIndex(String tab) {
    switch (tab) {
      case 'produits':
        return 1;
      case 'recherche':
        return 2;
      case 'profil':
        return 3;
      default:
        return 0; // Accueil
    }
  }

  String _getTab(int index) {
    switch (index) {
      case 1:
        return 'produits';
      case 2:
        return 'recherche';
      case 3:
        return 'profil';
      default:
        return 'accueil';
    }
  }
}