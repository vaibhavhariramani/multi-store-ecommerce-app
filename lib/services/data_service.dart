import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
// import 'package:amplify_api/amplify_api.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/services.dart';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import 'package:geolocator/geolocator.dart' as geo_locator;
import 'package:http/http.dart' as http;

import '../app/routes/app_pages.dart';
import '../models/Address.dart';
import '../models/AdvertisementBanner.dart';
import '../models/Magazines.dart';
import '../models/Product.dart';
import '../models/Shop.dart';
import '../models/ShopCategory.dart';
import '../models/Users.dart';
import 'address_service.dart';
import 'location_service.dart';
import 'user_service.dart';

class DataService extends GetxService {
  static DataService get to => Get.find<DataService>();

  // final AmplifyServices _amplifyServices = AmplifyServices.to;

  final LocationService _locationServices = LocationService.to;

  final UserService _userService = UserService.to;

  final storageref = FirebaseStorage.instance;

  Users? get user => _userService.amplifyUser.value;

  /// True when [getAllNerbyShops] found nothing within [_deliveryRadiusKm] of
  /// the customer's location and fell back to [_fallbackRegionLat]/
  /// [_fallbackRegionLng] instead - lets Home show "no stores near you, here
  /// are some from Jaipur" rather than silently substituting the list.
  final RxBool isShowingFallbackRegionShops = false.obs;

  // Platform-wide delivery radius, owned by the admin repo: the default
  // here matches DEFAULT_DELIVERY_RADIUS_KM in its functions/index.js, and
  // PlatformConfig/delivery.radiusKm overrides it at runtime (loaded once
  // per session by _loadDeliveryRadius, so the client never drifts from the
  // rider-side rule that enforces the same radius).
  static const double _defaultDeliveryRadiusKm = 50;
  double _deliveryRadiusKm = _defaultDeliveryRadiusKm;
  Future<void>? _deliveryRadiusLoad;

  Future<void> _loadDeliveryRadius() {
    return _deliveryRadiusLoad ??= () async {
      try {
        final DocumentSnapshot<Map<String, dynamic>> snap = await FirebaseFirestore.instance
            .collection('PlatformConfig')
            .doc('delivery')
            .get();
        final Object? radius = snap.data()?['radiusKm'];
        if (radius is num && radius > 0) _deliveryRadiusKm = radius.toDouble();
      } catch (e) {
        Get.log('DataService: delivery radius lookup failed, using default: $e');
      }
    }();
  }

  // Jaipur, Rajasthan - the marketplace's original launch city, used as a
  // reasonable default region when nothing is nearby the customer yet
  // (e.g. a brand new city with no onboarded merchants).
  static const double _fallbackRegionLat = 26.9124;
  static const double _fallbackRegionLng = 75.7873;

  final RxList<ShopCategory> allCategories = RxList<ShopCategory>();
  final RxList<Shop> allNearbyShops = RxList<Shop>();
  final RxList<AdvertisementBanner> allNearbyAdBanners =
      RxList<AdvertisementBanner>();
  final RxList<Magazines> allOfferMagazines = RxList<Magazines>();
  final RxList<Product> allProducts = RxList<Product>();
  final RxList<Shop> allFavoriteShops = RxList<Shop>();

  final RxBool isDataLoaded = false.obs;

  Future<void> fetchAllData() async {
    // These are independent reads, so fetch them concurrently instead of
    // waiting on each one in turn.
    await Future.wait([
      getAllNearbyAdBanners(),
      getAllShopCategories(),
      getAllNerbyShops(),
      _getAllOfferMagazines(),
      getAllProducts(),
    ]);
  }

  void resetAllData() {
    allCategories.clear();
    allNearbyShops.clear();
    allOfferMagazines.clear();
    allProducts.clear();
    allNearbyAdBanners.clear();
    isDataLoaded(false);
    _bannersCache = null;
    _bannersCachedAt = null;
    _categoriesCache = null;
    _categoriesCachedAt = null;
    _nearbyShopsCache = null;
    _nearbyShopsCachedAt = null;
    _nearbyShopsCacheOriginLat = null;
    _nearbyShopsCacheOriginLng = null;
    _productsCache = null;
    _productsCachedAt = null;
  }

