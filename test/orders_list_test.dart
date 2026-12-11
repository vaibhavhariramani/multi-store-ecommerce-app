import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_ecommerce_app/app/modules/cart/order_placer.dart';
import 'package:multi_store_ecommerce_app/app/modules/orders/controllers/orders_controller.dart';
import 'package:multi_store_ecommerce_app/models/CartItem.dart';

void main() {
  group('My Orders ordering', () {
    test('sorts newest first', () {
      final List<Map<String, dynamic>> orders = <Map<String, dynamic>>[
        <String, dynamic>{'id': 'old', 'dateOfOrder': Timestamp.fromMillisecondsSinceEpoch(1000)},
        <String, dynamic>{'id': 'new', 'dateOfOrder': Timestamp.fromMillisecondsSinceEpoch(3000)},
        <String, dynamic>{'id': 'mid', 'dateOfOrder': Timestamp.fromMillisecondsSinceEpoch(2000)},
      ]..sort(compareOrdersNewestFirst);
      expect(orders.map((Map<String, dynamic> o) => o['id']), <String>['new', 'mid', 'old']);
    });

    test('puts a just-placed order (timestamp still pending) on top', () {
      final List<Map<String, dynamic>> orders = <Map<String, dynamic>>[
        <String, dynamic>{'id': 'old', 'dateOfOrder': Timestamp.fromMillisecondsSinceEpoch(1000)},
        <String, dynamic>{'id': 'pending', 'dateOfOrder': null},
      ]..sort(compareOrdersNewestFirst);
      expect(orders.first['id'], 'pending');
    });
  });

  test('a placed order shows up in the customer\'s order query', () async {
    final FakeFirebaseFirestore db = FakeFirebaseFirestore();
    await OrderPlacer(db).place(
      items: <CartItem>[CartItem(productId: 'p', name: 'P', price: 5, shopId: 's1')],
      customer: const OrderCustomer(uid: 'me', name: 'Me', phone: '1', address: 'A'),
    );
    await OrderPlacer(db).place(
      items: <CartItem>[CartItem(productId: 'q', name: 'Q', price: 5, shopId: 's1')],
      customer: const OrderCustomer(uid: 'someone-else', name: 'X', phone: '2', address: 'B'),
    );

    // Same query OrdersController runs.
    final QuerySnapshot<Map<String, dynamic>> mine =
        await db.collection('OnlineOrders').where('customerUid', isEqualTo: 'me').get();
    expect(mine.docs, hasLength(1));
    expect(mine.docs.single['status'], 'placed');
  });
}
