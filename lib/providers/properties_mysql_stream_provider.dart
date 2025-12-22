// ============================================================================
// FICHIER : lib/providers/properties_mysql_stream_provider.dart
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/property_model.dart';
import '../services/property_service.dart';

// ============================================================================
// CLASSE : Filtres pour les propriétés
// ============================================================================
class PropertyFilters {
  final String? search;
  final String? categorie; // vente ou location
  final String? type; // maison, studio ou appartement
  final String? statut;

  const PropertyFilters({
    this.search,
    this.categorie,
    this.type,
    this.statut,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is PropertyFilters &&
              runtimeType == other.runtimeType &&
              search == other.search &&
              categorie == other.categorie &&
              type == other.type &&
              statut == other.statut;

  @override
  int get hashCode =>
      search.hashCode ^
      categorie.hashCode ^
      type.hashCode ^
      statut.hashCode;
}

// ============================================================================
// PROVIDER : Stream de propriétés avec filtres - ✅ CORRIGÉ
// ============================================================================
final propertiesStreamProviderWithFilters = StreamProvider.autoDispose
    .family<List<PropertyModel>, PropertyFilters>((ref, filters) async* {
  final propertyService = PropertyService();

  print('🔄 Chargement initial des propriétés...');
  print('Filtres: categorie=${filters.categorie}, type=${filters.type}, search=${filters.search}');

  // ✅ CHARGE IMMÉDIATEMENT AU DÉMARRAGE
  try {
    final initialProperties = await propertyService.getProperties(
      search: filters.search,
      categorie: filters.categorie,
      type: filters.type,
      statut: filters.statut,
    );

    print('✅ ${initialProperties.length} propriétés chargées');
    yield initialProperties;
  } catch (error) {
    print('❌ Erreur chargement initial: $error');
    rethrow;
  }

  // ✅ PUIS RECHARGE TOUTES LES 10 SECONDES
  await for (final _ in Stream.periodic(const Duration(seconds: 10))) {
    try {
      print('🔄 Rechargement automatique...');
      final properties = await propertyService.getProperties(
        search: filters.search,
        categorie: filters.categorie,
        type: filters.type,
        statut: filters.statut,
      );

      print('✅ ${properties.length} propriétés rechargées');
      yield properties;
    } catch (error) {
      print('❌ Erreur rechargement: $error');
      // Continue le stream même en cas d'erreur
    }
  }
});

// ============================================================================
// PROVIDER : Stream simple sans filtres (pour la page d'accueil)
// ============================================================================
final propertiesStreamProvider =
StreamProvider.autoDispose<List<PropertyModel>>((ref) {
  final propertyService = PropertyService();

  // Charge immédiatement au démarrage
  return Stream.value(propertyService.getProperties())
      .asyncMap((future) => future)
      .handleError((error) {
    print('❌ Erreur stream: $error');
    throw error;
  });
});

// ============================================================================
// PROVIDER : Compte des propriétés par type (maison, appartement, studio)
// ============================================================================
final propertyCountsProvider = Provider.autoDispose<Map<String, int>>((ref) {
  final propertiesAsync = ref.watch(propertiesStreamProvider);
  
  return propertiesAsync.maybeWhen(
    data: (list) {
      final counts = {
        'maison': 0,
        'appartement': 0,
        'studio': 0,
      };
      for (var p in list) {
        final type = p.type.toLowerCase();
        if (counts.containsKey(type)) {
          counts[type] = (counts[type] ?? 0) + 1;
        }
      }
      return counts;
    },
    orElse: () => {
      'maison': 0,
      'appartement': 0,
      'studio': 0,
    },
  );
});

// ============================================================================
// 📝 NOTES D'UTILISATION
// ============================================================================
//
// UTILISATION DANS UN WIDGET :
// ----------------------------
//
// 1. Avec filtres (pour TotalListProduitScreen, CategoryScreen) :
//
//    final asyncProperties = ref.watch(
//      propertiesStreamProviderWithFilters(
//        PropertyFilters(
//          categorie: 'vente',
//          search: searchQuery,
//        ),
//      ),
//    );
//
//    asyncProperties.when(
//      loading: () => CircularProgressIndicator(),
//      error: (error, stack) => Text('Erreur: $error'),
//      data: (properties) => ListView(...),
//    );
//
// 2. Sans filtres (pour HomeScreen) :
//
//    final asyncProperties = ref.watch(propertiesStreamProvider);
//
//    asyncProperties.when(
//      loading: () => CircularProgressIndicator(),
//      error: (error, stack) => Text('Erreur: $error'),
//      data: (properties) => ListView(...),
//    );
//
// FORCER UN RECHARGEMENT :
// -----------------------
//
//    ref.invalidate(propertiesStreamProviderWithFilters(filters));
//
// ============================================================================