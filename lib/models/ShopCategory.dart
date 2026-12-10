import 'Shop.dart';

class ShopCategory {
  String? id; //remeber to make it non nullable
  String? _category_name;
  String? _image_token;
  List<Shop>? _ShopsCategory;

  ShopCategory(
      {this.id,
      String? category_name,
      String? image_token,
      List<Shop>? ShopsCategory}) {
    id = id;
    _category_name = category_name;
    _image_token = image_token;
    _ShopsCategory = ShopsCategory;
  }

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

  static ShopCategory fromJson(Map<String, dynamic> data) {
    print("Converted snapshot data into Map");
    print(data);
    return ShopCategory(
      id: data['id'],
      category_name: data['CategoryName'],
      image_token: data['CategoryPicture'],
      ShopsCategory: data['Shops'],
    );
  }
}
