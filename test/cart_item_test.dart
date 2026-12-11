import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_ecommerce_app/models/CartItem.dart';
import 'package:multi_store_ecommerce_app/models/Product.dart';

void main() {
  group('CartItem', () {
    test('uses the discounted price when there is one', () {
      final CartItem item = CartItem(productId: 'p1', name: 'Milk', price: 60, discount: 50, quantity: 3);
      expect(item.unitPrice, 50);
      expect(item.lineTotal, 150);
    });

    test('falls back to the list price without a discount', () {
      final CartItem item = CartItem(productId: 'p1', name: 'Milk', price: 60, quantity: 2);
      expect(item.unitPrice, 60);
      expect(item.lineTotal, 120);
    });

    test('survives a JSON round trip (cart persistence)', () {
      final CartItem original = CartItem(
        productId: 'p1',
        name: 'Bread',
        price: 40,
        discount: 35,
        image: 'https://example.com/bread.png',
        currencyType: 'INR',
        shopId: 'shop-a',
        quantity: 4,
      );
      final CartItem copy = CartItem.fromJson(original.toJson());
      expect(copy.toJson(), original.toJson());
    });

    test('reads old or partial stored JSON without crashing', () {
      final CartItem item = CartItem.fromJson(<String, dynamic>{'productId': 'p9', 'price': 10});
      expect(item.name, '');
      expect(item.quantity, 1);
      expect(item.shopId, isNull);
      expect(item.lineTotal, 10);
    });

    test('snapshots a Product, falling back to barcode for the id', () {
      final Product product = Product(
        barcode: '8901',
        name: 'Rice',
        price: 99,
        currency_type: 'INR',
        shop_id: 'shop-b',
      );
      final CartItem item = CartItem.fromProduct(product, quantity: 2);
      expect(item.productId, '8901');
      expect(item.shopId, 'shop-b');
      expect(item.lineTotal, 198);
    });
  });
}
