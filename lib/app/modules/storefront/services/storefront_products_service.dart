import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../../models/Product.dart';

/// Product queries for storefront sections. Every query here is scoped to
/// one `shopId` up front (never an unscoped `Products` read filtered
/// client-side), matching `DataService.getProductsByShopID`'s existing
/// pattern.
class StorefrontProductsService {
  static const String _collection = 'Products';

  List<Product> _parseDocs(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final List<Product> products = [];
    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in docs) {
      try {
        final Product product = Product.fromJson(doc.data());
        if (product.isPublished) products.add(product);
      } catch (e) {
        Get.log('StorefrontProductsService: skipping malformed product ${doc.id}: $e');
      }
    }
    return products;
  }

  Future<List<Product>> getByShopId(String shopId, {int? limit}) async {
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection(_collection)
          .where('shopId', isEqualTo: shopId);
      if (limit != null) query = query.limit(limit);
      final QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();
      return _parseDocs(snapshot.docs);
    } catch (e) {
      Get.log('StorefrontProductsService.getByShopId failed: $e');
      return [];
    }
  }

  /// New Arrivals - most-recently-created products for this shop.
  Future<List<Product>> getNewArrivals(String shopId, {int limit = 8}) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance
          .collection(_collection)
          .where('shopId', isEqualTo: shopId)
          .orderBy('created_on', descending: true)
          .limit(limit)
          .get();
      return _parseDocs(snapshot.docs);
    } catch (e) {
      // Falls back to an unordered read rather than an empty section if the
      // composite index for this orderBy isn't provisioned yet.
      Get.log('StorefrontProductsService.getNewArrivals falling back: $e');
      return getByShopId(shopId, limit: limit);
    }
  }

  /// Best Sellers - the real product schema has no sales-count signal yet,
  /// so this is a scoped, limited read (documented limitation, not a fake
  /// ranking) until that data exists.
  Future<List<Product>> getBestSellers(String shopId, {int limit = 8}) {
    return getByShopId(shopId, limit: limit);
  }

  /// Explicit product ids an admin picked (Featured/Product Grid/Carousel
  /// sections). Always re-filters by `shopId` too - never trusts that every
  /// id in a config actually belongs to this shop.
  Future<List<Product>> getByIds(String shopId, List<String> productIds) async {
    if (productIds.isEmpty) return [];
    try {
      final List<Product> results = [];
      // Firestore whereIn supports at most 30 values per query.
      for (int i = 0; i < productIds.length; i += 30) {
        final List<String> chunk =
            productIds.sublist(i, i + 30 > productIds.length ? productIds.length : i + 30);
        final QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance
            .collection(_collection)
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        results.addAll(
          _parseDocs(snapshot.docs)
              .where((Product p) => p.shop_id == shopId)
              .toList(),
        );
      }
      return results;
    } catch (e) {
      Get.log('StorefrontProductsService.getByIds failed: $e');
      return [];
    }
  }

  Future<List<String>> getDistinctCategories(String shopId, {int sampleLimit = 50}) async {
    final List<Product> products = await getByShopId(shopId, limit: sampleLimit);
    final List<String> categories = products
        .map((Product p) => p.category ?? '')
        .where((String c) => c.isNotEmpty)
        .toSet()
        .toList();
    return categories;
  }
}
