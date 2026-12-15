import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/shared/widgets/app_top_bar.dart';
import 'package:khaja_attariya/shared/widgets/unsaved_changes_guard.dart';

void main() {
  testWidgets('top bar back arrow asks before dropping unsaved changes',
      (tester) async {
    final router = GoRouter(routes: [
      GoRoute(
          path: '/', builder: (_, __) => const Scaffold(body: Text('list'))),
      GoRoute(
        path: '/form',
        builder: (_, __) => const UnsavedChangesGuard(
          dirty: true,
          child: Scaffold(
              appBar: AppTopBar(title: 'Edit dish', showLanguageToggle: false),
              body: Text('form')),
        ),
      ),
    ]);
    await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router));
    router.push('/form');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(S.en.common.discardChangesTitle), findsOneWidget);
    expect(find.text('form'), findsOneWidget);

    await tester.tap(find.text(S.en.common.discard));
    await tester.pumpAndSettle();
    expect(find.text('list'), findsOneWidget);
  });
}
