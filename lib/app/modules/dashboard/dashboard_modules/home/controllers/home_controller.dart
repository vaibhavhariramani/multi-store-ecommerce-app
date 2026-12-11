import 'dart:async';
import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:multi_store_ecommerce_app/models/AdvertisementBanner.dart';
import 'package:multi_store_ecommerce_app/models/Magazines.dart';
import 'package:multi_store_ecommerce_app/models/Product.dart';
import 'package:multi_store_ecommerce_app/models/Shop.dart';
import 'package:multi_store_ecommerce_app/models/ShopCategory.dart';
import 'package:multi_store_ecommerce_app/models/Address.dart';
import 'package:multi_store_ecommerce_app/models/Users.dart';
import 'package:multi_store_ecommerce_app/services/address_service.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';
import 'package:multi_store_ecommerce_app/services/location_service.dart';
import 'package:multi_store_ecommerce_app/services/user_service.dart';

class HomeController extends GetxController {
  static HomeController get to => Get.find<HomeController>();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final UserService _userService = UserService.to;

  static final DataService _dataService = DataService.to;

  static final LocationService _locationService = LocationService.to;

  static final AddressService _addressService = AddressService.to;

  final RxBool isCarouselBannerInit = false.obs,
      isShopCategoriesInit = false.obs,
      isNerbyShopsInit = false.obs,
      isOfferMagazinesInit = false.obs,
      isTodaysHotDealsInit = false.obs;

  final RxList<AdvertisementBanner> carouselBanners =
      RxList<AdvertisementBanner>();

  final RxList<ShopCategory> shopCategories = RxList<ShopCategory>();

  final RxList<Shop> nerbyShops = RxList<Shop>();

  final RxList<Magazines> offerMagazines = RxList<Magazines>();

  final RxList<Product> todaysHotDealProducts = RxList<Product>();

  Users? get user => _userService.amplifyUser.value;
  @override
  void onInit() async {
    ever(_locationService.currentLocation,
        (LocationData? _usersCurrentLocation) {
      refreshData();
    });
    // AddressService's own Firestore fetch and this controller's first
    // fetch both kick off around app startup, racing each other - if the
    // saved default address resolves AFTER nearby-shops already fetched
    // (e.g. live GPS answered first), nothing would otherwise re-run to
    // pick it up until the 3-minute cache TTL or a manual refresh.
    ever(_addressService.addresses, (List<Address> _addresses) {
      refreshData();
    });
    // Push isn't available on iOS Simulator (no APNs) and can fail on a
    // real device too (no network, permission not yet granted) - none of
    // that should surface as an unhandled exception in the console.
    _firebaseMessaging.getToken().then((token) => Get.log(token.toString())).catchError(
          (Object e) => Get.log('getToken failed (expected on simulator): $e'),
        );
    WidgetsBinding.instance?.addPostFrameCallback((_) => _fetchData());

    super.onInit();
  }

  void _initDataLoading() {
    isCarouselBannerInit(true);
    isNerbyShopsInit(true);
    isShopCategoriesInit(true);
    isOfferMagazinesInit(true);
    isTodaysHotDealsInit(true);
  }

  void _resetData() {
    _dataService.resetAllData();
    carouselBanners.clear();
    shopCategories.clear();
    nerbyShops.clear();
    offerMagazines.clear();
    todaysHotDealProducts.clear();
    _initDataLoading();
  }

  Future<void> refreshData() async {
    _resetData();
    _fetchData();
  }

  void _fetchData() async {
    if (_userService.isLoggedIn && _userService.amplifyUser.value != null) {
      _dataService.getFavorites(_userService.amplifyUser.value!.id);
    }
    _initDataLoading();
    // Nearby shops must resolve first - "Hot Deals" is scoped to those
    // shop ids (see _todaysOfferProducts), so fetching it concurrently
    // with an empty/stale nearby list would show products from wherever
    // the customer used to be instead of where they just switched to.
    await _fetchNerbyShops();
    // The rest are independent of each other and of nearby shops, so they
    // can still run concurrently (this alone used to roughly double
    // home-screen load time, since `DataService.fetchAllData()` was
    // redundantly re-fetching the same collections again after these had
    // already loaded them).
    await Future.wait([
      _fetchCarousels(),
      _fetchCategories(),
      _fetchOfferMagazines(),
      _todaysOfferProducts(),
    ]);
  }

