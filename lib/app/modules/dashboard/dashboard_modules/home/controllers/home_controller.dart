import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:vds_ecom/models/AdvertisementBanner.dart';
import 'package:vds_ecom/models/Magazines.dart';
import 'package:vds_ecom/models/Product.dart';
import 'package:vds_ecom/models/Shop.dart';
import 'package:vds_ecom/models/ShopCategory.dart';
import 'package:vds_ecom/models/Users.dart';
import 'package:vds_ecom/services/data_service.dart';
import 'package:vds_ecom/services/location_service.dart';
import 'package:vds_ecom/services/user_service.dart';

class HomeController extends GetxController {
  static HomeController get to => Get.find<HomeController>();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final UserService _userService = UserService.to;

  static final DataService _dataService = DataService.to;

  static final LocationService _locationService = LocationService.to;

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
    _firebaseMessaging.getToken().then((token) => Get.log(token.toString()));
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
    // Each of these already fetches its own data and populates its own list,
    // so they're independent and safe to run concurrently instead of one
    // after another (this alone used to roughly double home-screen load time,
    // since `DataService.fetchAllData()` was redundantly re-fetching the same
    // collections again after these had already loaded them).
    await Future.wait([
      _fetchCarousels(),
      _fetchCategories(),
      _fetchNerbyShops(),
      _fetchOfferMagazines(),
      _todaysOfferProducts(),
    ]);
  }

  Future<void> _fetchCarousels() async {
    print("Fetching banners");
    // carouselBanners.addAll(_dataService.allNearbyAdBanners);
    List<AdvertisementBanner?> bannersList =
        await _dataService.getAllNearbyAdBanners();
    print(bannersList.length);
    print("Fetched all banners from the server: ${bannersList}");
    carouselBanners.clear();
    // carouselBanners.addAll(bannersList as Iterable<AdvertisementBanner>);
    for (var bann in bannersList) {
      print(bann!.id);
      carouselBanners.add((bann));
    }
    print("length of banner ${carouselBanners.length}");
    ever(_dataService.allNearbyAdBanners, (List<AdvertisementBanner> _banners) {
      carouselBanners.clear();
      carouselBanners.addAll(_banners);
      isCarouselBannerInit(false);
    });
  }

  Future<void> _fetchCategories() async {
    shopCategories.clear();
    // shopCategories.addAll(_dataService.allCategories);
    print("Fetching All Categories");
    List<ShopCategory?> cats = await _dataService.getAllShopCategories();
    shopCategories.addAll(cats as Iterable<ShopCategory>);
    ever(_dataService.allCategories, (List<ShopCategory> _categories) {
      shopCategories.clear();
      shopCategories.addAll(_categories);
      isShopCategoriesInit(false);
    });
  }

  Future<void> _fetchNerbyShops() async {
    print("Fetch All Near Shop trigerred");
    List<Shop?> nShops = await _dataService.getAllNerbyShops();
    nerbyShops.clear();
    nerbyShops.addAll(nShops as Iterable<Shop>);
    // isNearbyShopsInit(false);
    // nerbyShops.clear();
    // nerbyShops.addAll(_dataService.allNearbyShops);
    ever(_dataService.allNearbyShops, (List<Shop> _shops) {
      nerbyShops.clear();
      nerbyShops.addAll(_shops);
      isNerbyShopsInit(false);
    });
  }

  Future<void> _fetchOfferMagazines() async {
    offerMagazines.clear();
    offerMagazines.addAll(_dataService.allOfferMagazines);
    ever(_dataService.allOfferMagazines, (List<Magazines> _magazine) {
      offerMagazines.clear();
      offerMagazines.addAll(_magazine);

      isOfferMagazinesInit(false);
    });
  }

  Future<void> _todaysOfferProducts() async {
    print("Fetch All Products trigerred");
    List<Product?> AllProductsList = await _dataService.getAllProducts();
    todaysHotDealProducts.clear();
    Iterable<Product> iterableListOfProducts = AllProductsList.cast<Product>();
    todaysHotDealProducts.addAll(iterableListOfProducts);
    print("Fetched all products from the server");
    print(todaysHotDealProducts.length);
    ever(_dataService.allProducts, (List<Product> _products) {
      todaysHotDealProducts.clear();
      todaysHotDealProducts.addAll(_products);
      isTodaysHotDealsInit(false);
    });
  }
}
