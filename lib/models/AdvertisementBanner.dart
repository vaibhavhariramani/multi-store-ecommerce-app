class AdvertisementBanner {
  String? id;
  String? _img_token;
  double? _lat;
  double? _lon;
  String? _discription;
  String? _link_url;
  String? _usersID;
  DateTime? _start_from;
  DateTime? _end_on;
  bool? _is_active;
  String? _area;

  AdvertisementBanner({this.id, String? imgUrl}) {
    id = id;
    _link_url = imgUrl;
    _discription = "This is a test description for the banner";
    _img_token = imgUrl;
  }

  @override
  String? getId() {
    return id;
  }

  String? get img_token {
    return _img_token;
  }

  double? get lat {
    return _lat;
  }

  double? get lon {
    return _lon;
  }

  String? get discription {
    return _discription;
  }

  String? get link_url {
    return _link_url;
  }

  String get usersID {
    try {
      return _usersID!;
    } catch (e) {
      throw e;
    }
  }

  DateTime? get start_from {
    return _start_from;
  }

  DateTime? get end_on {
    return _end_on;
  }

  bool? get is_active {
    return _is_active;
  }

  String? get area {
    return _area;
  }

  static AdvertisementBanner? fromJson(Map<String, dynamic> adBanner) {
    print("Fetched banner data looks like this: ${adBanner}  ");
    AdvertisementBanner tempBanner =
        AdvertisementBanner(id: adBanner['id'], imgUrl: adBanner['image']);
    return tempBanner;
  }
}
