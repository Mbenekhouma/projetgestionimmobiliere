import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BottomNavbarWidget extends StatelessWidget {
  final String activeTab;
  final FocusNode? searchFocusNode;
  final bool hasSearchBar;

  const BottomNavbarWidget({
    super.key,
    required this.activeTab,
    this.searchFocusNode,
    this.hasSearchBar = false,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _getIndex(activeTab),
      selectedItemColor: Colors.indigo,
      unselectedItemColor: Colors.grey,

      onTap: (index) {
        final tab = _getTab(index);

        switch (tab) {
          case 'accueil':
            context.go('/home');
            break;

          case 'produits':
            context.go('/produits/vente');
            break;

          case 'recherche':
            _handleSearchTap(context);
            break;

          case 'profil':
            context.go('/profil');
            break;
        }
      },

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: "Accueil",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt_rounded),
          label: "Produits",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.search_rounded),
          label: "Recherche",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: "Profil",
        ),
      ],
    );
  }

  // =======================
  // LOGIQUE RECHERCHE
  // =======================
  void _handleSearchTap(BuildContext context) {
    if (hasSearchBar && searchFocusNode != null) {
      // ✅ La page possède déjà une recherche
      WidgetsBinding.instance.addPostFrameCallback((_) {
        searchFocusNode!.requestFocus();
      });
    } else {
      // ❌ Pas de recherche → retour accueil
      context.go('/home');

      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusScope.of(context).requestFocus(
          FocusNode(),
        );
      });
    }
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
        return 0;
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
