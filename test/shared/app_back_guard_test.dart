import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/shared/widgets/app_back_guard.dart';
import 'package:khaja_attariya/shared/widgets/busy_overlay.dart';

Future<void> _open(WidgetTester tester, {required bool busy}) async {
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('home'))),
    GoRoute(
      path: '/cart',
      builder: (_, __) => AppBackGuard(
        child:
            BusyOverlay(busy: busy, child: const Scaffold(body: Text('cart'))),
      ),
    ),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
      child: MaterialApp.router(
          theme: AppTheme.lightTheme, routerConfig: router)));
  router.push('/cart');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('phone Back cannot leave while an order is being placed',
      (tester) async {
    await _open(tester, busy: true);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('cart'), findsOneWidget);
  });

  testWidgets('phone Back works normally otherwise', (tester) async {
    await _open(tester, busy: false);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });
}
