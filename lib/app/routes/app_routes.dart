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
}