  /// The city nearby shops actually resolved to (e.g. "Galway", "Jaipur") -
  /// derived from the same [nerbyShops] list [_fetchNerbyShops] already
  /// populated, so banners and categories agree with what's shown in
  /// "Shops near me" instead of computing their own separate notion of
  /// "where the customer is".
  String? get _resolvedRegionCity =>
      nerbyShops.map((Shop s) => s.city).firstWhereOrNull((String? c) => c != null && c.isNotEmpty);

  Future<void> _fetchCarousels() async {
    print("Fetching banners");
    // carouselBanners.addAll(_dataService.allNearbyAdBanners);
    List<AdvertisementBanner?> bannersList =
        await _dataService.getAllNearbyAdBanners(regionCity: _resolvedRegionCity);
    print(bannersList.length);
    print("Fetched all banners from the server: ${bannersList}");
    carouselBanners.clear();
    // carouselBanners.addAll(bannersList as Iterable<AdvertisementBanner>);
    for (var bann in bannersList) {
      print(bann!.id);
      carouselBanners.add((bann));
    }
    print("length of banner ${carouselBanners.length}");
    isCarouselBannerInit(false);
  }

  Future<void> _fetchCategories() async {
    shopCategories.clear();
    print("Fetching All Categories");
    List<ShopCategory?> cats = await _dataService.getAllShopCategories();
    // Scoped to categories actually present among nearby shops (resolved
    // by _fetchNerbyShops, which runs first) - otherwise Home always shows
    // every category type marketplace-wide (e.g. "Pharmacy" while browsing
    // Galway, which has none), regardless of what's actually nearby.
    final Set<String> nearbyCategoryNames = nerbyShops
        .map((Shop s) => s.shopcategoryID?.toLowerCase())
        .whereType<String>()
        .toSet();
    final Iterable<ShopCategory> allCats = cats.whereType<ShopCategory>();
    final Iterable<ShopCategory> scopedCats = nearbyCategoryNames.isEmpty
        ? allCats
        : allCats.where(
            (ShopCategory c) => nearbyCategoryNames.contains((c.category_name ?? '').toLowerCase()),
          );
    shopCategories.addAll(scopedCats);
    isShopCategoriesInit(false);
  }

  Future<void> _fetchNerbyShops() async {
    print("Fetch All Near Shop trigerred");
    List<Shop?> nShops = await _dataService.getAllNerbyShops();
    nerbyShops.clear();
    nerbyShops.addAll(nShops as Iterable<Shop>);
    isNerbyShopsInit(false);
  }

  Future<void> _fetchOfferMagazines() async {
    offerMagazines.clear();
    offerMagazines.addAll(_dataService.allOfferMagazines);
    isOfferMagazinesInit(false);
  }

  Future<void> _todaysOfferProducts() async {
    print("Fetch All Products trigerred");
    // Scoped to the shops just resolved in _fetchNerbyShops (which runs and
    // completes first - see _fetchData) - otherwise "Hot Deals" showed
    // products from anywhere in the marketplace regardless of which city's
    // shops the customer was actually looking at.
    final List<String> nearbyShopIds =
        nerbyShops.map((Shop s) => s.id).whereType<String>().toList();
    List<Product?> AllProductsList =
        await _dataService.getAllProducts(shopIds: nearbyShopIds);
    todaysHotDealProducts.clear();
    Iterable<Product> iterableListOfProducts = AllProductsList.cast<Product>();
    todaysHotDealProducts.addAll(iterableListOfProducts);
    print("Fetched all products from the server");
    print(todaysHotDealProducts.length);
    isTodaysHotDealsInit(false);
  }
}
