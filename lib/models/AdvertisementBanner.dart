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

  AdvertisementBanner({
    this.id,
    String? imgUrl,
    String? description,
    String? linkUrl,
    double? lat,
    double? lon,
    String? area,
  }) {
    _img_token = imgUrl;
    _discription = description;
    _link_url = linkUrl;
    _lat = lat;
    _lon = lon;
    _area = area;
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

  /// City/region this banner is meant for (e.g. "Galway", "Jaipur") - null
  /// means it's shown everywhere, regardless of the customer's location.
  String? get area {
    return _area;
  }

  static AdvertisementBanner? fromJson(Map<String, dynamic> adBanner) {
    print("Fetched banner data looks like this: ${adBanner}  ");
    return AdvertisementBanner(
      id: adBanner['id'],
      imgUrl: adBanner['image'],
      // Was unconditionally "This is a test description for the banner"
      // regardless of what (if anything) was actually stored - showing
      // nothing when there's no real copy is better than showing a fake
      // placeholder in production.
      description: adBanner['description'] as String?,
      linkUrl: adBanner['link_url'] as String?,
      lat: (adBanner['latitude'] as num?)?.toDouble(),
      lon: (adBanner['longitude'] as num?)?.toDouble(),
      area: adBanner['area'] as String?,
    );
  }
}
