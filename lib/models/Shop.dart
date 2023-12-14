import 'Product.dart';

class Shop {
  String? id;
  String? _name;
  String? _phn_number;
  List<String>? _img_token;
  DateTime? _opening_time;
  DateTime? _closing_time;
  String? _about;
  String? _phonepinID;
  String? _usersID;
  String? _shopcategoryID;
  List<Product>? _ProductsShop;
  // List<UserShopReview>? _UserShopReviews;
  double? _lon;
  double? _lat;
  String? _phy_address;
  // List<UserShopFavourite>? _UserShopFavourites;
  String? _url;
  double? _rating;
  String? _manager;
  DateTime? _license_renewed_on;
  DateTime? _license_expiry_date;
  String? _currency_type;
  DateTime? _created_on;
  bool? _is_deleted;
  bool? _is_active;
  DateTime? _createdAt;
  DateTime? _updatedAt;

  Shop({
    this.id,
    String? name,
    String? phnNumber,
    List<String>? imgToken,
    DateTime? openingTime,
    DateTime? closingTime,
    String? about,
    String? phonePinID,
    String? usersID,
    String? shopcategoryID,
    List<Product>? ProductsShop,
    double? lon,
    double? lat,
    String? phyAddress,
    // List<UserShopFavourite>? _UserShopFavourites;
    String? url,
    double? rating,
    String? manager,
    DateTime? license_renewed_on,
    DateTime? license_expiry_date,
    String? currency_type,
    DateTime? createdOn,
    bool? isDeleted,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    _name = name;
    _phn_number = phnNumber;
    _img_token = imgToken;
    _opening_time = openingTime;
    _closing_time = closingTime;
    _about = about;
    _phonepinID = phonePinID;
    _usersID = usersID;
    _shopcategoryID = shopcategoryID;
    _ProductsShop = ProductsShop;
    _lon = lon;
    _lat = lat;
    _phy_address = phyAddress;
    // List<UserShopFavourite>? _UserShopFavourites;
    _url = url;
    _rating = rating;
    _manager = manager;
    _license_renewed_on = license_renewed_on;
    _license_expiry_date = license_expiry_date;
    _currency_type = currency_type;
    _created_on = createdOn;
    _is_deleted = isDeleted;
    _is_active = isActive;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  @override
  String? getId() {
    return id;
  }

  String? get name {
    return _name;
  }

  String? get phn_number {
    return _phn_number;
  }

  List<String>? get img_token {
    return _img_token;
  }

  DateTime? get opening_time {
    return _opening_time;
  }

  DateTime? get closing_time {
    return _closing_time;
  }

  String? get about {
    return _about;
  }

  String? get phonepinID {
    return _phonepinID;
  }

  String? get usersID {
    return _usersID;
  }

  String? get shopcategoryID {
    return _shopcategoryID;
  }

  List<Product>? get ProductsShop {
    return _ProductsShop;
  }

  // List<UserShopReview>? get UserShopReviews {
  //   return _UserShopReviews;
  // }

  double? get lon {
    return _lon;
  }

  double? get lat {
    return _lat;
  }

  String? get phy_address {
    return _phy_address;
  }

  String? get url {
    return _url;
  }

  double? get rating {
    return _rating;
  }

  String? get manager {
    return _manager;
  }

  //fetching Shop Details index wise
  static Shop IndexData(i) {
    //code to iterator Product index wise
    return Shop();
  }

  static Shop fromJson(Map<String, dynamic> data) {
    return Shop(
      id: data['id'],
      name: data['name'],
      phnNumber: data['phone_number'],
      imgToken: data['image'],
      openingTime: data['opening_time'],
      closingTime: data['closing_time'],
      about: data['desc'],
      phonePinID: data['phonePinId'],
      usersID: data['Customers'],
      shopcategoryID: data['ShopCategory'],
      ProductsShop: data['products'],
      lon: data['longitude'],
      lat: data['latitude'],
      phyAddress: data['address'],
      // List<UserShopFavourite>? _UserShopFavourites;
      url: data['url'],
      rating: data['rating'],
      manager: data['Manager'],
      license_renewed_on: data['subscription']['subcription_subcribed_date'],
      license_expiry_date: data['subscription']['subcription_expiry_date'],
      currency_type: data['currencyType'],
      createdOn: data[''],
      isDeleted: data[''],
      isActive: data[''],
      createdAt: data[''],
      updatedAt: data[''],
    );
  }
}