  // Short-lived caches for the handful of collections that were being
  // independently re-fetched by multiple screens (Home, Categories,
  // All-Products all asked for the same ~50-doc `Products`/`ShopCategories`
  // reads on every visit). Each getter below skips the network round-trip
  // when a cached copy still exists AND is fresh, unless the caller
  // explicitly asks for `forceRefresh` (pull-to-refresh).
  //
  // A TTL (rather than caching for the whole session) matters here because
  // merchants add/edit products from a *separate* admin app - a customer's
  // session has no way to know that happened, so an uncapped cache could
  // hide new products/shops for as long as the app stayed open.
  static const Duration _cacheTtl = Duration(minutes: 3);

  List<AdvertisementBanner?>? _bannersCache;
  DateTime? _bannersCachedAt;
  List<ShopCategory?>? _categoriesCache;
  DateTime? _categoriesCachedAt;
  List<Shop?>? _nearbyShopsCache;
  DateTime? _nearbyShopsCachedAt;
  List<Product?>? _productsCache;
  DateTime? _productsCachedAt;

  bool _isFresh(DateTime? cachedAt) =>
      cachedAt != null && DateTime.now().difference(cachedAt) < _cacheTtl;

  void resetFavoritesData() {
    allFavoriteShops.clear();
  }

  /// [regionCity], when given, leads with banners tagged for that region
  /// (`area` field matching, case-insensitively) followed by banners with
  /// no `area` at all (shown everywhere) - e.g. Galway's "Welcome to
  /// Galway Market" banner plus the marketplace's generic promos, but
  /// never Jaipur's own regional banner while browsing Galway. Skips the
  /// cache when scoped, same reasoning as [getAllProducts]: which banners
  /// count as "for this region" changes the moment the customer switches
  /// address.
  Future<List<AdvertisementBanner?>> getAllNearbyAdBanners({
    bool forceRefresh = false,
    String? regionCity,
  }) async {
    final bool isScoped = regionCity != null && regionCity.isNotEmpty;
    if (!isScoped && !forceRefresh && _bannersCache != null && _isFresh(_bannersCachedAt)) {
      return _bannersCache!;
    }
    try {
      final CollectionReference bannerCollection =
          FirebaseFirestore.instance.collection('Banners');
      print(bannerCollection);
      QuerySnapshot querySnapshot = await bannerCollection.limit(20).get();
      print(querySnapshot.docs.toString());
      List<AdvertisementBanner?> listOfbanners = [];
      for (final doc in querySnapshot.docs) {
        try {
          listOfbanners.add(AdvertisementBanner.fromJson(doc.data() as Map<String, dynamic>));
        } catch (e) {
          print('Skipping banner ${doc.id} - failed to parse: $e');
        }
      }

      if (isScoped) {
        final String wantedRegion = regionCity.toLowerCase();
        listOfbanners = listOfbanners.where((AdvertisementBanner? b) {
          final String? area = b?.area;
          if (area == null || area.isEmpty) return true; // global, always shown
          return area.toLowerCase() == wantedRegion;
        }).toList()
          // Region-specific banners (like the "Welcome to X" one) lead the
          // carousel; global promos fill in after.
          ..sort((a, b) {
            final bool aRegional = (a?.area ?? '').isNotEmpty;
            final bool bRegional = (b?.area ?? '').isNotEmpty;
            if (aRegional == bRegional) return 0;
            return aRegional ? -1 : 1;
          });
      }

      print("List of Banners fetched from firebase ${listOfbanners}");
      if (!isScoped) {
        _bannersCache = listOfbanners;
        _bannersCachedAt = DateTime.now();
      }
      return listOfbanners;
    } on Exception catch (e) {
      print('Firebase api error : $e');
      return [];
    } catch (e) {
      print('error : $e');
      return [];
    }
  }

  Future<List<ShopCategory?>> getAllShopCategories({bool forceRefresh = false}) async {
    if (!forceRefresh && _categoriesCache != null && _isFresh(_categoriesCachedAt)) {
      return _categoriesCache!;
    }
    print("-------------------------------------------------");
    print("Fetching List of ShopsCategories");
    print("***************************");

    try {
      final CollectionReference shopsCategoryCollection =
          FirebaseFirestore.instance.collection('ShopCategories');
      print(shopsCategoryCollection);
      QuerySnapshot querySnapshot = await shopsCategoryCollection.limit(30).get();
      print(querySnapshot.docs.toString());
      List<ShopCategory?> listOfShopsCategory = [];
      for (final doc in querySnapshot.docs) {
        try {
          listOfShopsCategory.add(ShopCategory.fromJson(doc.data() as Map<String, dynamic>));
        } catch (e) {
          print('Skipping shop category ${doc.id} - failed to parse: $e');
        }
      }

      // Iterable<Shop> iterableListOfShops = listOfShops.cast<Shop>();

      print("List of Shops fetched from firebase ${listOfShopsCategory}");
      _categoriesCache = listOfShopsCategory;
      _categoriesCachedAt = DateTime.now();
      return listOfShopsCategory;
    } on Exception catch (e) {
      print('Amplify api error : $e');
      return []; // Return an empty list when an exception occurs
    } catch (e) {
      print('error : $e');
      return []; // Return an empty list when an exception occurs
    }
  }

