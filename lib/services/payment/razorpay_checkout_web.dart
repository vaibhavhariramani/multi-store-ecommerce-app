import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'razorpay_checkout_types.dart';

/// `window.Razorpay` from https://checkout.razorpay.com/v1/checkout.js.
@JS('Razorpay')
extension type _RazorpayJs._(JSObject _) implements JSObject {
  external factory _RazorpayJs(JSObject options);
  external void open();
  external void on(String event, JSFunction callback);
}

bool get isOnlinePaymentSupported => globalContext.has('Razorpay');

Future<RazorpayCheckoutResult> openRazorpayCheckout(RazorpayCheckoutOptions options) {
  if (!isOnlinePaymentSupported) {
    return Future<RazorpayCheckoutResult>.value(
      RazorpayCheckoutResult.failed('Could not load the payment page. Check your connection and try again.'),
    );
  }

  final Completer<RazorpayCheckoutResult> completer = Completer<RazorpayCheckoutResult>();
  void finish(RazorpayCheckoutResult result) {
    if (!completer.isCompleted) completer.complete(result);
  }

  final JSObject jsOptions = options.toMap().jsify()! as JSObject;
  jsOptions['handler'] = ((JSObject response) {
    String field(String name) => (response[name] as JSString?)?.toDart ?? '';
    finish(RazorpayCheckoutResult.success(
      paymentId: field('razorpay_payment_id'),
      orderId: field('razorpay_order_id'),
      signature: field('razorpay_signature'),
    ));
  }).toJS;
  final JSObject modal = JSObject();
  // A failed attempt keeps the Razorpay modal open so the customer can try
  // another method - only report the failure once they close it.
  String? lastError;
  modal['ondismiss'] = (() => finish(lastError == null
          ? const RazorpayCheckoutResult.cancelled()
          : RazorpayCheckoutResult.failed(lastError))).toJS;
  jsOptions['modal'] = modal;

  final _RazorpayJs razorpay = _RazorpayJs(jsOptions);
  razorpay.on(
    'payment.failed',
    ((JSObject response) {
      final JSObject? error = response['error'] as JSObject?;
      lastError = (error?['description'] as JSString?)?.toDart ?? 'Payment failed.';
    }).toJS,
  );
  razorpay.open();
  return completer.future;
}
