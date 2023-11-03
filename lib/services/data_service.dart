import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
// import 'package:amplify_api/amplify_api.dart';
import 'package:bot_toast/bot_toast.dart';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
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
    // if (_amplifyServices.isAmlifyConfigured.value) {
    await _getAllNearbyAdBanners();
    await _getAllShopCategories();
    await _getAllNerbyShops();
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

  Future<void> _getAllNearbyAdBanners() async {
    print(_locationServices.currentLocation.value?.longitude);
    try {
      await http
          .get(Uri.parse(
              'https://YOUR_API_ID.execute-api.us-east-2.amazonaws.com/advertisment?longitude=${_locationServices.currentLocation.value?.longitude ?? 0}&latitude=${_locationServices.currentLocation.value?.latitude ?? 0}&range=100'))
          .then(
        (_response) async {
          final _responseData = jsonDecode(_response.body);
          if (_responseData['Items'] != null) {
            List<dynamic> data = _responseData["Items"];
            Get.log("banners" + data.toString());
            allNearbyAdBanners.clear();
            for (var _adBanner in data) {
              _adBanner['lon'] = double.tryParse(_adBanner['lon']);
              _adBanner['lat'] = double.tryParse(_adBanner['lat']);
              final AdvertisementBanner? _adBanneritem =
                  AdvertisementBanner.fromJson(_adBanner);
              isDataLoaded(true);
              if (!allNearbyAdBanners.contains(_adBanneritem)) {
                print(_adBanneritem!.id);
                allNearbyAdBanners.add(_adBanneritem);
              }
            }
          }
        },
      );
    } on Exception catch (e) {
      print('Amplify api error : $e');
    } catch (e) {
      print('error : $e');
    }
  }

  Future<void> _getAllShopCategories() async {
    try {
      // await _amplifyServices.api
      //     .query(
      //       request: GraphQLRequest(
      //         document: CustomQueries.shopCategoriesQuery,
      //       ),
      //     )
      //     .response
      //     .then(
      //   (_response) {
      //     final _responseData = jsonDecode(_response.data);
      //     if (_responseData['syncShopCategories']['items'].isNotEmpty) {
      //       allCategories.clear();
      //       for (var _category in _responseData['syncShopCategories']
      //           ['items']) {
      //         if (_category['_deleted'] == null) {
      //           final ShopCategory _categoryItem =
      //               ShopCategory.fromJson(_category);
      //           if (!allCategories.contains(_categoryItem)) {
      //             allCategories.add(_categoryItem);
      //           }
      //           isDataLoaded(true);
      //         }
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

  Future<void> _getAllNerbyShops() async {
    try {
      await http
          .get(Uri.parse(
              'https://YOUR_API_ID.execute-api.us-east-2.amazonaws.com/test/fetchlocation?longitude=${_locationServices.currentLocation.value?.longitude ?? 0}&latitude=${_locationServices.currentLocation.value?.latitude ?? 0}&range=100'))
          .then(
        (_response) async {
          final _responseData = jsonDecode(_response.body);
          if (_responseData['Items'] != null) {
            List<dynamic> data = _responseData["Items"];
            allNearbyShops.clear();
            for (var _shop in data) {
              _shop['lon'] = double.tryParse(_shop['lon']);
              _shop['lat'] = double.tryParse(_shop['lat']);
              _shop['rating'] = double.tryParse(_shop['rating']);
              final Shop? _shopitem = Shop.fromJson(_shop);
              isDataLoaded(true);
              if (!allNearbyShops.contains(_shopitem)) {
                allNearbyShops.add(_shopitem!);
              }
            }
          }
        },
      );
    } on Exception catch (e) {
      print('Amplify api error : $e');
    } catch (e) {
      print('error : $e');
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

  Future<void> getAllProducts() async {
    try {
      // await _amplifyServices.api
      //     .query(
      //       request: GraphQLRequest(
      //         document: CustomQueries.productListQuery,
      //       ),
      //     )
      //     .response
      //     .then(
      //   (_response) async {
      //     final _responseData = jsonDecode(_response.data);
      //     if (_responseData['syncProducts']['items'].isNotEmpty) {
      //       allProducts.clear();
      //       for (var _magazine in _responseData['syncProducts']['items']) {
      //         if (_magazine['_deleted'] == null) {
      //           final Product _magazineItem = Product.fromJson(_magazine);
      //           isDataLoaded(true);
      //           if (!allProducts.contains(_magazineItem)) {
      //             allProducts.add(_magazineItem);
      //             allProducts.sort(
      //               (a, b) => b.created_on!.compareTo(a.created_on!),
      //             );
      //           }
      //         }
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

  Future<List<Shop>> getShopsByCategory({required String categoryId}) async {
    List<Shop> _allShops = [];
    try {
      // await _amplifyServices.api
      //     .query(
      //       request: GraphQLRequest(
      //         document: CustomQueries.shopListByCategoryIDQuery,
      //         variables: {
      //           "categoryID": categoryId,
      //         },
      //       ),
      //     )
      //     .response
      //     .then(
      //   (_response) async {
      //     final _responseData = jsonDecode(_response.data);
      //     if (_responseData['syncShops']['items'].isNotEmpty) {
      //       _allShops.clear();
      //       for (var shop in _responseData['syncShops']['items']) {
      //         if (shop['_deleted'] == null) {
      //           final Shop _shopItem = Shop.fromJson(shop);
      //           await _locationServices
      //               .getShopDistance(
      //             latitude: _shopItem.lat ?? 0.0,
      //             longitude: _shopItem.lon ?? 0.0,
      //           )
      //               .then(
      //             (double _shopDistance) {
      //               if (_shopDistance <= 100) {
      //                 print('Nerby shops Distance: $_shopDistance');
      //                 isDataLoaded(true);
      //                 if (!_allShops.contains(_shopItem)) {
      //                   _allShops.add(_shopItem);
      //                 }
      //               } else {
      //                 print('All Shops Distance: $_shopDistance');
      //               }
      //             },
      //           );
      //         }
      //       }
      //     }
      //   },
      // );
    } on Exception catch (e) {
      print('Amplify api error : $e');
    } catch (e) {
      print('error : $e');
    }

    return _allShops;
  }

  Future<List<Shop>> getShopsById({required String shopId}) async {
    List<Shop> _allShops = [];
    print("1651 for " + shopId);
    try {
      // await _amplifyServices.api
      //     .query(
      //       request: GraphQLRequest(
      //         document: CustomQueries.shopByIdQuery,
      //         variables: {
      //           "shopID": shopId,
      //         },
      //       ),
      //     )
      //     .response
      //     .then(
      //   (_response) async {
      //     final _responseData = jsonDecode(_response.data);
      //     print("46546" + _responseData.toString());
      //     if (_responseData['syncShops']['items'].isNotEmpty) {
      //       _allShops.clear();
      //       for (var shop in _responseData['syncShops']['items']) {
      //         final Shop _shopItem = Shop.fromJson(shop);
      //         if (!_allShops.contains(_shopItem)) {
      //           _allShops.add(_shopItem);
      //         }
      //       }
      //     }
      //   },
      // );
    } on Exception catch (e) {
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
    // try {
    //   await _amplifyServices.api
    //       .query(
    //         request: GraphQLRequest(
    //           document: CustomQueries.shopProductsListfiltered,
    //           variables: {
    //             "id": shopId,
    //             "time": DateTime.now().toIso8601String(),
    //           },
    //         ),
    //       )
    //       .response
    //       .then(
    //     (_response) async {
    //       final _responseData = jsonDecode(_response.data);
    //       if (_responseData['searchProducts']['items'].isNotEmpty) {
    //         _allProducts.clear();
    //         for (var _product in _responseData['searchProducts']['items']) {
    //           if (_product['_deleted'] == null) {
    //             final Product _productItem = Product.fromJson(_product);
    //             isDataLoaded(true);
    //             if (!_allProducts.contains(_productItem) &&
    //                 _productItem.available_from!
    //                     .getDateTimeInUtc()
    //                     .isBefore(DateTime.now()) &&
    //                 _productItem.expires_on!
    //                     .getDateTimeInUtc()
    //                     .isAfter(DateTime.now())) {
    //               _allProducts.add(_productItem);
    //             }
    //           }
    //         }
    //       }
    //     },
    //   );
    // } on ApiException catch (e) {
    //   print('Amplify api error : $e');
    // } catch (e) {
    //   print('error : $e');
    // }

    // return _allProducts;
    print("Getting Products 44");
    try {
      var url = Uri.parse(
          'https://YOUR_APPSYNC_ID.appsync-api.us-east-2.amazonaws.com/graphql');
      String sg = """query MyQuery {
      listProducts(
        filter: {
          shopID: {eq: "$shopId"}, 
          is_published: {ne: false}, 
          available_from: {
            le: "${DateTime.now().toIso8601String()}"
          }, 
          expires_on: {
            ge: "${DateTime.now().toIso8601String()}"
          },
        },
        limit: 1000
      ) {
        items {
          updatedAt
          start_date
          sku
          shopID
          product_description
          product_category
          price
          offer_title
          offer_description
          name
          is_published
          is_available
          img_token
          id
          has_offer
          expires_on
          discount
          deal_type
          currency_type
          created_on
          createdAt
          available_from
          _lastChangedAt
          _deleted
          _version
        }
        nextToken
      }
    }""";
      var response = await http.post(url,
          headers: {'x-api-key': 'YOUR_APPSYNC_API_KEY'},
          body: json.encode({'query': sg}));
      print("154");
      print(response.body);
      for (var item in jsonDecode(response.body)["data"]["listProducts"]
          ['items']) {
        _allProducts.add(Product.fromJson(item));
      }

      while (jsonDecode(response.body)["data"]["listProducts"]["nextToken"] !=
          null) {
        response = await http.post(url,
            headers: {'x-api-key': 'YOUR_APPSYNC_API_KEY'},
            body: json.encode({
              'query': """query MyQuery {
      listProducts(
        filter: {
          shopID: {eq: "$shopId"}, 
          is_published: {ne: false}, 
          available_from: {le: "${DateTime.now().toIso8601String()}"}, 
          expires_on: {ge: "${DateTime.now().toIso8601String()}"},
        }
        limit: 1000, 
        nextToken: "${jsonDecode(response.body)["data"]["listProducts"]["nextToken"]}"
      ) {
        items {
          updatedAt
          start_date
          sku
          shopID
          product_description
          product_category
          price
          offer_title
          offer_description
          name
          is_published
          is_available
          img_token
          id
          has_offer
          expires_on
          discount
          deal_type
          currency_type
          created_on
          createdAt
          available_from
          _lastChangedAt
          _deleted
          _version
        }
        nextToken
      }
    }"""
            }));
        print(response.body);
        for (var item in jsonDecode(response.body)["data"]["listProducts"]
            ['items']) {
          _allProducts.add(Product.fromJson(item));
        }
      }
      return _allProducts;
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
