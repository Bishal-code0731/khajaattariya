import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/orders/presentation/widgets/order_actions.dart';
import 'package:khaja_attariya/features/payments/application/payment_provider.dart';

void main() {
  testWidgets('order action bar stays a short bar', (tester) async {
    final order = OrderModel.fromMap({
      'id': 'o1',
      'customer_id': 'c1',
      'restaurant_id': 'r1',
      'status': 'pending',
      'total_amount': 180,
      'delivery_fee': 30,
      'payment_method': 'cash',
      'created_at': '2026-12-15T10:00:00Z',
      'restaurants': {'id': 'r1', 'name': 'Momo House'},
    });

    await tester.pumpWidget(ProviderScope(
      overrides: [
        customerPaymentsProvider('c1').overrideWith((ref) async => []),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: const Text('details'),
          bottomNavigationBar: OrderActionBar(order: order),
        ),
      ),
    ));
    await tester.pump();

    expect(find.text('details'), findsOneWidget);
    expect(find.text(S.en.orders.cancelOrder), findsOneWidget);
    expect(tester.getSize(find.byType(OrderActionBar)).height, lessThan(150));
  });
}
