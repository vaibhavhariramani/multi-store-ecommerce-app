import 'dart:async';
import 'dart:io' show Platform;

import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'razorpay_checkout_types.dart';

/// razorpay_flutter only ships Android and iOS implementations.
bool get isOnlinePaymentSupported => Platform.isAndroid || Platform.isIOS;

Future<RazorpayCheckoutResult> openRazorpayCheckout(RazorpayCheckoutOptions options) {
  if (!isOnlinePaymentSupported) {
    return Future<RazorpayCheckoutResult>.value(
      RazorpayCheckoutResult.failed('Online payment is not supported on this device.'),
    );
  }

  final Razorpay razorpay = Razorpay();
  final Completer<RazorpayCheckoutResult> completer = Completer<RazorpayCheckoutResult>();

  void finish(RazorpayCheckoutResult result) {
    if (!completer.isCompleted) completer.complete(result);
    razorpay.clear();
  }

  razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
    finish(RazorpayCheckoutResult.success(
      paymentId: response.paymentId ?? '',
      orderId: response.orderId ?? options.orderId,
      signature: response.signature ?? '',
    ));
  });
  razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
    // Razorpay reports the customer closing the sheet as an error with
    // code PAYMENT_CANCELLED.
    if (response.code == Razorpay.PAYMENT_CANCELLED) {
      finish(const RazorpayCheckoutResult.cancelled());
    } else {
      finish(RazorpayCheckoutResult.failed(response.message));
    }
  });
  razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse response) {
    // External wallets aren't enabled for this checkout; treat as cancelled
    // so the customer can pick another method.
    finish(const RazorpayCheckoutResult.cancelled());
  });

  try {
    razorpay.open(options.toMap());
  } catch (e) {
    finish(RazorpayCheckoutResult.failed(e.toString()));
  }
  return completer.future;
}
