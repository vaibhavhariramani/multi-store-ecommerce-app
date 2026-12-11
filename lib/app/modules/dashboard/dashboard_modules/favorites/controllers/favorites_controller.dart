import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/models/Shop.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';
import 'package:multi_store_ecommerce_app/services/user_service.dart';

class FavoritesController extends GetxController {
  final DataService _dataService = DataService.to;
  final UserService _userService = UserService.to;

  /// Scoped to the customer's current region - a shop favorited while
  /// visiting another city shouldn't keep showing up (and being orderable)
  /// once they've switched location entirely. Favorites saved before this
  /// filtering existed, with no stored city/coordinates, are treated as
  /// "no location data" and shown regardless (see isShopInCurrentRegion).
  List<Shop> get favoriteShops => _dataService.filterToCurrentRegion(_dataService.allFavoriteShops);

  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    _fetchFavorites();
    // This controller is created once (dashboard tabs stay mounted across
    // switches) and often before the user has signed in yet, so the
    // onInit() fetch above finds no uid and skips straight to an empty
    // list. Without this listener, favorites never actually loaded until
    // the tab itself was torn down and rebuilt - logging in didn't help.
    ever(_userService.firebaseUser, (_) => _fetchFavorites());
    super.onInit();
  }

  Future<void> _fetchFavorites() async {
    isLoading(true);
    // `firebaseUser`, not `amplifyUser` (the Firestore profile) - the latter
    // only populates after an extra round trip once login completes, so
    // reading it here could still see null right when the `ever` listener
    // above fires and skip the fetch it was added to trigger.
    final String? uid = _userService.firebaseUser.value?.uid;
    if (uid != null) {
      await _dataService.getFavorites(uid);
    }
    isLoading(false);
  }

  Future<void> refreshData() => _fetchFavorites();
}
