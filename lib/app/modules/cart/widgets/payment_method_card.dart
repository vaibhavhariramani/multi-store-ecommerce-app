import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../../models/CartItem.dart';
import '../../../../themes/app_theme.dart';
import '../controllers/cart_controller.dart';

/// Cash on delivery vs. online payment (Razorpay: UPI, cards, netbanking,
/// wallets). Shared by the marketplace cart and every storefront cart, and
/// backed by CartController.paymentMethod.
class PaymentMethodCard extends StatelessWidget {
  /// The items this checkout covers - a storefront cart passes only its own
  /// store's items. Defaults to the whole cart.
  final List<CartItem>? items;

  const PaymentMethodCard({Key? key, this.items}) : super(key: key);

  /// Label for the checkout button, matching the selected method.
  static String buttonLabel(CartController controller) =>
      controller.isOnlinePayment ? 'Pay & Place Order'.tr : 'Place Order (COD)'.tr;

  @override
  Widget build(BuildContext context) {
    final CartController controller = CartController.to;
    return Obx(() {
      final bool onlineAvailable = controller.canPayOnlineFor(items ?? controller.items);
      // Fall back to COD if online payment stops being possible (e.g. a
      // non-INR item was added) so the button never offers what can't work.
      if (!onlineAvailable && controller.isOnlinePayment) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => controller.paymentMethod.value = PaymentMethods.cod,
        );
      }
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Text('Payment method'.tr, style: Theme.of(context).textTheme.labelSmall),
            ),
            if (onlinePaymentsEnabled) _option(
              context,
              controller,
              value: PaymentMethods.online,
              icon: IconlyLight.wallet,
              title: 'Pay online'.tr,
              subtitle: onlineAvailable
                  ? 'UPI, cards, netbanking, wallets'.tr
                  : 'Not available for this order'.tr,
              enabled: onlineAvailable,
            ),
            _option(
              context,
              controller,
              value: PaymentMethods.cod,
              icon: IconlyLight.buy,
              title: 'Cash on delivery'.tr,
              subtitle: 'Pay when your order arrives'.tr,
              enabled: true,
            ),
          ],
        ),
      );
    });
  }

  Widget _option(
    BuildContext context,
    CartController controller, {
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool enabled,
  }) {
    final bool selected = controller.paymentMethod.value == value;
    return ListTile(
      enabled: enabled,
      dense: true,
      leading: Icon(icon, color: enabled ? Theme.of(context).colorScheme.primary : null),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).disabledColor,
      ),
      onTap: enabled ? () => controller.paymentMethod.value = value : null,
    );
  }
}
