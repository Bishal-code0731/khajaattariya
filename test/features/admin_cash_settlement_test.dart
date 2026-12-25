import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/admin_dashboard/application/admin_queries.dart';
import 'package:khaja_attariya/features/admin_dashboard/domain/admin_models.dart';
import 'package:khaja_attariya/features/admin_dashboard/presentation/sections/cash_section.dart';
import 'package:khaja_attariya/shared/widgets/app_button.dart';

AdminSettlement _deposit(String id, double amount) => AdminSettlement(
      id: id,
      riderId: 'r1',
      riderName: 'Ram Rider',
      riderPhone: null,
      amount: amount,
      status: 'pending',
      note: null,
      createdAt: DateTime(2026, 12, 3),
      confirmedAt: null,
    );

Future<void> _open(WidgetTester tester, double amount, double holds) async {
  tester.view.physicalSize = const Size(1200, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      adminSettlementsProvider
          .overrideWith((ref) async => [_deposit('d1', amount)]),
      adminRiderCashProvider.overrideWith((ref) async => {'r1': holds}),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const Scaffold(body: CashSection()),
    ),
  ));
  await tester.pumpAndSettle();
}

AppButton _confirmButton(WidgetTester tester) => tester.widget<AppButton>(
    find.widgetWithText(AppButton, S.en.admin.confirmReceived));

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets(
      'a deposit above the cash held is flagged and cannot be confirmed',
      (tester) async {
    await _open(tester, 500, 200);
    expect(find.text(S.en.admin.settlementTooHigh), findsOneWidget);
    expect(_confirmButton(tester).onPressed, isNull);
  });

  testWidgets('a deposit within the cash held can be confirmed',
      (tester) async {
    await _open(tester, 150, 200);
    expect(find.text(S.en.admin.settlementTooHigh), findsNothing);
    expect(_confirmButton(tester).onPressed, isNotNull);
  });
}
