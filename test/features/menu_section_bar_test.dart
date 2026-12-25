import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/restaurant/presentation/widgets/menu_section_bar.dart';

void main() {
  const targets = [
    MenuJumpTarget(id: 'menu', label: 'Menu'),
    MenuJumpTarget(id: 'reviews', label: 'Reviews'),
    MenuJumpTarget(id: 'info', label: 'Info'),
    MenuJumpTarget(id: 'extra1', label: 'Momo specials'),
    MenuJumpTarget(id: 'extra2', label: 'Drinks and more'),
  ];

  Future<void> pumpBar(WidgetTester tester, String? active) =>
      tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 375,
              height: 56,
              child: MenuSectionBar(
                targets: targets,
                activeId: active,
                vegOnly: false,
                onVegOnlyChanged: (_) {},
                onJump: (_) {},
              ),
            ),
          ),
        ),
      ));

  double offset(WidgetTester tester) => tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .pixels;

  testWidgets('a visible active chip does not scroll Veg only away',
      (tester) async {
    await pumpBar(tester, null);
    await pumpBar(tester, 'menu');
    await tester.pumpAndSettle();
    expect(offset(tester), 0);
  });

  testWidgets('a hidden active chip is scrolled into view', (tester) async {
    await pumpBar(tester, null);
    await pumpBar(tester, 'extra2');
    await tester.pumpAndSettle();
    expect(offset(tester), greaterThan(0));
  });
}
