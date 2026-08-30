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

import 'package:http/http.dart' as http;

import '../app/routes/app_pages.dart';
import '../models/AdvertisementBanner.dart';
import '../models/Magazines.dart';
import '../models/Product.dart';
import '../models/Shop.dart';
import '../models/ShopCategory.dart';
import '../models/Users.dart';
import 'location_service.dart';
import 'user_service.dart';

class DataService extends GetxService {
  static DataService get to => Get.find<DataService>();

  // final AmplifyServices _amplifyServices = AmplifyServices.to;

  final LocationService _locationServices = LocationService.to;

  final UserService _userService = UserService.to;

  final storageref = FirebaseStorage.instance;

  Users? get user => _userService.amplifyUser.value;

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

  Future<List<AdvertisementBanner?>> getAllNearbyAdBanners({bool forceRefresh = false}) async {
    if (!forceRefresh && _bannersCache != null && _isFresh(_bannersCachedAt)) return _bannersCache!;
    // print(_locationServices.currentLocation.value?.longitude);
    try {
      final CollectionReference bannerCollection =
          FirebaseFirestore.instance.collection('Banners');
      print(bannerCollection);
      QuerySnapshot querySnapshot = await bannerCollection.limit(20).get();
      print(querySnapshot.docs.toString());
      List<AdvertisementBanner?> listOfbanners = querySnapshot.docs
          .map((doc) =>
              AdvertisementBanner.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
      // allNearbyAdBanners.addAll(listOfbanners as Iterable<AdvertisementBanner>);
      print("List of Banners fetched from firebase ${listOfbanners}");
      _bannersCache = listOfbanners;
      _bannersCachedAt = DateTime.now();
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
      List<ShopCategory?> listOfShopsCategory = querySnapshot.docs
          .map((doc) =>
              ShopCategory.fromJson(doc.data() as Map<String, dynamic>))
          .toList();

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

  Future<List<Shop?>> getAllNerbyShops({bool forceRefresh = false}) async {
    if (!forceRefresh && _nearbyShopsCache != null && _isFresh(_nearbyShopsCachedAt)) {
      return _nearbyShopsCache!;
    }
    print("-------------------------------------------------");
    print("Fetching List of Shops Request triggered");
    print("***************************");
    try {
      final CollectionReference shopsCollection =
          FirebaseFirestore.instance.collection('Shops');
      print(shopsCollection);
      QuerySnapshot querySnapshot = await shopsCollection.limit(50).get();
      print(querySnapshot.docs.toString());
      List<Shop?> listOfShops = querySnapshot.docs
          .map((doc) => Shop.fromJson(doc.data() as Map<String, dynamic>))
          .toList();

      // Iterable<Shop> iterableListOfShops = listOfShops.cast<Shop>();

      print("List of Shops fetched from firebase ${listOfShops}");
      _nearbyShopsCache = listOfShops;
      _nearbyShopsCachedAt = DateTime.now();
      return listOfShops;
    } on Exception catch (e) {
      print('firebase API error: $e');
      return []; // Return an empty list when an exception occurs
    } catch (e) {
      print('Error: $e');
      return []; // Return an empty list when an exception occurs
    }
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

  Future<List<Product?>> getAllProducts({bool forceRefresh = false}) async {
    if (!forceRefresh && _productsCache != null && _isFresh(_productsCachedAt)) {
      return _productsCache!;
    }
    print("-------------------------------------------------");
    print("Fetching List of Products Request triggered");
    print("***************************");
    List<Product?> listOfProducts = [];
    try {
      final CollectionReference productsCollection =
          FirebaseFirestore.instance.collection('Products');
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
      _productsCache = listOfProducts;
      _productsCachedAt = DateTime.now();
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
    List<Shop> _allShops = [];
    try {} on Exception catch (e) {
      print('Amplify api error : $e');
    } catch (e) {
      print('error : $e');
    }

    return _allShops;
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
