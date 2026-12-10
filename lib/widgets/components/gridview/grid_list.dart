import 'package:flutter/material.dart';

import '../../../app/modules/utils/responsive.dart';
import '../../../app/modules/utils/wrapper_files/padding_wrapper.dart';
import '../../../models/Magazines.dart';
import '../../../models/Product.dart';
import '../../../models/Shop.dart';
import '../../../models/list_type.dart';
import '../../../services/data_service.dart';
import '../cards/magazine_card.dart';
import '../cards/product_card.dart';
import '../cards/shop_card.dart';

class GridList extends StatelessWidget {
  final ListType listType;
  final bool isSliverItem;
  final List<Shop>? shopItems;
  final List<Magazines>? magazineItems;
  final List<Product>? productItems;
  final ValueChanged<dynamic>? onPressed;

  const GridList({
    Key? key,
    required this.listType,
    this.isSliverItem = true,
    this.shopItems = const [],
    this.magazineItems = const [],
    this.productItems = const [],
    this.onPressed,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    late dynamic _child;

    switch (listType) {
      case ListType.CategoryList:
        _child = isSliverItem
            ? _buildShopsList(
                items: shopItems ?? [],
                onTap: (Shop _shop) =>
                    onPressed == null ? null : onPressed!(_shop),
              )
            : (BuildContext context, int index) {
                return ShopCard(
                  shopItem: shopItems![index],
                  onPressed: (Shop _shop) =>
                      onPressed == null ? null : onPressed!(_shop),
                  onFavoritePressed: (bool _isFavShop) {
                    DataService.to.toggleFavorite(
                      isFavValue: _isFavShop,
                      favShopItem: shopItems![index],
                    );
                  },
                );
              };
        break;
      case ListType.ShopList:
        _child = isSliverItem
            ? _buildShopsList(
                items: shopItems ?? [],
                onTap: (Shop _shop) =>
                    onPressed == null ? null : onPressed!(_shop),
              )
            : (BuildContext context, int index) {
                return ShopCard(
                  shopItem: shopItems![index],
                  onPressed: (Shop _shop) =>
                      onPressed == null ? null : onPressed!(_shop),
                  onFavoritePressed: (bool _isFavShop) {
                    DataService.to.toggleFavorite(
                      isFavValue: _isFavShop,
                      favShopItem: shopItems![index],
                    );
                  },
                );
              };
        break;
      case ListType.MagazineList:
        _child = isSliverItem
            ? _buildMagazineList(
                items: magazineItems ?? [],
                onTap: (Magazines _magazine) =>
                    onPressed == null ? null : onPressed!(_magazine),
              )
            : (BuildContext context, int index) {
                return MagazineCard(
                  magazineItem: magazineItems![index],
                  onPressed: (Magazines _magazine) =>
                      onPressed == null ? null : onPressed!(_magazine),
                );
              };
        break;
      case ListType.ProductList:
        _child = isSliverItem
            ? _buildProductList(
                items: productItems ?? [],
                onTap: (Product _product) =>
                    onPressed == null ? null : onPressed!(_product),
              )
            : (BuildContext context, int index) {
                return ProductCard(
                  productItem: productItems![index],
                  onPressed: (Product _product) =>
                      onPressed == null ? null : onPressed!(_product),
                  showStoreName: true,
                );
              };
        break;
    }

    return PaddingWrapper(
      isSliverItem: isSliverItem,
      rightPadding: 0,
      leftPadding: 0,
      child: isSliverItem
          ? SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Responsive.gridColumns(context),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.62,
              ),
              delegate: _child,
            )
          : GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Responsive.gridColumns(context),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.62,
              ),
              itemBuilder: _child,
            ),
    );
  }

  SliverChildBuilderDelegate _buildShopsList(
      {required List<Shop> items, required ValueChanged<Shop> onTap}) {
    return SliverChildBuilderDelegate(
      (BuildContext context, int index) {
        return ShopCard(
          shopItem: items[index],
          onPressed: onTap,
          onFavoritePressed: (bool _isFavShop) {
            DataService.to.toggleFavorite(
              isFavValue: _isFavShop,
              favShopItem: items[index],
            );
          },
        );
      },
      childCount: items.length,
    );
  }

  SliverChildBuilderDelegate _buildMagazineList(
      {required List<Magazines> items,
      required ValueChanged<Magazines> onTap}) {
    return SliverChildBuilderDelegate(
      (BuildContext context, int index) {
        return MagazineCard(
          magazineItem: items[index],
          onPressed: onTap,
        );
      },
      childCount: items.length,
    );
  }

  SliverChildBuilderDelegate _buildProductList(
      {required List<Product> items, required ValueChanged<Product> onTap}) {
    return SliverChildBuilderDelegate(
      (BuildContext context, int index) {
        return ProductCard(
          productItem: items[index],
          onPressed: onTap,
          showStoreName: true,
        );
      },
      childCount: items.length,
    );
  }
}
