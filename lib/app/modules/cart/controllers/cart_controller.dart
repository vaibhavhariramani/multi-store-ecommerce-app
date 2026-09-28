import 'package:bot_toast/bot_toast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../constants/order_status.dart';
import '../../../../models/Address.dart';
import '../../../../models/CartItem.dart';
import '../../../../models/Product.dart';
import '../../../../models/Shop.dart';
import '../../../../services/address_service.dart';
import '../../../../services/data_service.dart';
import '../../../../services/user_service.dart';
import '../../../routes/app_pages.dart';

class CartController extends GetxController {
  static CartController get to => Get.find<CartController>();

  static const String _storageKey = 'cart_items';

  final GetStorage _storage = GetStorage();
  final UserService _userService = UserService.to;
  final AddressService _addressService = AddressService.to;
  final DataService _dataService = DataService.to;

  final RxList<CartItem> items = RxList<CartItem>();
  final RxBool isPlacingOrder = false.obs;
  final RxString deliveryAddress = ''.obs;
  final RxString deliveryPhone = ''.obs;
  final RxString selectedAddressId = ''.obs;
  final Rx<double?> deliveryLatitude = Rx<double?>(null);
  final Rx<double?> deliveryLongitude = Rx<double?>(null);

  bool get hasDeliveryDetails =>
      deliveryAddress.value.trim().isNotEmpty && deliveryPhone.value.trim().isNotEmpty;

  void selectAddress(Address address) {
    selectedAddressId.value = address.id;
    deliveryAddress.value = address.fullAddress;
    deliveryPhone.value = address.phone;
    deliveryLatitude.value = address.latitude;
    deliveryLongitude.value = address.longitude;
  }

  int get itemCount => items.fold(0, (int sum, CartItem i) => sum + i.quantity);

  double get subtotal =>
      items.fold(0.0, (double sum, CartItem i) => sum + i.lineTotal);

  String get currencyType => items.isEmpty ? '' : items.first.currencyType;

  @override
  void onInit() {
    _loadFromStorage();
    deliveryPhone.value = _userService.amplifyUser.value?.phone ?? '';
    deliveryAddress.value = _userService.amplifyUser.value?.address ?? '';
    final Address? saved = _addressService.defaultAddress;
    if (saved != null) selectAddress(saved);
    ever(_addressService.addresses, (List<Address> addresses) {
      if (selectedAddressId.value.isEmpty && addresses.isNotEmpty) {
        selectAddress(_addressService.defaultAddress ?? addresses.first);
      }
    });
    super.onInit();
  }

