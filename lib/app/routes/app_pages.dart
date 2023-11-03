import 'package:get/get.dart';

import '../middlewares/auth_middleware.dart';
import '../modules/authentication/bindings/authentication_binding.dart';
import '../modules/authentication/views/authentication_view.dart';
import '../modules/dashboard/bindings/dashboard_binding.dart';
import '../modules/dashboard/views/dashboard_view.dart';
import '../modules/dashboard/zsub-modules/sub-menu/bindings/sub_menu_binding.dart';
import '../modules/dashboard/zsub-modules/sub-menu/views/sub_menu_view.dart';
import '../modules/dashboard/zsub-modules/magazine-details/bindings/magazine_details_binding.dart';
import '../modules/dashboard/zsub-modules/magazine-details/views/magazine_details_view.dart';
import '../modules/utils/error/bindings/error_binding.dart';
import '../modules/utils/error/views/error_view.dart';
import '../modules/utils/pick_location/bindings/pick_location_binding.dart';
import '../modules/utils/pick_location/views/pick_location_view.dart';
import '../modules/utils/splash/bindings/splash_binding.dart';
import '../modules/utils/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final GetPage error404 = GetPage(
    name: _Paths.ERROR,
    page: () => const ErrorView(),
    binding: ErrorBinding(),
  );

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
    GetPage(
      name: _Paths.ERROR,
      page: () => const ErrorView(),
      binding: ErrorBinding(),
    ),
    GetPage(
      name: _Paths.DASHBOARD,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: _Paths.SUB_MENU,
      page: () => const SubMenuView(),
      binding: SubMenuBinding(),
    ),
    GetPage(
      name: _Paths.MAGAZINE_DETAILS,
      page: () => const MagazineDetailsView(),
      binding: MagazineDetailsBinding(),
    ),
  ];
}
