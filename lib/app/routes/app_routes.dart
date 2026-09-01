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
  static const HOT_DEALS = _Paths.HOT_DEALS;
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
  static const PRODUCTS = _Paths.PRODUCTS;
  static const CATEGORIES = _Paths.CATEGORIES;
  static const ORDER_DETAILS = _Paths.ORDER_DETAILS;
  static const ORDERS = _Paths.ORDERS;
  static const SEARCH = _Paths.SEARCH;

  // Multi-tenant merchant storefronts - see lib/app/modules/storefront/.
  // SHOP_DETAILS above renders the exact same storefront home as STORE_HOME
  // (StorefrontBinding accepts either a `storeCode` or `shopId` path param) -
  // one implementation, reached by two URLs (marketplace deep link vs a
  // merchant's own branded /store/:storeCode once slugs exist).
  static const STORE_HOME = _Paths.STORE_HOME;
  static const STORE_PRODUCTS = _Paths.STORE_PRODUCTS;
  static const STORE_PRODUCT_DETAILS = _Paths.STORE_PRODUCT_DETAILS;
  static const STORE_CATEGORY = _Paths.STORE_CATEGORY;
  static const STORE_CART = _Paths.STORE_CART;
  static const STORE_PAGE = _Paths.STORE_PAGE;
}

abstract class _Paths {
  _Paths._();
  static const SPLASH = '/splash';
  static const AUTHENTICATION = '/authentication';
  static const PICK_LOCATION = '/pick-location';
  static const ERROR = '/error';
  static const DASHBOARD = '/dashboard';
  static const SUB_MENU = '/sub-menu';
  static const HOT_DEALS = '/hot-deals';
  static const MAGAZINE_DETAILS = '/magazine-details';
  static const HOME = '/home';
  static const PROFILE = '/profile';
  static const DISCOUNT = '/discount';
  static const FAVORITES = '/favorites';
  static const MY_PROFILE = '/my-profile';
  static const CHANGE_PASSWORD = '/change-password';
  static const NOTIFICATIONS = '/notifications';
  static const WEB_VIEW = '/web-view';
  static const SHOP_DETAILS = '/shop-details/:shopId';
  static const PRODUCT_DETAILS = '/product-details';
  static const CART = '/cart';
  static const PRODUCTS = '/products';
  static const CATEGORIES = '/categories';
  static const ORDER_DETAILS = '/order-details/:orderId';
  static const ORDERS = '/orders';
  static const SEARCH = '/search';

  // Multi-tenant merchant storefronts - see lib/app/modules/storefront/.
  static const STORE_HOME = '/store/:storeCode';
  static const STORE_PRODUCTS = '/store/:storeCode/products';
  static const STORE_PRODUCT_DETAILS = '/store/:storeCode/product/:productId';
  static const STORE_CATEGORY = '/store/:storeCode/category/:categoryId';
  static const STORE_CART = '/store/:storeCode/cart';
  static const STORE_PAGE = '/store/:storeCode/page/:slug';
}