  double? _nearbyShopsCacheOriginLat;
  double? _nearbyShopsCacheOriginLng;

  /// The same "where is the customer right now" resolution used by
  /// [getAllNerbyShops] - saved default address first, live GPS as
  /// fallback. Shared so favorites and cart/checkout validation agree with
  /// "Shops near me" on what counts as the customer's current region.
  (double?, double?) _currentOrigin() {
    final Address? currentDefaultAddress = AddressService.to.defaultAddress;
    return (
      currentDefaultAddress?.latitude ?? _locationServices.currentLocation.value?.latitude,
      currentDefaultAddress?.longitude ?? _locationServices.currentLocation.value?.longitude,
    );
  }

  /// True when [shop] is within [_deliveryRadiusKm] of the customer's current
  /// region, OR when there's no location signal at all yet to judge by
  /// (fail open rather than hide everything while location is still
  /// resolving).
  bool isShopInCurrentRegion(Shop shop) {
    final (double? originLat, double? originLng) = _currentOrigin();
    if (originLat == null || originLng == null) return true;
    if (shop.lat == null || shop.lon == null) return true;
    final double distanceKm =
        geo_locator.Geolocator.distanceBetween(originLat, originLng, shop.lat!, shop.lon!) / 1000;
    return distanceKm <= _deliveryRadiusKm;
  }

  /// [shops] filtered down to [isShopInCurrentRegion] - used by Favorites
  /// so a store favorited while visiting another city doesn't show (or be
  /// orderable) while the customer is somewhere else entirely.
  List<Shop> filterToCurrentRegion(List<Shop> shops) =>
      shops.where(isShopInCurrentRegion).toList();

  Future<List<Shop?>> getAllNerbyShops({bool forceRefresh = false}) async {
    final (double? currentOriginLat, double? currentOriginLng) = _currentOrigin();
    // The TTL cache is for repeat visits to the *same* location within a
    // few minutes (Home re-fetching on every rebuild) - not across a
    // location switch. Without this check, picking "Murlipura" right after
    // "Galway" would silently keep showing Galway's cached results for up
    // to 3 more minutes.
    final bool originChanged =
        currentOriginLat != _nearbyShopsCacheOriginLat || currentOriginLng != _nearbyShopsCacheOriginLng;
    if (!forceRefresh && !originChanged && _nearbyShopsCache != null && _isFresh(_nearbyShopsCachedAt)) {
      return _nearbyShopsCache!;
    }
    print("-------------------------------------------------");
    print("Fetching List of Shops Request triggered");
    print("***************************");
    try {
      await _loadDeliveryRadius();
      final CollectionReference shopsCollection =
          FirebaseFirestore.instance.collection('Shops');
      print(shopsCollection);
      QuerySnapshot querySnapshot = await shopsCollection.limit(50).get();
      print(querySnapshot.docs.toString());
      // One malformed document (e.g. a schema the model doesn't recognize
      // yet) must not take down the *entire* nearby-shops list for every
      // customer - parse each one independently and skip only the bad one.
      List<Shop> listOfShops = [];
      for (final doc in querySnapshot.docs) {
        try {
          listOfShops.add(Shop.fromJson(doc.data() as Map<String, dynamic>));
        } catch (e) {
          print('Skipping shop ${doc.id} - failed to parse: $e');
        }
      }

      // The dev/seed data in this Firestore project has repeated the same
      // shop as multiple documents (same ShopId, identical fields) - dedupe
      // by id so "Shops near me" doesn't show the same store several times
      // in a row regardless of what's actually stored server-side.
      final Set<String> seenShopIds = <String>{};
      listOfShops = listOfShops.where((Shop shop) {
        final String? id = shop.id;
        if (id == null || id.isEmpty) return true;
        return seenShopIds.add(id);
      }).toList();

      // Saved default address wins over live GPS - a customer who picked
      // "Murlipura, Jaipur" as their delivery address expects Jaipur's
      // stores regardless of where their phone currently is.
      final double? originLat = currentOriginLat;
      final double? originLng = currentOriginLng;

      List<Shop> result;
      if (originLat == null || originLng == null) {
        // No location signal at all yet (permission still pending) - show
        // everything rather than an empty screen while that resolves.
        result = listOfShops;
        isShowingFallbackRegionShops(false);
      } else {
        final List<Shop> nearby =
            _withinRadius(listOfShops, originLat, originLng, _deliveryRadiusKm);
        if (nearby.isNotEmpty) {
          result = nearby;
          isShowingFallbackRegionShops(false);
        } else {
          final List<Shop> fallback = _withinRadius(
            listOfShops,
            _fallbackRegionLat,
            _fallbackRegionLng,
            _deliveryRadiusKm,
          );
          // Even the fallback region can come up empty on a near-empty dev
          // database - fall through to "everything" rather than show
          // nothing at all.
          result = fallback.isNotEmpty ? fallback : listOfShops;
          isShowingFallbackRegionShops(fallback.isNotEmpty);
        }
      }

      print("List of Shops fetched from firebase $result");
      _nearbyShopsCache = result;
      _nearbyShopsCachedAt = DateTime.now();
      _nearbyShopsCacheOriginLat = originLat;
      _nearbyShopsCacheOriginLng = originLng;
      return result;
    } on Exception catch (e) {
      print('firebase API error: $e');
      return []; // Return an empty list when an exception occurs
    } catch (e) {
      print('Error: $e');
      return []; // Return an empty list when an exception occurs
    }
  }

