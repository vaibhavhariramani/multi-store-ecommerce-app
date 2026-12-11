import 'razorpay_checkout_types.dart';

bool get isOnlinePaymentSupported => false;

Future<RazorpayCheckoutResult> openRazorpayCheckout(RazorpayCheckoutOptions options) async =>
    RazorpayCheckoutResult.failed('Online payment is not supported on this device.');
