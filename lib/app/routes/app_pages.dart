import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../middlewares/auth_middleware.dart';
import '../modules/authentication/bindings/authentication_binding.dart';
import '../modules/authentication/views/authentication_view.dart';
import '../modules/cart/bindings/cart_binding.dart';
import '../modules/cart/views/cart_view.dart';
import '../modules/dashboard/bindings/dashboard_binding.dart';
import '../modules/dashboard/dashboard_modules/favorites/bindings/favorites_binding.dart';
import '../modules/dashboard/dashboard_modules/favorites/views/favorites_view.dart';
import '../modules/dashboard/dashboard_modules/home/bindings/home_binding.dart';
import '../modules/dashboard/dashboard_modules/home/views/home_view.dart';
import '../modules/dashboard/dashboard_modules/notifications/bindings/notifications_binding.dart';
import '../modules/dashboard/dashboard_modules/notifications/views/notifications_view.dart';
import '../modules/dashboard/dashboard_modules/profile/bindings/profile_binding.dart';
import '../modules/dashboard/dashboard_modules/profile/views/profile_view.dart';
import '../modules/dashboard/dashboard_modules/profile/profile_sub_modules/change-password/bindings/change_password_binding.dart';
import '../modules/dashboard/dashboard_modules/profile/profile_sub_modules/change-password/views/change_password_view.dart';
import '../modules/dashboard/dashboard_modules/profile/profile_sub_modules/my-profile/bindings/my_profile_binding.dart';
import '../modules/dashboard/dashboard_modules/profile/profile_sub_modules/my-profile/views/my_profile_view.dart';
import '../modules/dashboard/views/dashboard_view.dart';
import '../modules/dashboard/zsub-modules/all-products/bindings/all_products_binding.dart';
import '../modules/dashboard/zsub-modules/all-products/views/all_products_view.dart';
import '../modules/dashboard/zsub-modules/categories/bindings/categories_binding.dart';
import '../modules/dashboard/zsub-modules/categories/views/categories_view.dart';
import '../modules/dashboard/zsub-modules/magazine-details/bindings/magazine_details_binding.dart';
import '../modules/dashboard/zsub-modules/magazine-details/views/magazine_details_view.dart';
import '../modules/dashboard/zsub-modules/sub-menu/bindings/sub_menu_binding.dart';
import '../modules/dashboard/zsub-modules/sub-menu/views/sub_menu_view.dart';
import '../modules/dashboard/zsub-modules/product-details/bindings/product_details_binding.dart';
import '../modules/dashboard/zsub-modules/product-details/views/product_details_view.dart';
import '../modules/orders/controllers/orders_controller.dart';
import '../modules/orders/views/order_details_view.dart';
import '../modules/orders/views/orders_list_view.dart';
import '../modules/search/bindings/search_binding.dart';
import '../modules/search/views/search_view.dart';
import '../modules/storefront/bindings/storefront_binding.dart';
import '../modules/storefront/views/storefront_cart_view.dart';
import '../modules/storefront/views/storefront_category_view.dart';
import '../modules/storefront/views/storefront_home_view.dart';
import '../modules/storefront/views/storefront_page_view.dart';
import '../modules/storefront/views/storefront_product_details_view.dart';
import '../modules/storefront/views/storefront_products_view.dart';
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
    // Same SubMenuView/Controller as /sub-menu, reached specifically from
    // Home's "Hot Deals" row so the URL reads /hot-deals instead of the
    // generic listing route shared by categories/shops/magazines.
    GetPage(
      name: _Paths.HOT_DEALS,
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
      name: _Paths.NOTIFICATIONS,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
    ),
    // Marketplace deep link into a shop's page - renders the exact same
    // storefront home as /store/:storeCode (StorefrontBinding resolves
    // either a storeCode or a raw shopId), so there's one "view a shop"
    // implementation, not two.
    GetPage(
      name: _Paths.SHOP_DETAILS,
      page: () => const StorefrontHomeView(),
      binding: StorefrontBinding(),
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
    GetPage(
      name: _Paths.MY_PROFILE,
      page: () => const MyProfileView(),
      binding: MyProfileBinding(),
      middlewares: [
        EnsureAuthenticated(),
      ],
    ),
    GetPage(
      name: _Paths.CHANGE_PASSWORD,
      page: () => const ChangePasswordView(),
      binding: ChangePasswordBinding(),
      middlewares: [
        EnsureAuthenticated(),
      ],
    ),
    GetPage(
      name: _Paths.PRODUCTS,
      page: () => const AllProductsView(),
      binding: AllProductsBinding(),
    ),
    GetPage(
      name: _Paths.CATEGORIES,
      page: () => const CategoriesView(),
      binding: CategoriesBinding(),
    ),

    // Multi-tenant merchant storefronts - see lib/app/modules/storefront/.
    // StorefrontBinding is shared by all of these: it tags one StoreContext
    // per storeCode so sub-pages reuse the same resolved shop/config.
    GetPage(
      name: _Paths.STORE_HOME,
      page: () => const StorefrontHomeView(),
      binding: StorefrontBinding(),
    ),
    GetPage(
      name: _Paths.STORE_PRODUCTS,
      page: () => const StorefrontProductsView(),
      binding: StorefrontBinding(),
    ),
    GetPage(
      name: _Paths.STORE_PRODUCT_DETAILS,
      page: () => const StorefrontProductDetailsView(),
      binding: StorefrontBinding(),
    ),
    GetPage(
      name: _Paths.STORE_CATEGORY,
      page: () => const StorefrontCategoryView(),
      binding: StorefrontBinding(),
    ),
    GetPage(
      name: _Paths.STORE_CART,
      page: () => const StorefrontCartView(),
      binding: StorefrontBinding(),
    ),
    GetPage(
      name: _Paths.STORE_PAGE,
      page: () => const StorefrontPageView(),
      binding: StorefrontBinding(),
    ),

    // Account management and order history are unified under the
    // marketplace's own My Profile page (reachable from both the
    // marketplace and any storefront) rather than a separate storefront
    // account page - see MyProfileView.
    GetPage(
      name: _Paths.ORDER_DETAILS,
      page: () => const OrderDetailsView(),
      middlewares: [
        EnsureAuthenticated(),
      ],
    ),
    GetPage(
      name: _Paths.ORDERS,
      page: () => const OrdersListView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => OrdersController())),
      middlewares: [
        EnsureAuthenticated(),
      ],
    ),
    GetPage(
      name: _Paths.SEARCH,
      page: () => const SearchView(),
      binding: SearchBinding(),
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
      icon: IconlyLight.bag_2,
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
