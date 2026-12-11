import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_ecommerce_app/models/CartItem.dart';

void main() {
  group('CartItem', () {
    test('uses the offer price when there is one', () {
      final item = CartItem(productId: 'p1', name: 'Atta', price: 299, discount: 265, quantity: 2);
      expect(item.unitPrice, 265);
      expect(item.lineTotal, 530);
    });

    test('falls back to the list price without an offer', () {
      final item = CartItem(productId: 'p2', name: 'Chai', price: 135, quantity: 3);
      expect(item.unitPrice, 135);
      expect(item.lineTotal, 405);
    });

    test('survives a JSON round trip', () {
      final item = CartItem(
        productId: 'p3',
        name: 'Desi Ghee 500 ml',
        price: 360,
        discount: 335,
        image: 'https://example.com/ghee.jpg',
        currencyType: 'INR',
        shopId: 'shop-1',
        quantity: 4,
      );
      final copy = CartItem.fromJson(item.toJson());
      expect(copy.toJson(), item.toJson());
    });

    test('reads loose JSON safely', () {
      final item = CartItem.fromJson({'productId': 'p4', 'price': 50});
      expect(item.name, '');
      expect(item.price, 50.0);
      expect(item.quantity, 1);
      expect(item.discount, isNull);
    });
  });
}
