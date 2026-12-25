import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/orders/application/order_operations_providers.dart';
import 'package:khaja_attariya/features/orders/domain/entities/order_contacts.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/orders/domain/repositories/order_operations_repository.dart';
import 'package:khaja_attariya/features/orders/presentation/order_receipt_screen.dart';
import 'package:khaja_attariya/features/orders/presentation/widgets/order_status_card.dart';
import 'package:khaja_attariya/features/orders/presentation/widgets/rider_at_door_card.dart';
import 'package:khaja_attariya/shared/scenes/bill_scene.dart';

class _FakeOperations implements OrderOperationsRepository {
  _FakeOperations({this.fails = false});

  final bool fails;
  final told = <String>[];

  @override
  Future<void> tellRiderComing(String orderId) async {
    if (fails) throw Exception('no function');
    told.add(orderId);
  }

  @override
  Future<OrderContacts> fetchContacts(String orderId) async =>
      const OrderContacts();
  @override
  Future<void> cancelWithReason(String orderId, String reason) async {}
  @override
  Future<void> adminCancel(String orderId, String reason) async {}
  @override
  Future<void> adminReleaseRider(String orderId) async {}
}

OrderModel _order(
        {String status = 'picked_up',
        String method = 'cash',
        String paid = 'pending',
        String? arrived = '2026-12-24T10:30:00Z',
        String? coming}) =>
    OrderModel.fromMap({
      'id': 'a1b2c3d4-0000-0000-0000-000000000000',
      'customer_id': 'c1',
      'restaurant_id': 'r1',
      'rider_id': 'b1',
      'status': status,
      'subtotal': 300,
      'delivery_fee': 30,
      'total_amount': 330,
      'payment_method': method,
      'payment_status': paid,
      'arrived_at': arrived,
      'customer_coming_at': coming,
      'created_at': '2026-12-24T10:00:00Z',
      'restaurants': {'id': 'r1', 'name': 'Momo Ghar'},
    });

Widget _app(Widget child, OrderOperationsRepository operations) =>
    ProviderScope(
      overrides: [
        orderOperationsRepositoryProvider.overrideWithValue(operations)
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

void main() {
  setUpAll(() => initializeDateFormatting());

  final o = S.en.orders;

  test('the rider is at the door only after arriving', () {
    expect(riderIsAtDoor(_order()), isTrue);
    expect(riderIsAtDoor(_order(arrived: null)), isFalse);
    expect(riderIsAtDoor(_order(status: 'delivered')), isFalse);
  });

  test('the thali only gets fuller', () {
    final levels = OrderStatus.values
        .where((s) => s != OrderStatus.cancelled)
        .map(thaliLevel)
        .toList();
    expect(levels, [0, 1, 2, 3, 3, 4, 5]);
  });

  testWidgets('cash is asked for only when the order is unpaid cash',
      (tester) async {
    final operations = _FakeOperations();
    await tester.pumpWidget(_app(RiderAtDoorCard(order: _order()), operations));
    await tester.pump(const Duration(seconds: 4));
    expect(find.textContaining('330'), findsOneWidget);
    await tester.pumpWidget(_app(
        RiderAtDoorCard(
            key: UniqueKey(), order: _order(method: 'khalti', paid: 'paid')),
        operations));
    await tester.pump(const Duration(seconds: 4));
    expect(find.text(o.doorPaid), findsOneWidget);
    expect(find.textContaining('330'), findsNothing);
  });

  testWidgets("I'm coming tells the rider once", (tester) async {
    final operations = _FakeOperations();
    await tester.pumpWidget(_app(RiderAtDoorCard(order: _order()), operations));
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.text(o.doorComing));
    await tester.pumpAndSettle();
    expect(operations.told, hasLength(1));
    expect(find.text(o.doorTold), findsOneWidget);
    await tester.tap(find.text(o.doorTold));
    await tester.pumpAndSettle();
    expect(operations.told, hasLength(1));
  });

  testWidgets('a failed message asks the customer to call', (tester) async {
    await tester.pumpWidget(
        _app(RiderAtDoorCard(order: _order()), _FakeOperations(fails: true)));
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.text(o.doorComing));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(o.doorTellFailed), findsOneWidget);
    expect(find.text(o.doorComing), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('the bill is stamped only when it is true', (tester) async {
    Future<void> show(OrderModel order) => tester
        .pumpWidget(_app(ReceiptCard(orders: [order]), _FakeOperations()));
    await show(_order(method: 'khalti', paid: 'paid'));
    expect(find.text('PAID'), findsOneWidget);
    await show(_order(method: 'khalti'));
    expect(find.byType(BillStamp), findsNothing);
    expect(find.text(o.receiptPaymentNotYet), findsOneWidget);
    await show(_order());
    expect(find.text('ORDERED'), findsOneWidget);
  });
}
