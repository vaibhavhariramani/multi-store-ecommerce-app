import 'package:cached_network_image/cached_network_image.dart';
// import 'package:ecom_customer/dummy/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:vds_ecom/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:vds_ecom/constants/constants.dart';
import 'package:vds_ecom/models/Product.dart';
import 'package:vds_ecom/models/ProductDealType.dart';
import 'package:vds_ecom/services/user_service.dart';
import 'package:vds_ecom/widgets/components/cards/common_card.dart';

class ProductCard extends StatelessWidget {
  final Product productItem;
  final ValueChanged<Product> onPressed;
  const ProductCard({
    Key? key,
    double? heightOfCrd,
    required this.productItem,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final DateTime date = DateTime.now();
    var newDate = DateTime(date.year, date.month, date.day + 3);
    final DateFormat formatter = DateFormat('MMMd');
    Get.log(productItem.currency_type.toString());

    return CommonCard(
      onTap: () {
        onPressed(productItem);
      },
      margin: EdgeInsets.symmetric(
        vertical: Get.height * 0.000,
      ),
      color: Theme.of(context).cardColor,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: SizedBox(
        width: Get.width * 0.2,
        height: Get.height * 0.2,
        child: Padding(
          padding: EdgeInsets.all(Get.height * 0.008),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                // flex: 4,
                child: productItem.image != null && productItem.image != ''
                    ? SizedBox(
                        width: Get.width * 0.2,
                        height: Get.height * 0.2,
                        child: Hero(
                          tag: 'productImage${productItem.id}',
                          child: productItem.image!.contains('http') ||
                                  productItem.image!.contains('https')
                              ? CachedNetworkImage(
                                  height: Get.height * 0.2,
                                  imageUrl: productItem.image!,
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
                                    child: Icon(
                                      Icons.error,
                                      color: Theme.of(context).iconTheme.color,
                                    ),
                                  ),
                                  fit: BoxFit.fill,
                                )
                              : Center(
                                  child: FadeInImage(
                                    placeholder:
                                        AssetImage(productItem.image![0]),
                                    image: AssetImage(productItem.image![0]),
                                    fit: BoxFit.values[0],
                                  ),
                                ),
                        ),
                      )
                    : Center(
                        child: Text(
                          'No image'.tr,
                        ),
                      ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: RichText(
                    textScaleFactor: 1.0,
                    textAlign: TextAlign.left,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: const TextStyle(
                          fontSize: 14.0,
                          height: 1.5 //You can set your custom height here
                          ),
                      children: [
                        TextSpan(
                          text: (productItem.discount != null)
                              ? UserService.to.getCurrency(
                                  currencytype: productItem.currency_type ?? "",
                                  value: productItem.discount ?? 0.0)
                              : '',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontSize: 16,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        const TextSpan(
                          text: " ",
                        ),
                        TextSpan(
                          text: UserService.to.getCurrency(
                              currencytype: productItem.currency_type ?? "",
                              value: productItem.price ?? 0.0),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: productItem.discount != null
                                        ? Colors.grey[400]
                                        : Colors.green,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    decoration: productItem.discount != null
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                        ),
                        const TextSpan(
                          text: "\n",
                        ),
                        TextSpan(
                          text: (productItem.name ?? '').capitalize ?? '',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontFamily: GoogleFonts.inter().fontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                        const TextSpan(
                          text: "\n",
                        ),
                        productItem.deal_type == ProductDealType.GREENDEALS
                            ? TextSpan(
                                text: ("Fresh Until".tr +
                                    " " +
                                    (formatter
                                        .format(productItem.expires_on!))),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontFamily:
                                          GoogleFonts.inter().fontFamily,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                              )
                            : productItem.deal_type == ProductDealType.HOTDEALS
                                ? TextSpan(
                                    text: "From".tr +
                                        " " +
                                        dateFortter3(
                                                productItem.available_from!)
                                            .toString() +
                                        " to " +
                                        dateFortter3(productItem.expires_on!)
                                            .toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                          fontFamily:
                                              GoogleFonts.inter().fontFamily,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  )
                                : const TextSpan(),
                      ],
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
}
