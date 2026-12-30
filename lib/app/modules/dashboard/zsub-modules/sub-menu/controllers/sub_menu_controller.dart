import 'dart:async';

import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../../../models/Magazines.dart';
import '../../../../../../models/Product.dart';
import '../../../../../../models/ProductDealType.dart';
import '../../../../../../models/Shop.dart';
import '../../../../../../models/ShopCategory.dart';
import '../../../../../../models/list_type.dart';
import '../../../../../../services/data_service.dart';
import '../../../../../forms/search_form.dart';
import '../../../dashboard_modules/home/controllers/home_controller.dart';

class SubMenuController extends GetxController {
  final HomeController _homeController = HomeController.to;
  final Rx<ListType?> listType = Rx<ListType?>(null);

  final Rx<ShopCategory?> _parentShopCategory = Rx<ShopCategory?>(null);

  final RxList<Shop> allNerbyShops = RxList<Shop>();

  final RxList<Magazines> allOfferMagazines = RxList<Magazines>();

  final RxList<Shop> allShopsByCategory = RxList<Shop>();

  final RxList<Product> allHotDealProducts = RxList<Product>();

  final RxBool subMenuLoading = false.obs, isSearchVisible = false.obs;

  final FormGroup searchForm = SearchForm.form;

  final RxString searchQuery = ''.obs;

  final RxString title = ''.obs;
  final Rx<ProductDealType?> deal_type = Rx<ProductDealType?>(null);
  static final DataService _dataService = DataService.to;

  StreamSubscription<dynamic>? _searchSubscription;

  @override
  void onInit() {
    _searchSubscription = searchForm.control('search').valueChanges.listen((event) {
      searchQuery(event);
    });
    subMenuLoading(true);
    if (Get.arguments != null) {
      listType(Get.arguments['list-type']);
      title(Get.arguments['title']);
      deal_type(Get.arguments['deal_type']);
      if (Get.arguments.containsKey('category')) {
        _parentShopCategory(Get.arguments['category']);
      }
    }
    _fetchData();
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    _searchSubscription?.cancel();
    searchForm.reset();
    super.onClose();
  }

  void _resetData() {
    allNerbyShops.clear();
    allOfferMagazines.clear();
    allShopsByCategory.clear();
    allHotDealProducts.clear();
    subMenuLoading(true);
  }

  Future<void> refreshData() async {
    _homeController.refreshData;
    _resetData();
    _fetchData();
  }

  void _fetchData() async {
    switch (listType.value!) {
      case ListType.CategoryList:
        break;
      case ListType.ShopList:
        if (_parentShopCategory.value == null) {
          await _fetchAllNerbyShops();
        } else {
          await _fetchAllShopsByCategory();
        }
        break;
      case ListType.MagazineList:
        await _fetchAllOfferMagazines();
        break;
      case ListType.ProductList:
        await _fetchAllHotDeals();
        break;
    }
  }

  Future<void> _fetchAllNerbyShops() async {
    allNerbyShops.clear();
    allNerbyShops.addAll(_dataService.allNearbyShops);
    subMenuLoading(false);
  }

  Future<void> _fetchAllOfferMagazines() async {
    allOfferMagazines.clear();
    allOfferMagazines.addAll(_dataService.allOfferMagazines);
    // allOfferMagazines.sort(
    //   (a, b) => b.uploaded_on!.compareTo(a.uploaded_on!),
    // );
    subMenuLoading(false);
  }

  Future<void> _fetchAllShopsByCategory() async {
    if (_parentShopCategory.value == null) {
      allShopsByCategory.clear();
    } else {
      await _dataService
          .getShopsByCategory(categoryName: _parentShopCategory.value!.category_name ?? '')
          .then(
        (List<Shop> _response) async {
          allShopsByCategory.clear();
          allShopsByCategory.addAll(_response);
          subMenuLoading(false);
        },
      );
    }
  }

  Future<void> _fetchAllHotDeals() async {
    allHotDealProducts.clear();
    // `_dataService.allProducts` is never populated (only Home's own
    // `todaysHotDealProducts` copy is) - fetching directly here is what
    // this page actually needs, and DataService's own TTL cache means this
    // is a no-op network call when Home already warmed it up.
    final List<Product?> products = await _dataService.getAllProducts();
    allHotDealProducts.addAll(products.whereType<Product>());
    subMenuLoading(false);
  }
}
