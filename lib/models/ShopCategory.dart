import 'Shop.dart';

class ShopCategory {
  String? id; //remeber to make it non nullable
  String? _category_name;
  String? _image_token;
  List<Shop>? _ShopsCategory;

  @override
  String? getId() {
    return id;
  }

  String? get category_name {
    return _category_name;
  }

  String? get image_token {
    return _image_token;
  }

  List<Shop>? get ShopsCategory {
    return _ShopsCategory;
  }
}
