import 'package:get/get.dart';

import '../middlewares/auth_middleware.dart';
import '../modules/authentication/bindings/authentication_binding.dart';
import '../modules/authentication/views/authentication_view.dart';
import '../modules/utils/pick_location/bindings/pick_location_binding.dart';
import '../modules/utils/pick_location/views/pick_location_view.dart';
import '../modules/utils/splash/bindings/splash_binding.dart';
import '../modules/utils/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.AUTHENTICATION,
      page: () => const AuthenticationView(),
      binding: AuthenticationBinding(),
      middlewares: [
        EnsureNotAuthenticated(),
      ],
    ),
    GetPage(
      name: _Paths.PICK_LOCATION,
      page: () => const PickLocationView(),
      binding: PickLocationBinding(),
    ),
  ];
}