  /// Shops with valid coordinates within [radiusKm] of (originLat, originLng),
  /// nearest first. Shops with unparseable/missing lat-lng (placeholder rows
  /// like `latitude: "latitude"`) are excluded rather than treated as
  /// distance-zero, which would otherwise wrongly pin them to the top of
  /// every list regardless of where they actually are.
  List<Shop> _withinRadius(
    List<Shop> shops,
    double originLat,
    double originLng,
    double radiusKm,
  ) {
    final List<MapEntry<Shop, double>> withDistance = shops
        .where((Shop shop) => shop.lat != null && shop.lon != null)
        .map((Shop shop) => MapEntry(
              shop,
              geo_locator.Geolocator.distanceBetween(
                    originLat,
                    originLng,
                    shop.lat!,
                    shop.lon!,
                  ) /
                  1000,
            ))
        .where((MapEntry<Shop, double> entry) => entry.value <= radiusKm)
        .toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return withDistance.map((MapEntry<Shop, double> entry) => entry.key).toList();
  }

  final Map<String, Shop?> _shopByIdCache = {};

  /// Single-shop lookup by document id - used to show "Sold by {shop}" on
  /// product details without fetching the whole `Shops` collection. Cached
  /// for the session since a shop's name/branding rarely changes mid-visit.
  Future<Shop?> getShopById(String shopId) async {
    if (shopId.isEmpty) return null;
    if (_shopByIdCache.containsKey(shopId)) return _shopByIdCache[shopId];
    try {
      final DocumentSnapshot doc =
          await FirebaseFirestore.instance.collection('Shops').doc(shopId).get();
      final Shop? shop =
          doc.exists ? Shop.fromJson(doc.data() as Map<String, dynamic>) : null;
      _shopByIdCache[shopId] = shop;
      return shop;
    } catch (e) {
      return null;
    }
  }

  Future<void> _getAllOfferMagazines() async {
    try {
      await http
          .get(Uri.parse(
              'https://YOUR_API_ID.execute-api.us-east-2.amazonaws.com/magzine_test?longitude=${_locationServices.currentLocation.value?.longitude ?? 0}&latitude=${_locationServices.currentLocation.value?.latitude ?? 0}&range=100'))
          .then(
        (_response) async {
          Map _responseData = jsonDecode(_response.body);
          if (_responseData['Items'] != null) {
            List<dynamic> data = _responseData["Items"];
            allOfferMagazines.clear();
            for (var _magazine in data) {
              _magazine['lon'] = double.tryParse(_magazine['lon']);
              _magazine['lat'] = double.tryParse(_magazine['lat']);
              final Magazines? _magazineItem = Magazines.fromJson(_magazine);
              isDataLoaded(true);
              if (!allOfferMagazines.contains(_magazineItem)) {
                allOfferMagazines.add(_magazineItem!);
              }
              allOfferMagazines.sort(
                (a, b) => b.uploaded_on!.compareTo(a.uploaded_on!),
              );
            }
          }
        },
      );
    } on Exception catch (e) {
      print('mag Amplify api error : $e');
    } catch (e) {
      print(' mag error : $e');
    }
  }

