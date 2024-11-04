class Magazines {
  String? id;
  String? _title;
  String? _website_url;
  String? thumbnail;
  DateTime? _uploaded_on;
  DateTime? offer_ends_on;
  List<String>? _img_tokens;

  Magazines.ierator(i) {
    //code to iterator magazines index wise
  }

  @override
  String? getId() {
    return id;
  }

  String? get title {
    return _title;
  }

  DateTime? get uploaded_on {
    return _uploaded_on;
  }

  String? get website_url {
    return _website_url;
  }

  List<String>? get img_tokens {
    return _img_tokens;
  }

  static Magazines? fromJson(magazine) {
    return null;
  }
}
