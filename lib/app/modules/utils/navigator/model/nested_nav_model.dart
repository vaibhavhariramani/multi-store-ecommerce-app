import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class NestedNavModel {
  static final Map<String, GetPage<dynamic>> routes = {};
  final IconData? icon;
  final GetPage page;

  NestedNavModel({
    required this.page,
    this.icon,
  }) {
    routes[page.name] = page;
  }
}