  /// [shopIds], when given, scopes this to products from just those shops
  /// (Firestore `whereIn`, capped at 30 values) instead of the entire
  /// marketplace catalog - used by Home's "Hot Deals" so it only ever shows
  /// products from shops actually near the customer, matching
  /// [getAllNerbyShops]'s own location filtering. Skips the TTL cache in
  /// that case, since which shops count as "nearby" can change the moment
  /// the customer switches address - a stale cached global list has no way
  /// to reflect that. The unscoped path (marketplace-wide Browse Products)
  /// keeps the cache as before.
  Future<List<Product?>> getAllProducts({
    bool forceRefresh = false,
    List<String>? shopIds,
  }) async {
    final bool isScoped = shopIds != null && shopIds.isNotEmpty;
    if (!isScoped && !forceRefresh && _productsCache != null && _isFresh(_productsCachedAt)) {
      return _productsCache!;
    }
    if (isScoped && shopIds.isEmpty) return [];
    print("-------------------------------------------------");
    print("Fetching List of Products Request triggered");
    print("***************************");
    List<Product?> listOfProducts = [];
    try {
      Query productsCollection = FirebaseFirestore.instance.collection('Products');
      if (isScoped) {
        // Firestore caps whereIn at 30 values - fine here since a
        // "nearby" set is always a small handful of local shops, never the
        // whole marketplace.
        productsCollection =
            productsCollection.where('shopId', whereIn: shopIds.take(30).toList());
      }
      print(productsCollection);
      QuerySnapshot querySnapshot = await productsCollection.limit(50).get();
      print(querySnapshot.docs.toString());
      // List<Product?> listOfProducts = querySnapshot.docs
      //     .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
      //     .toList();

      for (int i = 0; i < querySnapshot.docs.length; i++) {
        var doc = querySnapshot.docs[i];

        try {
          Product? product =
              Product.fromJson(doc.data() as Map<String, dynamic>);
          if (!product.isPublished) continue;
          listOfProducts.add(product);
          print('Iteration $i: Product detail added: ${product.barcode}');
        } catch (e, stackTrace) {
          print(
              'Error in iteration $i - parsing product data for document ${doc.id}: $e\n$stackTrace');
          // Skip this document if parsing fails
          continue;
        }
      }

      // Iterable<Product> iterableListOfProducts = listOfProducts.cast<Product>();
      print("length of list of products: " + listOfProducts.length.toString());
      // print("List of Products fetched from firebase ${listOfProducts}");
      if (!isScoped) {
        _productsCache = listOfProducts;
        _productsCachedAt = DateTime.now();
      }
      return listOfProducts;
    } on Exception catch (e) {
      print('Amplify api error : $e');
      return []; // Return an empty list when an exception occurs
    } catch (e) {
      print('error : $e');
      return []; // Return an empty list when an exception occurs
    }
  }

