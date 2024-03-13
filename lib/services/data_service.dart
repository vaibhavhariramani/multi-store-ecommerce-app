import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
// import 'package:amplify_api/amplify_api.dart';
import 'package:bot_toast/bot_toast.dart';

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
import '../models/UserShopFavourite.dart';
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
  final RxList<UserShopFavourite> allFavoriteShops =
      RxList<UserShopFavourite>();

  final RxBool isDataLoaded = false.obs;

  Future<void> fetchAllData() async {
    print("Fetch All Data Function Trigreed");
    // if (_amplifyServices.isAmlifyConfigured.value) {
    await getAllNearbyAdBanners();
    await getAllShopCategories();
    await getAllNerbyShops();
    await _getAllOfferMagazines();
    await getAllProducts();
    // await getFavorites(user!.id);
    // }
  }

  void resetAllData() {
    allCategories.clear();
    allNearbyShops.clear();
    allOfferMagazines.clear();
    allProducts.clear();
    allNearbyAdBanners.clear();
    isDataLoaded(false);
  }

  void resetFavoritesData() {
    allFavoriteShops.clear();
  }

  Future<List<AdvertisementBanner?>> getAllNearbyAdBanners() async {
    // print(_locationServices.currentLocation.value?.longitude);
    try {
      final CollectionReference bannerCollection =
          FirebaseFirestore.instance.collection('Banners');
      print(bannerCollection);
      QuerySnapshot querySnapshot = await bannerCollection.get();
      print(querySnapshot.docs.toString());
      List<AdvertisementBanner?> listOfbanners = querySnapshot.docs
          .map((doc) =>
              AdvertisementBanner.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
      // allNearbyAdBanners.addAll(listOfbanners as Iterable<AdvertisementBanner>);
      print("List of Banners fetched from firebase ${listOfbanners}");
      return listOfbanners;
    } on Exception catch (e) {
      print('Firebase api error : $e');
      return [];
    } catch (e) {
      print('error : $e');
      return [];
    }
  }

  Future<List<ShopCategory?>> getAllShopCategories() async {
    print("-------------------------------------------------");
    print("Fetching List of ShopsCategories");
    print("***************************");

    try {
      final CollectionReference shopsCategoryCollection =
          FirebaseFirestore.instance.collection('ShopCategories');
      print(shopsCategoryCollection);
      QuerySnapshot querySnapshot = await shopsCategoryCollection.get();
      print(querySnapshot.docs.toString());
      List<ShopCategory?> listOfShopsCategory = querySnapshot.docs
          .map((doc) =>
              ShopCategory.fromJson(doc.data() as Map<String, dynamic>))
          .toList();

      // Iterable<Shop> iterableListOfShops = listOfShops.cast<Shop>();

      print("List of Shops fetched from firebase ${listOfShopsCategory}");
      return listOfShopsCategory;
    } on Exception catch (e) {
      print('Amplify api error : $e');
      return []; // Return an empty list when an exception occurs
    } catch (e) {
      print('error : $e');
      return []; // Return an empty list when an exception occurs
    }
  }

  Future<List<Shop?>> getAllNerbyShops() async {
    print("-------------------------------------------------");
    print("Fetching List of Shops Request triggered");
    print("***************************");
    try {
      final CollectionReference shopsCollection =
          FirebaseFirestore.instance.collection('Shops');
      print(shopsCollection);
      QuerySnapshot querySnapshot = await shopsCollection.get();
      print(querySnapshot.docs.toString());
      List<Shop?> listOfShops = querySnapshot.docs
          .map((doc) => Shop.fromJson(doc.data() as Map<String, dynamic>))
          .toList();

      // Iterable<Shop> iterableListOfShops = listOfShops.cast<Shop>();

      print("List of Shops fetched from firebase ${listOfShops}");
      return listOfShops;
    } on Exception catch (e) {
      print('firebase API error: $e');
      return []; // Return an empty list when an exception occurs
    } catch (e) {
      print('Error: $e');
      return []; // Return an empty list when an exception occurs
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

  Future<List<Product?>> getAllProducts() async {
    print("-------------------------------------------------");
    print("Fetching List of Products Request triggered");
    print("***************************");
    List<Product?> listOfProducts = [];
    try {
      final CollectionReference productsCollection =
          FirebaseFirestore.instance.collection('Products');
      print(productsCollection);
      QuerySnapshot querySnapshot = await productsCollection.get();
      print(querySnapshot.docs.toString());
      // List<Product?> listOfProducts = querySnapshot.docs
      //     .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
      //     .toList();

      for (int i = 0; i < querySnapshot.docs.length; i++) {
        var doc = querySnapshot.docs[i];

        try {
          Product? product =
              Product.fromJson(doc.data() as Map<String, dynamic>);
          listOfProducts.add(product);
          print('Iteration $i: Product detail added: ${product?.barcode}');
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

  RxBool isShopFavorite({required String shopId}) {
    return (allFavoriteShops.where((UserShopFavourite element) {
      return element.shopID == shopId;
    }).isNotEmpty)
        .obs;
  }

  Future<void> toggleFavorite({
    required bool isFavValue,
    required Shop favShopItem,
  }) async {
    if (UserService.to.amplifyUser.value != null) {
      if (isFavValue) {
        print(allFavoriteShops
            .where((element) => element.shopID == favShopItem.id)
            .isNotEmpty);
        final UserShopFavourite _favoriteItem = allFavoriteShops
            .singleWhere((element) => element.shopID == favShopItem.id);
        try {
          // await _amplifyServices.api
          //     .mutate(
          //         request: GraphQLRequest(
          //       document: CustomMutations.removeFavorite,
          //       variables: {
          //         "id": _favoriteItem.id,
          //       },
          //     ))
          //     .response
          //     .then(
          //   (_response) {
          //     final _responseData = jsonDecode(_response.data);
          //     if (_responseData['deleteUserShopFavourite']['_deleted'] ==
          //             true &&
          //         _responseData['deleteUserShopFavourite']['_version'] == 2) {
          //       BotToast.showText(text: 'Favourites removed'.tr);
          //       final UserShopFavourite _favoriteItem =
          //           UserShopFavourite.fromJson(
          //               _responseData['deleteUserShopFavourite']);
          //       if (allFavoriteShops.contains(_favoriteItem)) {
          //         allFavoriteShops.remove(_favoriteItem);
          //       }
          //     }
          //   },
          // );
        } on Exception catch (e) {
          print('Amplify api error : $e');
        } catch (e) {
          print('error : $e');
        }
      } else {
        UserShopFavourite _favoriteItem = UserShopFavourite(
          usersID: UserService.to.amplifyUser.value!.id,
          shopID: favShopItem.id,
        );
        try {
          // _amplifyServices.api
          //     .mutate(
          //         request: GraphQLRequest(
          //       document: CustomMutations.addFavorite,
          //       variables: _favoriteItem.toJson(),
          //     ))
          //     .response
          //     .then(
          //   (_response) {
          //     final _responseData = jsonDecode(_response.data);
          //     if (_responseData['createUserShopFavourite']['_deleted'] ==
          //             null &&
          //         _responseData['createUserShopFavourite']['_version'] == 1) {
          //       BotToast.showText(text: 'Favourites added'.tr);
          //       final UserShopFavourite _favoriteItem =
          //           UserShopFavourite.fromJson(
          //               _responseData['createUserShopFavourite']);
          //       if (!allFavoriteShops.contains(_favoriteItem)) {
          //         allFavoriteShops.add(_favoriteItem);
          //       }
          //     }
          //   },
          // );
        } on Exception catch (e) {
          print('Amplify api error : $e');
        } catch (e) {
          print('error : $e');
        }
      }
    } else {
      Get.toNamed(Routes.AUTH_THEN(Get.currentRoute));
    }
  }

  Future<void> getFavorites(String userId) async {
    allFavoriteShops.clear();
    try {
      // await _amplifyServices.api
      //     .query(
      //       request: GraphQLRequest(
      //         document: CustomQueries.getAllFavoriteShops,
      //         variables: {
      //           "userID": userId,
      //         },
      //       ),
      //     )
      //     .response
      //     .then(
      //   (_response) async {
      //     final _responseData = jsonDecode(_response.data);
      //     Get.log("65" + _responseData.toString());
      //     if (_responseData['syncUserShopFavourites']['items'].isNotEmpty) {
      //       for (var _favoriteShop in _responseData['syncUserShopFavourites']
      //           ['items']) {
      //         if (_favoriteShop['_deleted'] == null) {
      //           final UserShopFavourite _favoriteItem =
      //               UserShopFavourite.fromJson(_favoriteShop);
      //           if (!allFavoriteShops.contains(_favoriteItem)) {
      //             allFavoriteShops.add(_favoriteItem);
      //           }
      //         }
      //       }
      //       Get.log("845" + allFavoriteShops.toString());
      //     }
      //   },
      // );
    } on Exception catch (e) {
      print('Failed to establish subscription: $e');
    } catch (e) {
      print('error : $e');
    }
  }

  Future<List<Product>> getProductsByShopID({required String shopId}) async {
    List<Product> _allProducts = [];

    // return _allProducts;
    print("Getting Products List");
    try {
      final CollectionReference productsCollection =
          FirebaseFirestore.instance.collection('Products');
      print(productsCollection);
      QuerySnapshot querySnapshot = await productsCollection.get();
      print(querySnapshot.docs.toString());
      List<Product> listOfProducts = querySnapshot.docs
          .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
          .toList();

      Iterable<Product> iterableListOfProducts = listOfProducts.cast<Product>();

      print("List of Products fetched from firebase ${listOfProducts}");
      return listOfProducts;
    } catch (e) {
      Get.log(e.toString());
      return _allProducts;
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
