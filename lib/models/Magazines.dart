class Magazines {
  DateTime? _uploaded_on;

  Magazines.ierator(i) {
    //code to iterator magazines index wise
  }
  DateTime? get uploaded_on {
    return _uploaded_on;
  }

  static Magazines? fromJson(magazine) {}
}
