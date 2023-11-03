class UserShopFavourite {
  String id = '';
  String? _usersID;
  String? _shopID;

  @override
  String getId() {
    return id;
  }

  String? get usersID {
    return _usersID;
  }

  String? get shopID {
    return _shopID;
  }

  factory UserShopFavourite({String? id, String? usersID, String? shopID}) {
    return UserShopFavourite(id: id, usersID: usersID, shopID: shopID);
  }
}
