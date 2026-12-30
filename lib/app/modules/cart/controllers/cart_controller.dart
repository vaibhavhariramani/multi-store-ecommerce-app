import 'package:bot_toast/bot_toast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../models/Address.dart';
import '../../../../models/CartItem.dart';
import '../../../../models/Product.dart';
import '../../../../models/Shop.dart';
import '../../../../services/address_service.dart';
import '../../../../services/data_service.dart';
import '../../../../services/payment/razorpay_checkout.dart';
import '../../../../services/user_service.dart';
import '../../../routes/app_pages.dart';
import '../order_placer.dart';

/// Online payment needs the `createRazorpayOrder` and `verifyRazorpayPayment`
/// Cloud Functions. Until a project has them, checkout offers cash on delivery
/// only. Turn it on with `--dart-define=ENABLE_ONLINE_PAYMENTS=true`.
const bool onlinePaymentsEnabled = bool.fromEnvironment('ENABLE_ONLINE_PAYMENTS');

/// How the customer pays for an order. Stored on `OnlineOrders.paymentMethod`
/// as these exact strings.
class PaymentMethods {
  PaymentMethods._();
  static const String cod = 'COD';
  static const String online = 'ONLINE';
}

class CartController extends GetxController {
  static CartController get to => Get.find<CartController>();

  static const String _storageKey = 'cart_items';

  final GetStorage _storage = GetStorage();
  final UserService _userService = UserService.to;
  final AddressService _addressService = AddressService.to;
  final DataService _dataService = DataService.to;

  final RxList<CartItem> items = RxList<CartItem>();
  final RxBool isPlacingOrder = false.obs;

  /// Ids of the order(s) created by the last successful checkout - one per
  /// shop in the cart.
  final RxList<String> lastPlacedOrderIds = RxList<String>();
  final RxString deliveryAddress = ''.obs;
  final RxString deliveryPhone = ''.obs;
  final RxString selectedAddressId = ''.obs;
  final Rx<double?> deliveryLatitude = Rx<double?>(null);
  final Rx<double?> deliveryLongitude = Rx<double?>(null);
  final RxString paymentMethod = PaymentMethods.cod.obs;

  bool get isOnlinePayment => paymentMethod.value == PaymentMethods.online;

  /// Online payment needs Razorpay support on this platform, and Razorpay
  /// only takes INR. GUESS: an empty currencyType means INR (India-first).
  bool canPayOnlineFor(Iterable<CartItem> cartItems) =>
      onlinePaymentsEnabled &&
      isOnlinePaymentSupported &&
      cartItems.isNotEmpty &&
      cartItems.every((CartItem i) {
        final String c = i.currencyType.trim().toUpperCase();
        return c.isEmpty || c == 'INR' || c == '₹' || c == 'RS';
      });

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

