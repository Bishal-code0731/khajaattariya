import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/features/cart/application/reorder.dart';
import 'package:khaja_attariya/features/home/domain/models/food_item_model.dart';
import 'package:khaja_attariya/features/orders/domain/entities/order_contacts.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_item_model.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/orders/presentation/widgets/cancel_reason_sheet.dart';
import 'package:khaja_attariya/features/payouts/domain/payout_models.dart';

FoodItemModel _food(String id, {double price = 100, bool available = true}) =>
    FoodItemModel(
      id: id,
      name: id,
      imageUrl: '',
      price: price,
      restaurantName: 'R',
      restaurantId: 'r1',
      rating: 4,
      deliveryTimeMin: 30,
      isVeg: true,
      isAvailable: available,
    );

OrderItemModel _line(String menuId, int qty, {double price = 80}) =>
    OrderItemModel(
      id: 'i-$menuId',
      orderId: 'o1',
      menuItemId: menuId,
      name: menuId,
      price: price,
      quantity: qty,
      subtotal: price * qty,
    );

Map<String, dynamic> _orderRow([Map<String, dynamic> extra = const {}]) => {
      'id': 'o1',
      'customer_id': 'c1',
      'restaurant_id': 'r1',
      'status': 'pending',
      'total_amount': 230,
      'delivery_fee': 30,
      'created_at': '2026-11-24T10:00:00Z',
      ...extra,
    };

void main() {
  group('Order again (planReorder)', () {
    test('uses today\'s menu, keeps quantities, skips sold-out and removed',
        () {
      final plan = planReorder(
        [_line('momo', 2), _line('tea', 1), _line('gone', 3)],
        [_food('momo', price: 150), _food('tea', available: false)],
      );
      expect(plan.lines, hasLength(1));
      expect(plan.lines.first.$1.price, 150, reason: 'current price, not old');
      expect(plan.lines.first.$2, 2);
      expect(plan.missing, 2);
    });

    test('nothing available → no lines', () {
      final plan = planReorder([_line('a', 1)], const []);
      expect(plan.lines, isEmpty);
      expect(plan.missing, 1);
    });
  });

  group('OrderModel server flags', () {
    test('payment_ready and cancelled_by are read', () {
      final o = OrderModel.fromMap(_orderRow({
        'payment_ready': false,
        'status': 'cancelled',
        'cancelled_by': 'system',
        'cancel_reason': 'Payment was not completed in time',
      }));
      expect(o.paymentReady, isFalse);
      expect(o.cancelledBy, 'system');
    });

    test('rows from before the migration count as payment-ready', () {
      expect(OrderModel.fromMap(_orderRow()).paymentReady, isTrue);
    });
  });

  group('OrderContacts', () {
    test('parses what the server shares and trims empty values to null', () {
      final c = OrderContacts.fromMap({
        'customer': {'name': 'Sita Joshi', 'phone': ' 9800000000 '},
        'rider': {
          'name': 'Ram',
          'phone': '',
          'vehicle_type': 'scooter',
          'vehicle_number': 'SU 1 PA 2'
        },
        'restaurant': {
          'name': 'Momo Ghar',
          'phone': null,
          'address': 'Attariya'
        },
      });
      expect(c.customer!.phone, '9800000000');
      expect(c.customer!.hasPhone, isTrue);
      expect(c.rider!.hasPhone, isFalse);
      expect(c.rider!.vehicleType, 'scooter');
      expect(c.restaurant!.address, 'Attariya');
    });

    test('customers get no customer block and no rider before pickup', () {
      final c = OrderContacts.fromMap({
        'customer': null,
        'rider': null,
        'restaurant': {'name': 'Momo Ghar'},
      });
      expect(c.customer, isNull);
      expect(c.rider, isNull);
      expect(c.restaurant!.name, 'Momo Ghar');
    });
  });

  group('Payout models', () {
    test('summary parses numbers sent as strings or numbers', () {
      final s = PayoutSummary.fromMap({
        'orders_count': 3,
        'gross_sales': '1200.00',
        'commission': 240,
        'net_amount': 960.0,
      });
      expect(s.ordersCount, 3);
      expect(s.grossSales, 1200);
      expect(s.netAmount, s.grossSales - s.commission);
    });

    test('statement reads status, restaurant name and reference', () {
      final p = RestaurantPayout.fromMap({
        'id': 'p1',
        'restaurant_id': 'r1',
        'restaurants': {'name': 'Momo Ghar'},
        'orders_count': 2,
        'gross_sales': 500,
        'commission': 100,
        'net_amount': 400,
        'status': 'paid',
        'reference': 'KH-123',
        'created_at': '2026-11-24T10:00:00Z',
        'paid_at': '2026-11-25T10:00:00Z',
      });
      expect(p.isPaid, isTrue);
      expect(p.restaurantName, 'Momo Ghar');
      expect(p.reference, 'KH-123');
      expect(p.paidAt, isNotNull);
    });

    test('unpaid rider row', () {
      final r = UnpaidRider.fromMap({
        'rider_id': 'u1',
        'rider_name': 'Hari',
        'phone': null,
        'deliveries': 4,
        'amount': '96.00',
      });
      expect(r.deliveries, 4);
      expect(r.amount, 96);
    });
  });

  group('CancelReasonSheet', () {
    Future<String?> open(WidgetTester tester, CancelActor actor) async {
      String? result = 'not closed';
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  result = await CancelReasonSheet.show(context, actor: actor),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('asks for a reason before cancelling', (tester) async {
      await open(tester, CancelActor.customer);
      await tester.tap(find.text(S.en.ops.cancelOrderAction));
      await tester.pumpAndSettle();
      expect(find.text(S.en.ops.reasonRequired), findsOneWidget);
    });

    testWidgets('returns the picked reason', (tester) async {
      String? picked;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => picked = await CancelReasonSheet.show(
                  context,
                  actor: CancelActor.restaurant,
                  decline: true),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final reason = S.en.ops.restaurantReasons.first;
      await tester.tap(find.text(reason));
      await tester.pump();
      await tester.tap(find.text(S.en.ops.declineOrderAction));
      await tester.pumpAndSettle();
      expect(picked, reason);
    });

    testWidgets('"Something else" needs at least 3 letters', (tester) async {
      await open(tester, CancelActor.admin);
      await tester.tap(find.text(S.en.ops.otherReason));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'no');
      await tester.tap(find.text(S.en.ops.cancelOrderAction));
      await tester.pumpAndSettle();
      expect(find.text(S.en.ops.reasonTooShort), findsOneWidget);
    });
  });
}
