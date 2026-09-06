import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../../../../themes/app_theme.dart';
import '../../../../../../widgets/custom_appbar.dart';
import '../../../../../../widgets/detail_page_bottom_bar.dart';
import '../../../../../routes/app_pages.dart';
import '../../../../utils/responsive.dart';
import '../../../../utils/share_util.dart';
import '../../../../utils/shimmer_files/shimmer_helper.dart';
import '../../../../utils/wrapper_files/scroll_wrapper.dart';
import '../controllers/product_details_controller.dart';

class ProductDetailsView extends GetView<ProductDetailsController> {
  const ProductDetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        appBar: CustomAppBar(
          currentPage: Routes.PRODUCT_DETAILS,
          title: controller.selectedProduct.value?.name ?? '',
          extraActions: _buildShareAction(),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStickyAddToCartBar(context),
            const DetailPageBottomBar(),
          ],
        ),
        slivers: [
          SliverMaxWidthBox(
            maxWidth: 900,
            sliver: SliverToBoxAdapter(
              child: Responsive.isDesktop(context)
                  ? _buildWideLayout(context)
                  : _buildNarrowLayout(context),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget>? _buildShareAction() {
    final product = controller.selectedProduct.value;
    final String? shopId = product?.shop_id;
    final String? productId = product?.id ?? product?.barcode;
    if (shopId == null || shopId.isEmpty || productId == null || productId.isEmpty) return null;
    return [
      ShareIconButton(
        url: ShareUtil.productLink(shopId, productId),
        text: product?.name,
        imageUrl: product?.image,
      ),
    ];
  }

  Widget _buildNarrowLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: _buildImage(context),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: _buildDetails(context),
        ),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildImage(context)),
          const SizedBox(width: 32),
          Expanded(child: _buildDetails(context)),
        ],
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final String imageUrl = (controller.selectedProduct.value?.image ?? '').toString();
    // Matches ProductCard's tag - same object instance flows through
    // Get.arguments['product'], so identityHashCode matches the tapped card.
    final String heroTag = 'productImage${identityHashCode(controller.selectedProduct.value)}';
    return Stack(
      children: [
        GestureDetector(
          onTap: imageUrl.isEmpty ? null : () => _openFullscreenImage(context, imageUrl, heroTag),
          child: Hero(
            tag: heroTag,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: AspectRatio(
                aspectRatio: 1,
                child: imageUrl.isEmpty
                    ? Container(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: Theme.of(context).disabledColor,
                          size: 48,
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Center(
                          child: ShimmerHelper.buildBasicShimmer(
                            showIcon: true,
                            horizontalPadding: 0,
                            verticalPadding: 0,
                            height: double.maxFinite,
                            width: double.maxFinite,
                          ),
                        ),
                        errorWidget: (_, __, ___) => Center(
                          child: Icon(Icons.error_outline,
                              color: Theme.of(context).disabledColor),
                        ),
                      ),
              ),
            ),
          ),
        ),
        if (controller.onSale)
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                'SALE'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _openFullscreenImage(BuildContext context, String imageUrl, String heroTag) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, __, ___) => _FullscreenImageViewer(imageUrl: imageUrl, heroTag: heroTag),
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final product = controller.selectedProduct.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          (product?.name ?? '').tr,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        if (controller.productShop.value != null) ...[
          const SizedBox(height: 6),
          InkWell(
            onTap: () => Get.toNamed(
              Routes.SHOP_DETAILS.replaceFirst(':shopId', controller.productShop.value!.id ?? ''),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(IconlyLight.shield_done, size: 15, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 5),
                Text(
                  controller.productShop.value!.name ?? '',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              controller.onSale ? controller.formattedDiscount : controller.formattedPrice,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            if (controller.onSale) ...[
              const SizedBox(width: 10),
              Text(
                controller.formattedPrice,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).disabledColor,
                      decoration: TextDecoration.lineThrough,
                    ),
              ),
            ],
          ],
        ),
        if (controller.onSale) ...[
          const SizedBox(height: 4),
          Text(
            "${'You save'.tr} ${controller.formattedSaved}",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
        const SizedBox(height: 20),
        if ((product?.productDescription ?? '').isNotEmpty) ...[
          Text("Description".tr, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            product!.productDescription!,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
        ],
        _buildQuantityRow(context),
        if (controller.quantityInCart > 0) ...[
          const SizedBox(height: 12),
          Text(
            "${controller.quantityInCart} ${'in your cart'.tr}",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ],
        // Bottom padding so the last content isn't tucked under the sticky
        // add-to-cart bar in bottomNavigationBar.
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildStickyAddToCartBar(BuildContext context) {
    final product = controller.selectedProduct.value;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: controller.decrement,
                      icon: const Icon(Icons.remove, size: 16),
                    ),
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${controller.quantity.value}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      onPressed: controller.increment,
                      icon: const Icon(Icons.add, size: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: product == null ? null : controller.addToCart,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      '${'Add to Cart'.tr} · ${controller.onSale ? controller.formattedDiscount : controller.formattedPrice}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                          ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantityRow(BuildContext context) {
    return Row(
      children: [
        Text('Quantity'.tr, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(width: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: controller.decrement,
                icon: const Icon(Icons.remove, size: 18),
              ),
              SizedBox(
                width: 28,
                child: Text(
                  '${controller.quantity.value}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: controller.increment,
                icon: const Icon(Icons.add, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Full-screen pinch/pan viewer for a product's image - the Product model
/// only has one image (no gallery to page through), so this is a zoom
/// affordance rather than a multi-image carousel.
class _FullscreenImageViewer extends StatelessWidget {
  final String imageUrl;
  final String heroTag;

  const _FullscreenImageViewer({required this.imageUrl, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Hero(
                  tag: heroTag,
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.contain),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
