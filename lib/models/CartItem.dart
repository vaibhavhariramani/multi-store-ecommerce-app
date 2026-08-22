import 'Product.dart';

/// A snapshot of a product at the moment it was added to cart, plus the
/// quantity requested. Stored as its own lightweight, JSON-serializable
/// model (rather than embedding [Product], which has no toJson) so the cart
/// can be persisted to disk and survive app restarts.
class CartItem {
  final String productId;
  final String name;
  final String? image;
  final double price;
  final double? discount;
  final String currencyType;
  final String? shopId;
  int quantity;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    this.image,
    this.discount,
    this.currencyType = '',
    this.shopId,
    this.quantity = 1,
  });

  double get unitPrice => discount ?? price;

  double get lineTotal => unitPrice * quantity;

  factory CartItem.fromProduct(Product product, {int quantity = 1}) {
    return CartItem(
      productId: product.id ?? product.barcode ?? '',
      name: product.name ?? '',
      price: product.price ?? 0.0,
      discount: product.discount,
      image: product.image?.toString(),
      currencyType: product.currency_type ?? '',
      shopId: product.shop_id,
      quantity: quantity,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'image': image,
        'price': price,
        'discount': discount,
        'currencyType': currencyType,
        'shopId': shopId,
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      image: json['image'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble(),
      currencyType: json['currencyType'] as String? ?? '',
      shopId: json['shopId'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}
