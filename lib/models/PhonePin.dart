import 'Shop.dart';
import 'Users.dart';

class PhonePin {
  final String id;
  final String? _country_name;
  final String? _abbr;
  final String? _pin;
  final List<Users>? _UsersPhnPin;
  final List<Shop>? _ShopPhonePin;

  @override
  String getId() {
    return id;
  }

  String? get country_name {
    return _country_name;
  }

  String? get abbr {
    return _abbr;
  }

  String? get pin {
    return _pin;
  }

  List<Users>? get UsersPhnPin {
    return _UsersPhnPin;
  }

  List<Shop>? get ShopPhonePin {
    return _ShopPhonePin;
  }

  const PhonePin._internal(
      {required this.id, country_name, abbr, pin, UsersPhnPin, ShopPhonePin})
      : _country_name = country_name,
        _abbr = abbr,
        _pin = pin,
        _UsersPhnPin = UsersPhnPin,
        _ShopPhonePin = ShopPhonePin;

  factory PhonePin(
      {String? id,
      String? country_name,
      String? abbr,
      String? pin,
      List<Users>? UsersPhnPin,
      List<Shop>? ShopPhonePin}) {
    return PhonePin._internal(
        id: id!,
        country_name: country_name,
        abbr: abbr,
        pin: pin,
        UsersPhnPin: UsersPhnPin != null
            ? List<Users>.unmodifiable(UsersPhnPin)
            : UsersPhnPin,
        ShopPhonePin: ShopPhonePin != null
            ? List<Shop>.unmodifiable(ShopPhonePin)
            : ShopPhonePin);
  }

  bool equals(Object other) {
    return this == other;
  }

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PhonePin &&
        id == other.id &&
        _country_name == other._country_name &&
        _abbr == other._abbr &&
        _pin == other._pin;
  }

  @override
  int get hashCode => toString().hashCode;

  @override
  String toString() {
    var buffer = new StringBuffer();

    buffer.write("PhonePin {");
    buffer.write("id=" + "$id" + ", ");
    buffer.write("country_name=" + "$_country_name" + ", ");
    buffer.write("abbr=" + "$_abbr" + ", ");
    buffer.write("pin=" + "$_pin");
    buffer.write("}");

    return buffer.toString();
  }

  PhonePin copyWith(
      {String? id,
      String? country_name,
      String? abbr,
      String? pin,
      List<Users>? UsersPhnPin,
      List<Shop>? ShopPhonePin}) {
    return PhonePin(
        id: id ?? this.id,
        country_name: country_name ?? this.country_name,
        abbr: abbr ?? this.abbr,
        pin: pin ?? this.pin,
        UsersPhnPin: UsersPhnPin ?? this.UsersPhnPin,
        ShopPhonePin: ShopPhonePin ?? this.ShopPhonePin);
  }
}
