import 'Product.dart';

class Shop {
  String? id;
  String? _name;
  String? _phn_number;
  List<String>? _img_token;
  String? _opening_time;
  String? _closing_time;
  String? _about;
  String? _phonepinID;
  String? _usersID;
  String? _shopcategoryID;
  String? _city;
  List<Product>? _ProductsShop;
  // List<UserShopReview>? _UserShopReviews;
  double? _lon;
  double? _lat;
  String? _phy_address;
  // List<UserShopFavourite>? _UserShopFavourites;
  String? _url;
  String? _rating;
  String? _manager;
  // URL-safe storefront slug (Firestore field `storeCode`, reserved via the
  // `StoreCodes` collection by the Admin App) - null until a merchant
  // claims one, so StoreResolver falls back to treating the raw shop
  // document id as the slug.
  String? _store_code;
  // Firebase Auth uid of the shop's owner (Firestore field `shopAdmin`) -
  // used to stamp `merchantId` on orders placed through this shop's
  // storefront.
  String? _shop_admin;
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
    String? openingTime,
    String? closingTime,
    String? about,
    String? phonePinID,
    String? usersID,
    String? shopcategoryID,
    String? city,
    List<Product>? ProductsShop,
    double? lon,
    double? lat,
    String? phyAddress,
    // List<UserShopFavourite>? _UserShopFavourites;
    String? url,
    String? rating,
    String? manager,
    String? storeCode,
    String? shopAdmin,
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
    _city = city;
    _ProductsShop = ProductsShop;
    _lon = lon;
    _lat = lat;
    _phy_address = phyAddress;
    // List<UserShopFavourite>? _UserShopFavourites;
    _url = url;
    _rating = rating;
    _manager = manager;
    _store_code = storeCode;
    _shop_admin = shopAdmin;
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

  String? get opening_time {
    return _opening_time;
  }

  String? get closing_time {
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

  String? get city {
    return _city;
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

  String? get rating {
    return _rating;
  }

  String? get manager {
    return _manager;
  }

  String? get storeCode {
    return _store_code;
  }

  String? get shopAdmin {
    return _shop_admin;
  }

  /// Defaults to true when the field is absent - an unrecognized/missing
  /// status should never block a storefront that would otherwise work.
  bool get isActive {
    return _is_active ?? true;
  }

  //fetching Shop Details index wise
  static Shop IndexData(i) {
    //code to iterator Product index wise
    return Shop();
  }

  static Shop fromJson(Map<String, dynamic> data) {
    print("Converted snapshot data into Map");
    print(data);

    // Combine the opening_time and closing_time strings with a dummy date
    Shop tempShop = Shop(
      // Newer Admin App documents use `id` instead of `ShopId`, and
      // `imgToken` (a single URL string, not a list) instead of `image` -
      // both schemas are live in the same collection, so every field here
      // has to tolerate either shape rather than assume the older one.
      id: (data['ShopId'] as String?) ?? data['id'] as String?,
      name: data['name'],
      phnNumber: data['phone_number'],
      imgToken: _parseImageTokens(data['image'] ?? data['imgToken']),
      openingTime: data['opening_time'],
      closingTime: data['closing_time'],
      about: data['desc'],
      phonePinID: data['phonePinId'],
      usersID: '',
      shopcategoryID: data['ShopCategory'],
      city: data['City'],
      ProductsShop: <Product>[],
      lon: _parseCoordinate(data['lon'] ?? data['longitude']),
      lat: _parseCoordinate(data['lat'] ?? data['latitude']),
      phyAddress: data['address'],
      // List<UserShopFavourite>? _UserShopFavourites;
      url: data['url'],
      rating: data['rating']?.toString(),
      manager: data['Manager'],
      storeCode: data['storeCode'],
      shopAdmin: data['shopAdmin'],
      license_renewed_on: DateTime(2023),
      license_expiry_date: DateTime(2023),
      currency_type: data['currencyType'],
      createdOn: DateTime(2023),
      isDeleted: data['isactive'],
      isActive: data['isactive'],
      createdAt: DateTime(2023),
      updatedAt: DateTime(2023),
    );
    print("here is shop");
    print(tempShop);
    return tempShop;
  }

  /// Older/seed data stores lat/lng as numbers, numeric strings, or (for a
  /// handful of never-filled-in rows) the literal placeholder text
  /// "latitude"/"logitude" - that last case must parse to null rather than
  /// throw, or every nearby-shop distance calculation would crash on it.
  static double? _parseCoordinate(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Accepts either schema's image field - a single URL string (`image` or
  /// `imgToken`) or an actual list - and always returns a list with no null
  /// entries. A bare `[value]` literal used to throw "type 'Null' is not a
  /// subtype of type 'String'" (aborting the ENTIRE shops query, not just
  /// this one shop) whenever a document had neither field set.
  static List<String> _parseImageTokens(dynamic value) {
    if (value is String && value.isNotEmpty) return [value];
    if (value is List) return value.whereType<String>().where((s) => s.isNotEmpty).toList();
    return const [];
  }
}
