import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:multi_store_ecommerce_app/models/ProductDealType.dart';

ProductDealType? _dealTypeFromName(String? name) {
  if (name == null) return null;
  for (final ProductDealType type in ProductDealType.values) {
    if (type.name == name) return type;
  }
  return null;
}

class Product {
  String? id;
  String? _barcode;
  String? _image;
  String? _name;
  double? _mrp;
  double? _price;
  double? _discount;
  String? _quantity;
  String? _count;
  String? _description;
  String? _category;
  String? _currency_type;
  String? _img_token;
  String? _shop_id;
  ProductDealType? _deal_type;
  DateTime? _expires_on;
  DateTime? _available_from;
  DateTime? _created_on;
  bool _isPublished = true;

  Product({
    this.id,
    String? barcode,
    String? image,
    String? name,
    double? mrp,
    double? price,
    double? discount,
    String? quantity,
    String? count,
    String? description,
    String? category,
    String? currency_type,
    String? img_token,
    String? shop_id,
    ProductDealType? deal_type,
    DateTime? expires_on,
    DateTime? available_from,
    DateTime? created_on,
    bool isPublished = true,
  }) {
    _barcode = barcode;
    _image = image;
    _name = name;
    _mrp = mrp;
    _price = price;
    _discount = discount;
    _quantity = quantity;
    _count = count;
    _description = description;
    _category = category;
    _currency_type = currency_type;
    _img_token = img_token;
    _deal_type = deal_type;
    _expires_on = expires_on;
    _available_from = available_from;
    _created_on = created_on;
    _shop_id = shop_id;
    _isPublished = isPublished;
  }

  double? get price {
    return _price;
  }

  /// The merchant's original/reference price - the amount shown struck
  /// through when it's higher than [price] (the actual, currently-charged
  /// amount). Parsed from Firestore's `mrp` field since it first landed in
  /// `fromJson`, but never exposed until now.
  double? get mrp {
    return _mrp;
  }

  String? get name {
    return _name;
  }

  DateTime? get available_from {
    return _available_from;
  }

  get image {
    return _image;
  }

  @override
  String? getId() {
    return id;
  }

  String? get barcode {
    return _barcode;
  }

  String? get productDescription {
    return _description;
  }

  ProductDealType? get deal_type {
    return _deal_type;
  }

  DateTime? get expires_on {
    return _expires_on;
  }

  String? get img_token {
    return _img_token;
  }

  String? get shop_id {
    return _shop_id;
  }

  String? get currency_type {
    return _currency_type;
  }

  String? get category {
    return _category;
  }

  DateTime? get created_on {
    return _created_on;
  }

  double? get discount {
    return _discount;
  }

  /// Mirrors the admin panel's `isPublished` flag. Defaults to true (most
  /// existing products predate this field and have never set it - treating
  /// a missing flag as "hidden" would wipe out the entire live catalog).
  bool get isPublished {
    return _isPublished;
  }

//fetching product index wise
  static Product IndexData(i) {
    //code to iterator Product index wise
    return Product(
        barcode: '',
        category: '',
        count: "0",
        description: '',
        image: '',
        mrp: 0,
        name: '',
        price: 0,
        quantity: '0',
        id: '');
  }

  static Product fromJson(Map<String, dynamic> data) {
    Product tempProduct = Product(
        barcode: '',
        category: '',
        count: "0",
        description: '',
        image: '',
        mrp: 0,
        name: '',
        price: 0,
        quantity: '0',
        id: '');
    print("Converted snapshot data into Map");
    print(data);
    // Print datatype of each value in the map
    data.forEach((key, value) {
      print('Datatype of $key: ${value.runtimeType}');
    });
    String barcode1 =
        data['barcode'] is int ? data['barcode'].toString() : data['barcode'];
    String quantity1 = data['quantity'] is int
        ? data['quantity'].toString()
        : (data['quantity']?.toString() ?? '');
    try {
      tempProduct = Product(
          price: (data['price'] as num?)?.toDouble() ?? 0.0,
          mrp: (data['mrp'] as num?)?.toDouble() ?? 0.0,
          discount: (data['discount'] as num?)?.toDouble(),
          barcode: barcode1,
          shop_id: data['shopId'],
          description: data['description'],
          category: data['category'],
          currency_type: data['currencyType'],
          deal_type: _dealTypeFromName(data['dealType'] as String?),
          available_from: (data['availableFrom'] as Timestamp?)?.toDate(),
          expires_on: (data['expiresOn'] as Timestamp?)?.toDate(),
          created_on: (data['createdOn'] as Timestamp?)?.toDate(),
          isPublished: data['isPublished'] != false,
          quantity: quantity1,
          count: quantity1,
          image: data['image'],
          name: data['name'],
          id: data['barcode'].toString());
      print("Product detail added: ${tempProduct.barcode}");
    } catch (e, stackTrace) {
      print('Error parsing product data: $e\n$stackTrace');
      // Handle the error or rethrow if necessary
      rethrow;
    }
    return tempProduct;
  }
}
