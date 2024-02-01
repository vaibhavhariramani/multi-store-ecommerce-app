part of 'app_pages.dart';
// DO NOT EDIT. This is code generated via package:get_cli/get_cli.dart

abstract class Routes {
  Routes._();
  static const SPLASH = _Paths.SPLASH;
  static const AUTHENTICATION = _Paths.AUTHENTICATION;
  static String AUTH_THEN(String afterSuccessfulLogin) =>
      '$AUTHENTICATION?then=${Uri.encodeQueryComponent(afterSuccessfulLogin)}';
  static const PICK_LOCATION = _Paths.PICK_LOCATION;
  static const ERROR = _Paths.ERROR;
  static const DASHBOARD = _Paths.DASHBOARD;
  static const SUB_MENU = _Paths.SUB_MENU;
  static const MAGAZINE_DETAILS = _Paths.MAGAZINE_DETAILS;
  static const HOME = _Paths.HOME;
  static const PROFILE = _Paths.PROFILE;
  static const DISCOUNT = _Paths.DISCOUNT;
  static const FAVORITES = _Paths.FAVORITES;
  static const MY_PROFILE = _Paths.MY_PROFILE;
  static const CHANGE_PASSWORD = _Paths.CHANGE_PASSWORD;
  static const NOTIFICATIONS = _Paths.NOTIFICATIONS;
  static const WEBVIEW = _Paths.WEB_VIEW;
  static const SHOP_DETAILS = _Paths.SHOP_DETAILS;
  static const PRODUCT_DETAILS = _Paths.PRODUCT_DETAILS;
  static const CART = _Paths.CART;
}

abstract class _Paths {
  _Paths._();
  static const SPLASH = '/splash';
  static const AUTHENTICATION = '/authentication';
  static const PICK_LOCATION = '/pick-location';
  static const ERROR = '/error';
  static const DASHBOARD = '/dashboard';
  static const SUB_MENU = '/sub-menu';
  static const MAGAZINE_DETAILS = '/magazine-details';
  static const HOME = '/home';
  static const PROFILE = '/profile';
  static const DISCOUNT = '/discount';
  static const FAVORITES = '/favorites';
  static const MY_PROFILE = '/my-profile';
  static const CHANGE_PASSWORD = '/change-password';
  static const NOTIFICATIONS = '/notifications';
  static const WEB_VIEW = '/web-view';
  static const SHOP_DETAILS = '/shop-details';
  static const PRODUCT_DETAILS = '/product-details';
  static const CART = '/cart';
}
