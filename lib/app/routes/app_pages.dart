import 'package:get/get.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../middlewares/auth_middleware.dart';
import '../modules/authentication/bindings/authentication_binding.dart';
import '../modules/authentication/views/authentication_view.dart';
import '../modules/cart/bindings/cart_binding.dart';
import '../modules/cart/bindings/cart_binding.dart';
import '../modules/cart/views/cart_view.dart';
import '../modules/cart/views/cart_view.dart';
import '../modules/dashboard/bindings/dashboard_binding.dart';
import '../modules/dashboard/dashboard_modules/favorites/bindings/favorites_binding.dart';
import '../modules/dashboard/dashboard_modules/favorites/views/favorites_view.dart';
import '../modules/dashboard/dashboard_modules/home/bindings/home_binding.dart';
import '../modules/dashboard/dashboard_modules/home/views/home_view.dart';
import '../modules/dashboard/dashboard_modules/profile/bindings/profile_binding.dart';
import '../modules/dashboard/dashboard_modules/profile/views/profile_view.dart';
import '../modules/dashboard/views/dashboard_view.dart';
import '../modules/dashboard/zsub-modules/magazine-details/bindings/magazine_details_binding.dart';
import '../modules/dashboard/zsub-modules/magazine-details/views/magazine_details_view.dart';
import '../modules/dashboard/zsub-modules/shop-details/bindings/shop_details_binding.dart';
import '../modules/dashboard/zsub-modules/shop-details/views/shop_details_view.dart';
import '../modules/dashboard/zsub-modules/sub-menu/bindings/sub_menu_binding.dart';
import '../modules/dashboard/zsub-modules/sub-menu/views/sub_menu_view.dart';
import '../modules/dashboard/zsub-modules/product-details/bindings/product_details_binding.dart';
import '../modules/dashboard/zsub-modules/product-details/views/product_details_view.dart';
import '../modules/utils/error/bindings/error_binding.dart';
import '../modules/utils/error/views/error_view.dart';
import '../modules/utils/navigator/model/nested_nav_model.dart';
import '../modules/utils/pick_location/bindings/pick_location_binding.dart';
import '../modules/utils/pick_location/views/pick_location_view.dart';
import '../modules/utils/splash/bindings/splash_binding.dart';
import '../modules/utils/splash/views/splash_view.dart';
import '../modules/utils/web-view/bindings/web_view_binding.dart';
import '../modules/utils/web-view/views/web_view_view.dart';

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
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.WEB_VIEW,
      page: () => const WebViewView(),
      binding: WebViewBinding(),
    ),
    GetPage(
      name: _Paths.SHOP_DETAILS,
      page: () => const ShopDetailsView(),
      binding: ShopDetailsBinding(),
    ),
    GetPage(
      name: _Paths.CART,
      page: () => const CartView(),
      binding: CartBinding(),
    ),
    GetPage(
      name: _Paths.PRODUCT_DETAILS,
      page: () => const ProductDetailsView(),
      binding: ProductDetailsBinding(),
    ),
  ];
}

class NestedNavPages {
  static final List<NestedNavModel> routes = <NestedNavModel>[
    NestedNavModel(
      icon: IconlyLight.home,
      page: GetPage(
        title: "Home",
        name: _Paths.HOME,
        page: () => const HomeView(),
        binding: HomeBinding(),
      ),
    ),
    NestedNavModel(
      icon: IconlyLight.heart,
      page: GetPage(
        title: "Favorites",
        name: _Paths.FAVORITES,
        page: () => const FavoritesView(),
        binding: FavoritesBinding(),
      ),
    ),
    NestedNavModel(
      icon: IconlyLight.activity,
      page: GetPage(
        title: "Cart",
        name: _Paths.CART,
        page: () => const CartView(),
        binding: CartBinding(),
      ),
    ),
    NestedNavModel(
      icon: IconlyLight.profile,
      page: GetPage(
        title: "Profile",
        name: _Paths.PROFILE,
        page: () => const ProfileView(),
        binding: ProfileBinding(),
      ),
    ),
  ];
}
