import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../constants/order_status.dart';
import '../../../models/CartItem.dart';

/// Who the order is for and where it goes. Collected by CartController from
/// the signed-in user and the selected delivery address.
class OrderCustomer {
  final String uid;
  final String name;
  final String phone;
  final String address;
  final double? latitude;
  final double? longitude;

  const OrderCustomer({
    required this.uid,
    required this.name,
    required this.phone,
    required this.address,
    this.latitude,
    this.longitude,
  });
}

/// Shop id used for cart items that carry no shop (should not happen for
/// real products, but such an order must still land somewhere visible).
const String unknownShopId = 'unknown';

/// Splits a cart into one list per shop, keeping the cart's order. The
/// admin panel's order screens are scoped to one shop, so each shop gets its
/// own `OnlineOrders` document.
Map<String, List<CartItem>> groupCartByShop(Iterable<CartItem> items) {
  final Map<String, List<CartItem>> byShop = <String, List<CartItem>>{};
  for (final CartItem item in items) {
    final String key = (item.shopId ?? '').isEmpty ? unknownShopId : item.shopId!;
    byShop.putIfAbsent(key, () => <CartItem>[]).add(item);
  }
  return byShop;
}

/// The `OnlineOrders` document for one shop's share of the cart. Field
/// names match what the admin panel and rider app read (lib/models/Orders.dart
/// in the admin repo), so don't rename them here alone.
Map<String, dynamic> buildOrderData({
  required String orderId,
  required String shopId,
  required String? merchantId,
  required OrderCustomer customer,
  required List<CartItem> items,
}) {
  final double total = items.fold(0.0, (double sum, CartItem i) => sum + i.lineTotal);
  return <String, dynamic>{
    'id': orderId,
    'cartId': orderId,
    'shopId': shopId,
    'merchantId': merchantId,
    'customerUid': customer.uid,
    'name': customer.name,
    'phone': customer.phone,
    'address': customer.address,
    'latitude': customer.latitude,
    'longitude': customer.longitude,
    'pincode': '',
    'total': total,
    'itemCount': items.fold(0, (int sum, CartItem i) => sum + i.quantity),
    'currencyType': items.isEmpty ? '' : items.first.currencyType,
    'status': OrderStatus.placed,
    'paymentMethod': 'COD',
    'paymentStatus': 'pending',
    'deliveryMethod': 'delivery',
    'deliveryCharges': '0',
    'DateOfDelivery': null,
    'riderId': null,
    'riderName': null,
    'riderPhone': null,
    'dateOfOrder': FieldValue.serverTimestamp(),
    'booking': FieldValue.serverTimestamp(),
  };
}

/// One `Items` document (an order line).
Map<String, dynamic> buildOrderItemData(String orderId, CartItem item) => <String, dynamic>{
      'orderID': orderId,
      'productId': item.productId,
      'name': item.name,
      'image': item.image,
      'description': item.name,
      'pieces': item.quantity,
      'price': item.unitPrice,
      'total': item.lineTotal,
    };

/// Writes a cash-on-delivery order to Firestore. Kept apart from
/// CartController (which owns UI state, storage and toasts) so the write
/// path can be tested against a fake Firestore.
class OrderPlacer {
  final FirebaseFirestore firestore;

  OrderPlacer(this.firestore);

  /// Places one order per shop and returns the new order ids.
  ///
  /// Each shop's order document and its item lines go in a single batch, so
  /// a failure can never leave an order with no items behind. (Earlier code
  /// wrote the order first and the items in a second batch.)
  Future<List<String>> place({
    required List<CartItem> items,
    required OrderCustomer customer,
  }) async {
    final List<String> orderIds = <String>[];
    for (final MapEntry<String, List<CartItem>> shop in groupCartByShop(items).entries) {
      final DocumentReference<Map<String, dynamic>> orderRef =
          firestore.collection('OnlineOrders').doc();
      final String? merchantId = await _merchantIdFor(shop.key);

      final WriteBatch batch = firestore.batch();
      batch.set(
        orderRef,
        buildOrderData(
          orderId: orderRef.id,
          shopId: shop.key,
          merchantId: merchantId,
          customer: customer,
          items: shop.value,
        ),
      );
      for (final CartItem item in shop.value) {
        batch.set(firestore.collection('Items').doc(), buildOrderItemData(orderRef.id, item));
      }
      await batch.commit();
      orderIds.add(orderRef.id);
    }
    return orderIds;
  }

  /// Lets the merchant's admin panel find the order by owner uid as well as
  /// shopId. Best effort: a failed lookup must never block the order.
  Future<String?> _merchantIdFor(String shopId) async {
    if (shopId == unknownShopId) return null;
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await firestore.collection('Shops').doc(shopId).get();
      return doc.data()?['shopAdmin'] as String?;
    } catch (_) {
      return null;
    }
  }
}
