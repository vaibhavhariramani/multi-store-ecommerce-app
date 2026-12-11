import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_ecommerce_app/app/modules/cart/order_placer.dart';
import 'package:multi_store_ecommerce_app/constants/order_status.dart';
import 'package:multi_store_ecommerce_app/models/CartItem.dart';

const OrderCustomer customer = OrderCustomer(
  uid: 'cust-1',
  name: 'Asha',
  phone: '+91-9876543210',
  address: '12 MG Road',
  latitude: 12.97,
  longitude: 77.59,
);

CartItem item(String id, String? shop, double price, int qty, {double? discount}) => CartItem(
      productId: id,
      name: 'Product $id',
      price: price,
      discount: discount,
      currencyType: 'INR',
      shopId: shop,
      quantity: qty,
    );

void main() {
  group('groupCartByShop', () {
    test('splits by shop and keeps cart order', () {
      final Map<String, List<CartItem>> groups = groupCartByShop(<CartItem>[
        item('a', 's1', 10, 1),
        item('b', 's2', 10, 1),
        item('c', 's1', 10, 1),
      ]);
      expect(groups.keys, <String>['s1', 's2']);
      expect(groups['s1']!.map((CartItem i) => i.productId), <String>['a', 'c']);
    });

    test('puts items without a shop under the unknown bucket', () {
      final Map<String, List<CartItem>> groups =
          groupCartByShop(<CartItem>[item('a', null, 1, 1), item('b', '', 1, 1)]);
      expect(groups.keys, <String>[unknownShopId]);
      expect(groups[unknownShopId], hasLength(2));
    });
  });

  group('OrderPlacer', () {
    late FakeFirebaseFirestore db;
    setUp(() async {
      db = FakeFirebaseFirestore();
      await db.collection('Shops').doc('s1').set(<String, dynamic>{'shopAdmin': 'merchant-1'});
    });

    test('creates one COD order with its items for a single-shop cart', () async {
      final List<String> ids = await OrderPlacer(db).place(
        items: <CartItem>[item('a', 's1', 60, 2, discount: 50), item('b', 's1', 20, 1)],
        customer: customer,
      );

      expect(ids, hasLength(1));
      final Map<String, dynamic> order =
          (await db.collection('OnlineOrders').doc(ids.single).get()).data()!;
      expect(order['id'], ids.single);
      expect(order['shopId'], 's1');
      expect(order['merchantId'], 'merchant-1');
      expect(order['customerUid'], 'cust-1');
      expect(order['status'], OrderStatus.placed);
      expect(order['paymentMethod'], 'COD');
      expect(order['total'], 120); // 2 x 50 (discounted) + 1 x 20
      expect(order['itemCount'], 3);
      expect(order['dateOfOrder'], isA<Timestamp>());

      final QuerySnapshot<Map<String, dynamic>> lines =
          await db.collection('Items').where('orderID', isEqualTo: ids.single).get();
      expect(lines.docs, hasLength(2));
      final Map<String, dynamic> lineA =
          lines.docs.firstWhere((d) => d['productId'] == 'a').data();
      expect(lineA['pieces'], 2);
      expect(lineA['price'], 50);
      expect(lineA['total'], 100);
    });

    test('splits a multi-shop cart into one order per shop', () async {
      final List<String> ids = await OrderPlacer(db).place(
        items: <CartItem>[item('a', 's1', 10, 1), item('b', 's2', 30, 2)],
        customer: customer,
      );

      expect(ids, hasLength(2));
      final QuerySnapshot<Map<String, dynamic>> orders =
          await db.collection('OnlineOrders').where('customerUid', isEqualTo: 'cust-1').get();
      final Map<String, Map<String, dynamic>> byShop = <String, Map<String, dynamic>>{
        for (final QueryDocumentSnapshot<Map<String, dynamic>> d in orders.docs)
          d['shopId'] as String: d.data(),
      };
      expect(byShop.keys.toSet(), <String>{'s1', 's2'});
      expect(byShop['s1']!['total'], 10);
      expect(byShop['s2']!['total'], 60);
      // s2 has no Shops document: the order still goes through.
      expect(byShop['s2']!['merchantId'], isNull);
    });

    test('places nothing for an empty cart', () async {
      final List<String> ids = await OrderPlacer(db).place(items: <CartItem>[], customer: customer);
      expect(ids, isEmpty);
      expect((await db.collection('OnlineOrders').get()).docs, isEmpty);
    });
  });
}

