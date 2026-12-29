/// Opens Razorpay Checkout and resolves once the customer pays, fails or
/// closes it. Picks the right implementation per platform:
/// - Android / iOS: the `razorpay_flutter` plugin.
/// - Web: Razorpay's checkout.js (loaded in web/index.html).
/// - Anything else (desktop): reports online payment as unsupported.
library;

export 'razorpay_checkout_types.dart';
export 'razorpay_checkout_stub.dart'
    if (dart.library.js_interop) 'razorpay_checkout_web.dart'
    if (dart.library.io) 'razorpay_checkout_mobile.dart';
