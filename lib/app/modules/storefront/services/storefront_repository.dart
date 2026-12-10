import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../../models/Shop.dart';
import '../../../../models/storefront/section_config.dart';
import '../../../../models/storefront/storefront_config.dart';
import '../../../../models/storefront/storefront_section.dart';

/// Loads exactly the two documents a storefront needs for one shop: the
/// `Shops/{shopId}` doc itself and its published storefront config. Never
/// reads `Shops/{shopId}/Storefront/draft` - that's owner/admin-only and has
/// no place in the public Client App.
class StorefrontRepository {
  static const String _shopsCollection = 'Shops';
  static const String _storefrontSubcollection = 'Storefront';
  static const String _publishedDoc = 'published';

  Future<Shop?> loadShop(String shopId) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await FirebaseFirestore.instance.collection(_shopsCollection).doc(shopId).get();
      if (!doc.exists) return null;
      return Shop.fromJson(doc.data()!);
    } catch (e) {
      Get.log('StorefrontRepository: failed to load shop $shopId: $e');
      return null;
    }
  }

  /// Returns null when the merchant has never published a storefront (a
  /// brand-new shop) - callers should fall back to [buildDefaultConfig]
  /// rather than treat this as an error.
  Future<StorefrontConfig?> loadPublishedConfig(String shopId) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc = await FirebaseFirestore.instance
          .collection(_shopsCollection)
          .doc(shopId)
          .collection(_storefrontSubcollection)
          .doc(_publishedDoc)
          .get();
      if (!doc.exists) return null;
      return StorefrontConfig.fromJson(doc.data());
    } catch (e) {
      Get.log('StorefrontRepository: failed to load published config for $shopId: $e');
      return null;
    }
  }

  /// A merchant who has never customized their storefront still gets a
  /// working homepage: categories, best sellers, and store info - all
  /// backed by existing per-shop queries, not a blank page.
  StorefrontConfig buildDefaultConfig() {
    return const StorefrontConfig(
      homepage: [
        StorefrontSection(
          id: 'default_category_grid',
          type: SectionType.categoryGrid,
          order: 0,
          enabled: true,
          config: CategoryGridSectionConfig(title: 'Shop by Category'),
        ),
        StorefrontSection(
          id: 'default_best_sellers',
          type: SectionType.bestSellers,
          order: 1,
          enabled: true,
          config: BestSellersSectionConfig(),
        ),
        StorefrontSection(
          id: 'default_store_information',
          type: SectionType.storeInformation,
          order: 2,
          enabled: true,
          config: StoreInformationSectionConfig(),
        ),
      ],
    );
  }
}
