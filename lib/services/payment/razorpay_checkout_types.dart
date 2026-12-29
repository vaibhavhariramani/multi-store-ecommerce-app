/// What the app passes to Razorpay Checkout. Comes straight from the
/// `createRazorpayOrder` Cloud Function's response plus prefill details.
class RazorpayCheckoutOptions {
  final String keyId;
  final String orderId;
  final int amountPaise;
  final String currency;
  final String name;
  final String description;
  final String? prefillName;
  final String? prefillContact;
  final String? prefillEmail;

  const RazorpayCheckoutOptions({
    required this.keyId,
    required this.orderId,
    required this.amountPaise,
    this.currency = 'INR',
    this.name = 'Local Bazaar',
    this.description = 'Order payment',
    this.prefillName,
    this.prefillContact,
    this.prefillEmail,
  });

  Map<String, dynamic> toMap() => {
        'key': keyId,
        'order_id': orderId,
        'amount': amountPaise,
        'currency': currency,
        'name': name,
        'description': description,
        'prefill': {
          if ((prefillName ?? '').isNotEmpty) 'name': prefillName,
          if ((prefillContact ?? '').isNotEmpty) 'contact': prefillContact,
          if ((prefillEmail ?? '').isNotEmpty) 'email': prefillEmail,
        },
        'theme': {'color': '#2E7D32'},
      };
}

enum RazorpayOutcome { success, failed, cancelled }

class RazorpayCheckoutResult {
  final RazorpayOutcome outcome;
  final String? paymentId;
  final String? orderId;
  final String? signature;
  final String? errorMessage;

  const RazorpayCheckoutResult._(
    this.outcome, {
    this.paymentId,
    this.orderId,
    this.signature,
    this.errorMessage,
  });

  factory RazorpayCheckoutResult.success({
    required String paymentId,
    required String orderId,
    required String signature,
  }) =>
      RazorpayCheckoutResult._(
        RazorpayOutcome.success,
        paymentId: paymentId,
        orderId: orderId,
        signature: signature,
      );

  factory RazorpayCheckoutResult.failed(String? message) =>
      RazorpayCheckoutResult._(RazorpayOutcome.failed, errorMessage: message);

  const RazorpayCheckoutResult.cancelled() : this._(RazorpayOutcome.cancelled);
}
