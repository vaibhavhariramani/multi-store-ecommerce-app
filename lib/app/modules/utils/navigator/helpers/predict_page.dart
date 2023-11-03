import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../routes/app_pages.dart';

class PredictPage {
  final RouteSettings settings;
  final Map<String, GetPage<dynamic>> routes;

  const PredictPage({
    this.settings = const RouteSettings(),
    this.routes = const {},
  });

  static final Map<String, GetPage> _mappedRoutes = {};

  static Map<String, GetPage> get routeTree => _mappedRoutes;

  void _addRoutes() {
    for (var _routeItem in routes.entries) {
      _mappedRoutes[_routeItem.key] = _routeItem.value;
      if (_routeItem.value.children.isNotEmpty) {
        _addFirstChildrens(_routeItem.value.children);
      }
    }
  }

  void _addFirstChildrens(List<GetPage> childrens) {
    for (var page in childrens) {
      _mappedRoutes[page.name] = page;
      if (page.children.isNotEmpty) {
        _addSecondChildrens(page.children);
      }
    }
  }

  void _addSecondChildrens(List<GetPage> childrens) {
    for (var page in childrens) {
      _mappedRoutes[page.name] = page;
      if (page.children.isNotEmpty) {
        _addFirstChildrens(page.children);
      }
    }
  }

  GetPageRoute getPage() {
    final String _uri = Uri.encodeFull(settings.name ?? '');

    if (_uri.trim() != '/') {
      _addRoutes();
      final GetPage? page = _mappedRoutes[_uri];

      if (_uri.trim() != '/' && page != null) {
        if (page.middlewares != null) {
          print(page.middlewares);
        }

        return GetPageRoute(
          routeName: page.name,
          settings: settings,
          page: page.page,
          binding: page.binding,
          middlewares: page.middlewares,
          transition: page.transition ?? Get.defaultTransition,
          curve: Get.defaultTransitionCurve,
          transitionDuration:
              page.transitionDuration ?? Get.defaultDialogTransitionDuration,
        );
      } else {
        return _showError();
      }
    } else {
      return _showError(page: () => const Scaffold());
    }
  }

  GetPageRoute _showError({GetPageBuilder? page}) {
    return GetPageRoute(
      routeName: Routes.ERROR,
      settings: settings,
      page: page ?? AppPages.error404.page,
      binding: AppPages.error404.binding,
      middlewares: AppPages.error404.middlewares,
      transition: AppPages.error404.transition ?? Get.defaultTransition,
      curve: Get.defaultTransitionCurve,
      transitionDuration: AppPages.error404.transitionDuration ??
          Get.defaultDialogTransitionDuration,
    );
  }
}