  Future<List<Shop>> getShopsByCategory({required String categoryId}) async {
    // This was a stub left over from the pre-Firebase (Amplify) backend -
    // it always returned an empty list, which is why tapping any category
    // ("Personal care near me" etc.) showed no shops regardless of what was
    // actually in Firestore.
    try {
      final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('Shops')
          .where('ShopCategory', isEqualTo: categoryId)
          .limit(50)
          .get();
      return querySnapshot.docs
          .map((doc) => Shop.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('getShopsByCategory error: $e');
      return [];
    }
  }

  Future<List<Shop>> getShopsById({required String shopId}) async {
    List<Shop> _allShops = [];
    print("1651 for " + shopId);
    try {} on Exception catch (e) {
      print('Amplify api error : $e');
    } catch (e) {
      print('error : $e');
    }

    return _allShops;
  }

  /// Favorites live at `Users/{uid}/Favorites/{shopId}`, written with the
  /// same field names as the real `Shops` collection so `Shop.fromJson` can
  /// read them straight back without a separate model.
  CollectionReference<Map<String, dynamic>>? get _favoritesCollection {
    final String? uid = UserService.to.amplifyUser.value?.id;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .collection('Favorites');
  }

  // Deliberately a plain bool, not an RxBool wrapping `.any(...).obs` - that
  // constructed a brand-new, disconnected Rx object on every call, which an
  // Obx would "read" once and then never hear from again since nothing was
  // ever written to that specific throwaway instance. The heart icon looked
  // permanently stuck because of it. A plain read of `allFavoriteShops`
  // here is what actually lets an enclosing Obx register the real RxList
  // as its dependency, however deep this call is in that Obx's build.
  bool isShopFavorite({required String shopId}) {
    return allFavoriteShops.any((Shop shop) => shop.id == shopId);
  }

  Future<void> toggleFavorite({
    required bool isFavValue,
    required Shop favShopItem,
  }) async {
    final CollectionReference<Map<String, dynamic>>? favorites =
        _favoritesCollection;
    if (favorites == null || favShopItem.id == null) {
      Get.toNamed(Routes.AUTH_THEN(Get.currentRoute));
      return;
    }

    HapticFeedback.lightImpact();
    try {
      if (isFavValue) {
        await favorites.doc(favShopItem.id).delete();
        allFavoriteShops.removeWhere((Shop shop) => shop.id == favShopItem.id);
        BotToast.showText(text: 'Favourites removed'.tr, duration: 2.seconds);
      } else {
        await favorites.doc(favShopItem.id).set({
          'ShopId': favShopItem.id,
          'name': favShopItem.name,
          'image': (favShopItem.img_token ?? []).isNotEmpty
              ? favShopItem.img_token!.first
              : null,
          'phone_number': favShopItem.phn_number,
          'address': favShopItem.phy_address,
          'rating': favShopItem.rating,
          'opening_time': favShopItem.opening_time,
          'closing_time': favShopItem.closing_time,
          'url': favShopItem.url,
          // Needed to filter "Favorites" down to the customer's current
          // region (see FavoritesController) - without these, a favorited
          // shop can never be matched against where the customer is now.
          'City': favShopItem.city,
          'latitude': favShopItem.lat,
          'longitude': favShopItem.lon,
        });
        if (allFavoriteShops.every((Shop shop) => shop.id != favShopItem.id)) {
          allFavoriteShops.add(favShopItem);
        }
        BotToast.showText(text: 'Favourites added'.tr, duration: 2.seconds);
      }
    } catch (e) {
      Get.log('toggleFavorite error: $e');
      BotToast.showText(
        text: 'Could not update favourites. Try again.'.tr,
        duration: 2.seconds,
      );
    }
  }

  Future<void> getFavorites(String userId) async {
    allFavoriteShops.clear();
    final CollectionReference<Map<String, dynamic>>? favorites =
        _favoritesCollection;
    if (favorites == null) return;
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await favorites.get();
      allFavoriteShops.assignAll(
        snapshot.docs.map((doc) => Shop.fromJson(doc.data())),
      );
    } catch (e) {
      Get.log('getFavorites error: $e');
    }
  }

  /// Parses each product document independently so one malformed document
  /// (e.g. a field with an unexpected type) can't wipe out an entire
  /// listing - it's skipped and logged instead.
  List<Product> _parseProductDocs(List<QueryDocumentSnapshot> docs) {
    final List<Product> products = [];
    for (final QueryDocumentSnapshot doc in docs) {
      try {
        final Product product =
            Product.fromJson(doc.data() as Map<String, dynamic>);
        if (product.isPublished) products.add(product);
      } catch (e) {
        Get.log('Skipping malformed product ${doc.id}: $e');
      }
    }
    return products;
  }

  Future<List<Product>> getProductsByShopID({required String shopId}) async {
    try {
      final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('shopId', isEqualTo: shopId)
          .get();
      return _parseProductDocs(querySnapshot.docs);
    } catch (e) {
      Get.log(e.toString());
      return [];
    }
  }

  Future<List<Product>> getProductsByCategory({required String category}) async {
    try {
      final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('category', isEqualTo: category)
          .get();
      return _parseProductDocs(querySnapshot.docs);
    } catch (e) {
      Get.log(e.toString());
      return [];
    }
  }

  Future<String> uploadImage(String imagename) async {
    FilePickerResult? result = (await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.image,
    ));
    if (result != null) {
      Get.log("got file");
      String? doc = result.files.first.path;

      Reference ref =
          storageref.ref().child('images/ProfileImages/$imagename.jpg');
      print('uploading');
      UploadTask uploadTask = ref.putFile(File(doc!));
      String url = await (await uploadTask).ref.getDownloadURL();
      return url;
    } else {
      return "";
    }
  }
}