  void _loadFromStorage() {
    final List<dynamic>? raw = _storage.read<List>(_storageKey);
    if (raw == null) return;
    items.assignAll(
      raw.map((dynamic e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map))),
    );
  }

  void _persist() {
    _storage.write(_storageKey, items.map((CartItem i) => i.toJson()).toList());
  }

  void addToCart(Product product, {int quantity = 1}) {
    HapticFeedback.lightImpact();
    final String id = product.id ?? product.barcode ?? '';
    final int existingIndex = items.indexWhere((CartItem i) => i.productId == id);
    if (existingIndex >= 0) {
      items[existingIndex].quantity += quantity;
      items.refresh();
    } else {
      items.add(CartItem.fromProduct(product, quantity: quantity));
    }
    _persist();
    BotToast.showText(text: 'Added to cart'.tr, duration: 1500.milliseconds);
  }

  void incrementQuantity(String productId) {
    final int index = items.indexWhere((CartItem i) => i.productId == productId);
    if (index < 0) return;
    HapticFeedback.selectionClick();
    items[index].quantity += 1;
    items.refresh();
    _persist();
  }

  void decrementQuantity(String productId) {
    final int index = items.indexWhere((CartItem i) => i.productId == productId);
    if (index < 0) return;
    HapticFeedback.selectionClick();
    if (items[index].quantity <= 1) {
      removeItem(productId);
      return;
    }
    items[index].quantity -= 1;
    items.refresh();
    _persist();
  }

  void removeItem(String productId) {
    items.removeWhere((CartItem i) => i.productId == productId);
    _persist();
  }

  void clearCart() {
    items.clear();
    _persist();
  }

  int quantityInCart(String productId) {
    final CartItem? existing = items.firstWhereOrNull(
      (CartItem i) => i.productId == productId,
    );
    return existing?.quantity ?? 0;
  }

  /// The name of the first cart item's shop that's no longer within the
  /// customer's current region, or null if every shop in the cart still is.
  /// Looks shops up (and lets DataService cache them) rather than trusting
  /// whatever region the item happened to be in when it was added, since
  /// the customer may have switched location since then.
  Future<String?> _firstOutOfRegionShopName() async {
    final Set<String> shopIds =
        items.map((CartItem i) => i.shopId ?? '').where((String id) => id.isNotEmpty).toSet();
    for (final String shopId in shopIds) {
      final Shop? shop = await _dataService.getShopById(shopId);
      if (shop != null && !_dataService.isShopInCurrentRegion(shop)) {
        return shop.name ?? 'A store in your cart'.tr;
      }
    }
    return null;
  }

  /// Places a cash-on-delivery / manual-fulfillment order. There's no
  /// payment gateway wired up yet, so this is the entire "checkout" flow.
  ///
  /// Writes into `OnlineOrders` + `Items` - the collections and field
  /// shapes the shop-admin panel actually reads (see
  /// lib/models/Orders.dart and lib/app/modules/orders/views/items_details.dart
  /// in the admin panel repo) - rather than a bespoke shape only this app
  /// understands, so orders placed here actually show up for the shop
  /// admin. Since the admin's order screens are scoped to one shop at a
  /// time (`where('shopId', isEqualTo: shopId)`), a cart spanning multiple
  /// shops is split into one order per shop.
  Future<bool> placeOrder() async {
    if (items.isEmpty) return false;
    if (!_userService.isLoggedIn) {
      Get.toNamed(Routes.AUTH_THEN(Get.currentRoute));
      return false;
    }
    if (!hasDeliveryDetails) {
      BotToast.showText(
        text: 'Please add a delivery address and phone number first.'.tr,
        duration: 2.seconds,
      );
      return false;
    }

    // A cart can carry items across a location switch (it isn't cleared
    // just because the customer picked a different address) - block
    // checkout rather than silently deliver an order to/from a shop the
    // customer can no longer actually reach from where they're ordering.
    final String? outOfRegionShop = await _firstOutOfRegionShopName();
    if (outOfRegionShop != null) {
      BotToast.showText(
        text: '$outOfRegionShop ' +
            'is outside your selected location. Remove it or switch back to place this order.'.tr,
        duration: 3.seconds,
      );
      return false;
    }

    isPlacingOrder(true);
    try {
      final String uid = _userService.amplifyUser.value?.id ?? '';
      final String customerName = _userService.amplifyUser.value?.fullName ?? '';
      final String customerPhone = deliveryPhone.value.trim();
      final String customerAddress = deliveryAddress.value.trim();
      final FirebaseFirestore firestore = FirebaseFirestore.instance;

      final Map<String, List<CartItem>> itemsByShop = {};
      for (final CartItem item in items) {
        final String shopKey = (item.shopId ?? '').isEmpty ? 'unknown' : item.shopId!;
        itemsByShop.putIfAbsent(shopKey, () => []).add(item);
      }

      for (final MapEntry<String, List<CartItem>> shopItems in itemsByShop.entries) {
        final DocumentReference orderRef = firestore.collection('OnlineOrders').doc();
        final double shopSubtotal =
            shopItems.value.fold(0.0, (double sum, CartItem i) => sum + i.lineTotal);

        // Lets the merchant's own admin panel find this order by owner uid
        // in addition to shopId - best-effort only, a lookup failure must
        // never block placing the order itself.
        String? merchantId;
        if (shopItems.key != 'unknown') {
          try {
            final DocumentSnapshot shopDoc =
                await firestore.collection('Shops').doc(shopItems.key).get();
            merchantId = (shopDoc.data() as Map<String, dynamic>?)?['shopAdmin'] as String?;
          } catch (e) {
            Get.log('placeOrder: could not resolve merchantId for ${shopItems.key}: $e');
          }
        }

        await orderRef.set({
          'id': orderRef.id,
          'cartId': orderRef.id,
          'shopId': shopItems.key,
          'merchantId': merchantId,
          'customerUid': uid,
          'name': customerName,
          'phone': customerPhone,
          'address': customerAddress,
          'latitude': deliveryLatitude.value,
          'longitude': deliveryLongitude.value,
          'pincode': '',
          'total': shopSubtotal,
          'currencyType': shopItems.value.first.currencyType,
          'status': OrderStatus.placed,
          'paymentMethod': 'COD',
          'paymentStatus': 'pending',
          'deliveryMethod': 'delivery',
          'deliveryCharges': '0',
          'DateOfDelivery': null,
          'riderId': null,
          'riderName': null,
          'riderPhone': null,
          'dateOfOrder': FieldValue.serverTimestamp(),
          'booking': FieldValue.serverTimestamp(),
        });

        final WriteBatch batch = firestore.batch();
        for (final CartItem item in shopItems.value) {
          final DocumentReference itemRef = firestore.collection('Items').doc();
          batch.set(itemRef, {
            'orderID': orderRef.id,
            'productId': item.productId,
            'name': item.name,
            'image': item.image,
            'description': item.name,
            'pieces': item.quantity,
            'price': item.unitPrice,
            'total': item.lineTotal,
          });
        }
        await batch.commit();
      }

      clearCart();
      HapticFeedback.mediumImpact();
      BotToast.showText(
        text: 'Order placed! Pay on delivery.'.tr,
        duration: 3.seconds,
      );
      return true;
    } catch (e) {
      Get.log('placeOrder error: $e');
      BotToast.showText(
        text: 'Could not place order. Please try again.'.tr,
        duration: 3.seconds,
      );
      return false;
    } finally {
      isPlacingOrder(false);
    }
  }
}
