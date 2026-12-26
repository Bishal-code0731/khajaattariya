import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/models/user_model.dart';
import '../enums/user_role.dart';
import '../utils/app_logger.dart';
import 'route_names.dart';

const _navDebounce = Duration(milliseconds: 600);
DateTime? _lastPushAt;
String? _lastPushRoute;

String loginLocation({required String next}) =>
    Uri(path: RouteNames.login, queryParameters: {'next': next}).toString();

String? afterLogin(UserModel user, Uri login) {
  final next = login.queryParameters['next'];
  final isPage = next != null && next.startsWith('/');
  return isPage && user.userRole == UserRole.customer ? next : null;
}

extension AppContext on GoRouter {
  BuildContext? get appContext => routerDelegate.navigatorKey.currentContext;
}

extension SafeNavigation on BuildContext {
  void safeBack([String fallback = RouteNames.home]) {
    if (!mounted) return;
    if (canPop()) {
      Navigator.of(this).maybePop();
    } else {
      AppLogger.nav('safeBack: nothing to pop, falling back to $fallback');
      go(fallback);
    }
  }

  void pushOnce(String route, {Object? extra}) {
    final now = DateTime.now();
    if (_lastPushRoute == route &&
        _lastPushAt != null &&
        now.difference(_lastPushAt!) < _navDebounce) {
      AppLogger.nav('pushOnce: ignored duplicate push to $route');
      return;
    }
    _lastPushAt = now;
    _lastPushRoute = route;
    push(route, extra: extra);
  }
}
