import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_item_model.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/orders/presentation/order_receipt_screen.dart';

OrderModel _order({required String method}) => OrderModel.fromMap({
      'id': 'a1b2c3d4-0000-0000-0000-000000000000',
      'customer_id': 'c1',
      'restaurant_id': 'r1',
      'status': 'pending',
      'subtotal': 300,
      'delivery_fee': 30,
      'discount_amount': 20,
      'total_amount': 310,
      'payment_method': method,
      'created_at': '2026-12-05T10:00:00Z',
      'restaurants': {'id': 'r1', 'name': 'Momo Ghar'},
    });

void main() {
  setUpAll(() => initializeDateFormatting());

  test('receipt link carries every order id', () {
    expect(receiptLocation(['a', 'b']), '/receipt?ids=a%2Cb');
  });

  test('a receipt is prepaid only when no order is cash', () {
    expect(receiptIsPrepaid([_order(method: 'khalti')]), isTrue);
    expect(receiptIsPrepaid([_order(method: 'cash')]), isFalse);
    expect(receiptIsPrepaid(const []), isFalse);
  });

  testWidgets('receipt card shows the restaurant, items and totals',
      (tester) async {
    final order = _order(method: 'cash');
    final withItems = OrderModel(
      id: order.id,
      customerId: order.customerId,
      restaurantId: order.restaurantId,
      restaurantName: order.restaurantName,
      status: order.status,
      subtotal: order.subtotal,
      totalAmount: order.totalAmount,
      deliveryFee: order.deliveryFee,
      discountAmount: order.discountAmount,
      paymentMethod: order.paymentMethod,
      createdAt: order.createdAt,
      items: const [
        OrderItemModel(
          id: 'i1',
          orderId: 'a1',
          menuItemId: 'm1',
          name: 'Chicken Momo',
          price: 150,
          quantity: 2,
          subtotal: 300,
          optionNames: ['Large'],
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
          body: SingleChildScrollView(child: ReceiptCard(orders: [withItems]))),
    ));
    expect(find.text('Momo Ghar'), findsOneWidget);
    expect(find.text('2 × Chicken Momo'), findsOneWidget);
    expect(find.text('Large'), findsOneWidget);
    expect(find.text(S.en.orders.receiptPaymentCash), findsOneWidget);
    expect(find.textContaining('310'), findsOneWidget);
  });
}
