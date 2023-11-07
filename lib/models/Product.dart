import 'package:vds_ecom/models/ProductDealType.dart';

class Product {
  String id;
  String barcode;
  String image;
  String name;
  double mrp;
  double price;
  double? discount;
  String quantity;
  int count;
  String description;
  String category;
  String? currency_type;
  String? _img_token;
  ProductDealType? deal_type;
  DateTime? expires_on;
  DateTime? available_from;

  Product(
      {required this.id,
      required this.barcode,
      required this.image,
      required this.name,
      required this.mrp,
      required this.price,
      required this.quantity,
      required this.count,
      required this.description,
      required this.category});

  @override
  String getId() {
    return id;
  }

  String? get img_token {
    return _img_token;
  }

//fetching product index wise
  static Product IndexData(i) {
    //code to iterator Product index wise
    return Product(
        barcode: '',
        category: '',
        count: 0,
        description: '',
        image: '',
        mrp: 0,
        name: '',
        price: 0,
        quantity: '',
        id: '');
  }

  static Product fromJson(i) {
    return Product(
        barcode: '',
        category: '',
        count: 0,
        description: '',
        image: '',
        mrp: 0,
        name: '',
        price: 0,
        quantity: '',
        id: '');
  }
}
