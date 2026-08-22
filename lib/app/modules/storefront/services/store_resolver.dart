import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

/// Resolves a `/store/:storeCode` URL segment to a Shops document id.
///
/// Only ever looks up the one code the visitor asked for - never loads the
/// full `Shops` or `StoreCodes` collection.
class StoreResolver {
  static const String _storeCodesCollection = 'StoreCodes';
  static const String _shopsCollection = 'Shops';

  Future<String?> resolveStoreCode(String code) async {
    if (code.isEmpty) return null;

    try {
      final DocumentSnapshot<Map<String, dynamic>> codeDoc = await FirebaseFirestore
          .instance
          .collection(_storeCodesCollection)
          .doc(code)
          .get();
      if (codeDoc.exists) {
        final dynamic shopId = codeDoc.data()?['shopId'];
        if (shopId is String && shopId.isNotEmpty) return shopId;
      }
    } catch (e) {
      Get.log('StoreResolver: StoreCodes lookup failed for "$code": $e');
    }

    // No shop has claimed a storeCode slug yet (the Admin App's "Store URL"
    // screen isn't shipped) - fall back to treating the segment as a literal
    // Shops document id, so /store/:storeCode is testable today and forward
    // compatible once slugs exist.
    try {
      final DocumentSnapshot<Map<String, dynamic>> shopDoc = await FirebaseFirestore
          .instance
          .collection(_shopsCollection)
          .doc(code)
          .get();
      if (shopDoc.exists) return code;
    } catch (e) {
      Get.log('StoreResolver: Shops fallback lookup failed for "$code": $e');
    }

    return null;
  }
}
