// import 'package:ecom_customer/dummy/models/magazine_model.dart';
// import 'package:ecom_customer/dummy/models/product_model.dart';
// import 'package:ecom_customer/dummy/models/shop_category_model.dart';
// import 'package:ecom_customer/dummy/models/shop_model.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vds_ecom/models/Magazines.dart';
import 'package:vds_ecom/models/Product.dart';
import 'package:vds_ecom/models/Shop.dart';
import 'package:vds_ecom/models/ShopCategory.dart';
import 'package:vds_ecom/models/list_type.dart';
import 'package:vds_ecom/services/data_service.dart';
import 'package:vds_ecom/widgets/components/buttons/circle_button.dart';
import 'package:vds_ecom/widgets/components/cards/magazine_card.dart';
import 'package:vds_ecom/widgets/components/cards/product_card.dart';
import 'package:vds_ecom/widgets/components/cards/shop_card.dart';

import 'wrapper_files/padding_wrapper.dart';

class HorizontalList extends StatelessWidget {
  final ListType listType;
  final bool isSliverItem;
  final List<ShopCategory>? categoryItems;
  final List<Shop>? shopItems;
  final List<Magazines>? magazineItems;
  final List<Product>? productItems;
  final ValueChanged<dynamic>? onPressed;

  const HorizontalList({
    Key? key,
    required this.listType,
    this.isSliverItem = true,
    this.categoryItems = const [],
    this.shopItems = const [],
    this.magazineItems = const [],
    this.productItems = const [],
    this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    late Widget _child;

    switch (listType) {
      case ListType.CategoryList:
        _child = buildCategoryList(
          items: categoryItems ?? [],
          onTap: (ShopCategory _category) =>
              onPressed == null ? null : onPressed!(_category),
        );
        break;
      case ListType.ShopList:
        _child = buildShopsList(
          items: shopItems ?? [],
          onTap: (Shop _shop) => onPressed == null ? null : onPressed!(_shop),
        );
        break;
      case ListType.MagazineList:
        _child = buildMagazineList(
          items: magazineItems ?? [],
          onTap: (Magazines _magazine) =>
              onPressed == null ? null : onPressed!(_magazine),
        );
        break;
      case ListType.ProductList:
        _child = buildProductList(
          items: productItems ?? [],
          onTap: (Product _product) =>
              onPressed == null ? null : onPressed!(_product),
        );
        break;
    }

    return PaddingWrapper(
      isSliverItem: isSliverItem,
      rightPadding: 0,
      leftPadding: 0,
      child: isSliverItem
          ? SliverToBoxAdapter(
              child: _child,
            )
          : _child,
    );
  }
}

Widget buildCategoryList(
    {required List<ShopCategory> items,
    required ValueChanged<ShopCategory> onTap}) {
  return SizedBox(
    height: Get.height * 0.15,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(
        width: Get.width * 0.05,
      ),
      itemBuilder: (BuildContext context, int index) {
        return CircleButton(
          title: "${items[index].category_name}".tr,
          buttonImage: items[index].image_token ?? '',
          onPressed: () {
            onTap(items[index]);
          },
        );
      },
    ),
  );
}

Widget buildShopsList(
    {required List<Shop> items, required ValueChanged<Shop> onTap}) {
  return SizedBox(
    height: Get.height * 0.30,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(
        width: Get.width * 0.03,
      ),
      itemBuilder: (BuildContext context, int index) {
        return Padding(
          padding: EdgeInsets.only(
            left: index == 0 ? Get.width * 0.05 : 0,
            right: items.length - 1 == index ? Get.width * 0.05 : 0,
          ),
          child: ShopCard(
            shopItem: items[index],
            onPressed: onTap,
            onFavoritePressed: (bool _isFavShop) async {
              await DataService.to.toggleFavorite(
                isFavValue: _isFavShop,
                favShopItem: items[index],
              );
            },
          ),
        );
      },
    ),
  );
}

Widget buildMagazineList(
    {required List<Magazines> items, required ValueChanged<Magazines> onTap}) {
  return SizedBox(
    height: Get.height * 0.25,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(
        width: Get.width * 0.03,
      ),
      itemBuilder: (BuildContext context, int index) {
        return Padding(
          padding: EdgeInsets.only(
            left: index == 0 ? Get.width * 0.05 : 0,
            right: items.length - 1 == index ? Get.width * 0.05 : 0,
          ),
          child: MagazineCard(
            magazineItem: items[index],
            onPressed: onTap,
          ),
        );
      },
    ),
  );
}

Widget buildProductList(
    {required List<Product> items, required ValueChanged<Product> onTap}) {
  return SizedBox(
    height: Get.height * 0.25,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(
        width: Get.width * 0.03,
      ),
      itemBuilder: (BuildContext context, int index) {
        return Padding(
          padding: EdgeInsets.only(
            left: index == 0 ? Get.width * 0.05 : 0,
            right: items.length - 1 == index ? Get.width * 0.05 : 0,
          ),
          child: ProductCard(
            productItem: items[index],
            onPressed: onTap,
          ),
        );
      },
    ),
  );
}
