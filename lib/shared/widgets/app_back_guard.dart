import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/s.dart';
import '../../core/router/route_names.dart';
import '../../core/utils/app_logger.dart';
import '../../features/auth/application/auth_provider.dart';
import 'app_snackbar.dart';

class AppBackGuard extends ConsumerStatefulWidget {
  final Widget child;
  final bool isAppRoot;

  const AppBackGuard({super.key, required this.child, this.isAppRoot = false});

  @override
  ConsumerState<AppBackGuard> createState() => _AppBackGuardState();
}

class _AppBackGuardState extends ConsumerState<AppBackGuard> {
  DateTime? _lastBackPressAt;

  @override
  Widget build(BuildContext context) {
    // With a page below, let the normal back run: screens that must not close
    // yet (saving, unsaved changes, paying) block it with their own PopScope.
    final hasPageBelow = ModalRoute.of(context)?.canPop ?? false;
    return PopScope(
      canPop: hasPageBelow,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || hasPageBelow) return;
        _handleBack(context);
      },
      child: widget.child,
    );
  }

  void _handleBack(BuildContext context) {
    if (widget.isAppRoot) {
      _handleExitConfirmation(context);
      return;
    }

    final user = ref.read(authStateProvider).valueOrNull;
    final fallback = user?.userRole.homeRoute ?? RouteNames.home;
    AppLogger.nav(
        'AppBackGuard: empty stack on non-root screen, returning to $fallback');
    context.go(fallback);
  }

  void _handleExitConfirmation(BuildContext context) {
    final now = DateTime.now();
    final last = _lastBackPressAt;
    if (last == null || now.difference(last) > const Duration(seconds: 2)) {
      _lastBackPressAt = now;
      AppSnackbar.info(context, context.s.common.pressBackToExit);
      return;
    }
    AppLogger.nav('AppBackGuard: exiting app from root screen');
    SystemNavigator.pop();
  }
}
