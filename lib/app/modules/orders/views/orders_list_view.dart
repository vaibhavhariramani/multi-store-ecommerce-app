import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../routes/app_pages.dart';
import '../../utils/responsive.dart';
import '../../utils/shimmer_files/shimmer_helper.dart';
import '../../utils/wrapper_files/scroll_wrapper.dart';
import '../../../../widgets/custom_appbar.dart';
import '../../../../widgets/components/cards/order_card.dart';
import '../../../../widgets/components/states/empty_state.dart';
import '../controllers/orders_controller.dart';

class OrdersListView extends GetView<OrdersController> {
  const OrdersListView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        appBar: const CustomAppBar(currentPage: Routes.ORDERS, title: 'My Orders'),
        slivers: [
          if (controller.isLoading.value)
            SliverMaxWidthBox(
              maxWidth: 720,
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                sliver: ShimmerHelper.buildListShimmer(sliverItem: true, item_count: 6, item_height: 96),
              ),
            )
          else if (controller.orders.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: AppEmptyState(
                icon: IconlyLight.bag_2,
                title: 'No orders yet',
                message: 'Orders you place will show up here.',
              ),
            )
          else
            SliverMaxWidthBox(
              maxWidth: 720,
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                sliver: SliverList.separated(
                  itemCount: controller.orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final order = controller.orders[index];
                    return OrderCard(
                      orderId: order.id,
                      data: order.data(),
                      onTap: () => Get.toNamed(Routes.ORDER_DETAILS.replaceFirst(':orderId', order.id)),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
