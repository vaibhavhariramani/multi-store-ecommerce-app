import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/routes/route_middleware.dart';

import '../../services/user_service.dart';
import '../routes/app_pages.dart';

final UserService _userService = UserService.to;

class EnsureAuthenticated extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (!_userService.isLoggedIn) {
      final String _newRoute = Routes.AUTH_THEN(route!);
      return RouteSettings(name: _newRoute);
    }
  }
}

class EnsureNotAuthenticated extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (_userService.isLoggedIn) {
      return null;
    }
  }
}