  /// How many separate orders checkout will create (one per shop).
  int get shopCount => groupCartByShop(items).length;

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
  Future<String?> _firstOutOfRegionShopName(List<CartItem> orderItems) async {
    final Set<String> shopIds =
        orderItems.map((CartItem i) => i.shopId ?? '').where((String id) => id.isNotEmpty).toSet();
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
  Future<bool> placeOrder({String? shopId}) async {
    // A second tap while the region check below is still awaiting would
    // otherwise place the same cart twice.
    if (isPlacingOrder.value) return false;
    final List<CartItem> orderItems = shopId == null
        ? items.toList()
        : items.where((CartItem i) => i.shopId == shopId).toList();
    if (orderItems.isEmpty) return false;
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
    final String? outOfRegionShop = await _firstOutOfRegionShopName(orderItems);
    if (outOfRegionShop != null) {
      BotToast.showText(
        text: '$outOfRegionShop ' +
            'is outside your selected location. Remove it or switch back to place this order.'.tr,
        duration: 3.seconds,
      );
      return false;
    }

    if (isOnlinePayment) {
      if (!canPayOnlineFor(orderItems)) {
        BotToast.showText(
          text: 'Online payment is not available for this order. Please choose Cash on Delivery.'.tr,
          duration: 3.seconds,
        );
        return false;
      }
      return _payOnlineAndPlaceOrder(orderItems);
    }
    return _placeCodOrder(orderItems);
  }

  /// Removes just the items that were ordered (all of them for the main
  /// cart, one shop's for a storefront cart).
  void _removeOrderedItems(List<CartItem> orderItems) {
    final Set<String> ids = orderItems.map((CartItem i) => i.productId).toSet();
    items.removeWhere((CartItem i) => ids.contains(i.productId));
    _persist();
  }

  /// Online payment: the `createRazorpayOrder` Cloud Function re-prices the
  /// cart from Firestore and opens a Razorpay order; after the customer
  /// pays, `verifyRazorpayPayment` checks Razorpay's signature server-side
  /// and only then writes the OnlineOrders docs (see functions/payments.js
  /// in the admin panel repo). The app never writes a "paid" order itself.
  Future<bool> _payOnlineAndPlaceOrder(List<CartItem> orderItems) async {
    isPlacingOrder(true);
    final FirebaseFunctions functions = FirebaseFunctions.instance;
    try {
      final HttpsCallableResult<dynamic> created =
          await functions.httpsCallable('createRazorpayOrder').call(<String, dynamic>{
        'items': orderItems
            .map((CartItem i) => <String, dynamic>{
                  'productId': i.productId,
                  'shopId': i.shopId,
                  'quantity': i.quantity,
                })
            .toList(),
        'delivery': <String, dynamic>{
          'name': _userService.amplifyUser.value?.fullName ?? '',
          'phone': deliveryPhone.value.trim(),
          'address': deliveryAddress.value.trim(),
          'latitude': deliveryLatitude.value,
          'longitude': deliveryLongitude.value,
        },
      });
      final Map<String, dynamic> order = Map<String, dynamic>.from(created.data as Map);
      final String checkoutId = order['checkoutId'] as String;

      final RazorpayCheckoutResult result = await openRazorpayCheckout(
        RazorpayCheckoutOptions(
          keyId: order['keyId'] as String,
          orderId: order['razorpayOrderId'] as String,
          amountPaise: (order['amount'] as num).toInt(),
          currency: (order['currency'] as String?) ?? 'INR',
          prefillName: _userService.amplifyUser.value?.fullName,
          prefillContact: deliveryPhone.value.trim(),
          prefillEmail: _userService.amplifyUser.value?.email,
        ),
      );

      switch (result.outcome) {
        case RazorpayOutcome.cancelled:
          BotToast.showText(text: 'Payment cancelled. Your cart is saved.'.tr, duration: 2.seconds);
          return false;
        case RazorpayOutcome.failed:
          BotToast.showText(
            text: '${'Payment failed'.tr}: ${result.errorMessage ?? ''}'.trim(),
            duration: 3.seconds,
          );
          return false;
        case RazorpayOutcome.success:
          break;
      }

      try {
        await functions.httpsCallable('verifyRazorpayPayment').call(<String, dynamic>{
          'checkoutId': checkoutId,
          'razorpayOrderId': result.orderId,
          'razorpayPaymentId': result.paymentId,
          'razorpaySignature': result.signature,
        });
        _removeOrderedItems(orderItems);
        HapticFeedback.mediumImpact();
        BotToast.showText(text: 'Payment successful! Order placed.'.tr, duration: 3.seconds);
        return true;
      } catch (e) {
        // The money has moved, so don't make the customer pay again: the
        // Razorpay webhook creates the order server-side even if this
        // verify call never got through.
        Get.log('verifyRazorpayPayment error: $e');
        _removeOrderedItems(orderItems);
        BotToast.showText(
          text: 'Payment received. Your order will appear in My Orders shortly.'.tr,
          duration: 4.seconds,
        );
        return true;
      }
    } on FirebaseFunctionsException catch (e) {
      Get.log('createRazorpayOrder error: ${e.code} ${e.message}');
      BotToast.showText(
        text: e.message ?? 'Could not start payment. Please try again.'.tr,
        duration: 3.seconds,
      );
      return false;
    } catch (e) {
      Get.log('online checkout error: $e');
      BotToast.showText(text: 'Could not start payment. Please try again.'.tr, duration: 3.seconds);
      return false;
    } finally {
      isPlacingOrder(false);
    }
  }

  /// Cash on delivery / manual fulfillment.
  ///
  /// Writes into `OnlineOrders` + `Items` - the collections and field
  /// shapes the shop-admin panel actually reads (see
  /// lib/models/Orders.dart and lib/app/modules/orders/views/items_details.dart
  /// in the admin panel repo) - rather than a bespoke shape only this app
  /// understands, so orders placed here actually show up for the shop
  /// admin. Since the admin's order screens are scoped to one shop at a
  /// time (`where('shopId', isEqualTo: shopId)`), a cart spanning multiple
  /// shops is split into one order per shop.
  Future<bool> _placeCodOrder(List<CartItem> orderItems) async {
    isPlacingOrder(true);
    try {
      final List<String> orderIds = await OrderPlacer(FirebaseFirestore.instance).place(
        // Only what this checkout is for: a storefront's cart shows (and
        // then clears) one shop's items, not the whole cart.
        items: orderItems,
        customer: OrderCustomer(
          uid: _userService.amplifyUser.value?.id ?? '',
          name: _userService.amplifyUser.value?.fullName ?? '',
          phone: deliveryPhone.value.trim(),
          address: deliveryAddress.value.trim(),
          latitude: deliveryLatitude.value,
          longitude: deliveryLongitude.value,
        ),
      );
      lastPlacedOrderIds.assignAll(orderIds);

      _removeOrderedItems(orderItems);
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
