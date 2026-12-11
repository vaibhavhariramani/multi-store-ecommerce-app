import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_ecommerce_app/app/modules/dashboard/zsub-modules/categories/controllers/categories_controller.dart';
import 'package:multi_store_ecommerce_app/app/modules/search/search_matcher.dart';
import 'package:multi_store_ecommerce_app/models/ShopCategory.dart';

class _P {
  final String name;
  final String? category;
  const _P(this.name, [this.category]);
}

List<String> names(List<_P> list) => list.map((_P p) => p.name).toList();

void main() {
  const List<_P> products = <_P>[
    _P('Amul Taaza Milk', 'Dairy'),
    _P('Milk Bikis', 'Biscuits'),
    _P('Paneer', 'Dairy'),
    _P('Basmati Rice', 'Grains'),
  ];

  List<_P> search(String q) => SearchMatcher.rank<_P>(
        products,
        q,
        name: (_P p) => p.name,
        extra: (_P p) => <String?>[p.category],
      );

  group('SearchMatcher', () {
    test('ranks name-prefix matches first', () {
      expect(names(search('milk')), <String>['Milk Bikis', 'Amul Taaza Milk']);
    });

    test('matches every word, in any order', () {
      expect(names(search('milk amul')), <String>['Amul Taaza Milk']);
    });

    test('finds items by category when the name does not match', () {
      expect(names(search('dairy')), <String>['Amul Taaza Milk', 'Paneer']);
    });

    test('is case- and whitespace-insensitive', () {
      expect(names(search('  BASMATI   rice ')), <String>['Basmati Rice']);
    });

    test('returns nothing for a blank query or no match', () {
      expect(search('   '), isEmpty);
      expect(search('chocolate'), isEmpty);
    });
  });

  group('visibleCategories', () {
    final List<ShopCategory> all = <ShopCategory>[
      ShopCategory(category_name: 'vegetables'),
      ShopCategory(category_name: 'Bakery'),
      ShopCategory(category_name: ''),
      ShopCategory(category_name: 'Dairy & Eggs'),
    ];

    test('sorts A-Z and drops unnamed categories', () {
      expect(visibleCategories(all, '').map((ShopCategory c) => c.category_name),
          <String>['Bakery', 'Dairy & Eggs', 'vegetables']);
    });

    test('filters by the typed text', () {
      expect(visibleCategories(all, 'egg').map((ShopCategory c) => c.category_name),
          <String>['Dairy & Eggs']);
    });
  });
}
