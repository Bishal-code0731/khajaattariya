import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/orders/presentation/widgets/order_progress_stepper.dart';
import 'package:khaja_attariya/features/rider_dashboard/presentation/widgets/road_strip.dart';
import 'package:khaja_attariya/shared/widgets/app_status_badge.dart';

Widget _app(Widget child) =>
    MaterialApp(theme: AppTheme.lightTheme, home: Scaffold(body: child));

void main() {
  test('assigned maps to and from the database value', () {
    expect(OrderStatus.fromString('assigned'), OrderStatus.assigned);
    expect(OrderStatus.assigned.dbValue, 'assigned');
    expect(OrderStatus.assigned.isActive, isTrue);
  });

  test('assigned sits between ready and on the way', () {
    final ready = orderSteps.indexOf(OrderStatus.ready);
    expect(orderSteps[ready + 1], OrderStatus.assigned);
    expect(orderSteps[ready + 2], OrderStatus.pickedUp);
  });

  testWidgets('the status badge reads "Rider assigned"', (tester) async {
    await tester
        .pumpWidget(_app(const AppStatusBadge(status: OrderStatus.assigned)));
    expect(find.text(S.en.common.statusAssigned), findsOneWidget);
  });

  testWidgets('the road picture says how far the delivery is', (tester) async {
    final handle = tester.ensureSemantics();
    for (final stop in RoadStop.values) {
      await tester
          .pumpWidget(_app(RoadStrip(stop: stop, label: 'at ${stop.name}')));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('at ${stop.name}'), findsOneWidget);
    }
    handle.dispose();
  });
}
