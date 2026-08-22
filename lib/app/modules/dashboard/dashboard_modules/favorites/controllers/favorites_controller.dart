import 'package:get/get.dart';
import 'package:vds_ecom/models/Shop.dart';
import 'package:vds_ecom/services/data_service.dart';
import 'package:vds_ecom/services/user_service.dart';

class FavoritesController extends GetxController {
  final DataService _dataService = DataService.to;
  final UserService _userService = UserService.to;

  RxList<Shop> get favoriteShops => _dataService.allFavoriteShops;

  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    _fetchFavorites();
    super.onInit();
  }

  Future<void> _fetchFavorites() async {
    isLoading(true);
    final String? uid = _userService.amplifyUser.value?.id;
    if (uid != null) {
      await _dataService.getFavorites(uid);
    }
    isLoading(false);
  }

  Future<void> refreshData() => _fetchFavorites();
}
