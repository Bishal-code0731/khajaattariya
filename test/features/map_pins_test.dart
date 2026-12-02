import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/domain/models/owner_restaurant.dart';
import 'package:khaja_attariya/features/rider_dashboard/presentation/widgets/rider_actions.dart';
import 'package:khaja_attariya/shared/widgets/location_pin_picker.dart';
import 'package:latlong2/latlong.dart';

Map<String, dynamic> _order([Map<String, dynamic> extra = const {}]) => {
      'id': 'o1',
      'customer_id': 'c1',
      'restaurant_id': 'r1',
      'status': 'assigned',
      'total_amount': 230,
      'delivery_fee': 30,
      'created_at': '2026-12-03T10:00:00Z',
      ...extra,
    };

void main() {
  group('maps link', () {
    test('a pin opens directions to the exact spot', () {
      final uri = mapsUri('Ward 3', lat: 28.75, lng: 80.59);
      expect(uri.path, '/maps/dir/');
      expect(uri.queryParameters['destination'], '28.75,80.59');
    });

    test('without a pin it searches the address in Attariya', () {
      final uri = mapsUri('Ward 3, blue gate');
      expect(uri.path, '/maps/search/');
      expect(
          uri.queryParameters['query'], 'Ward 3, blue gate, Attariya, Kailali');
    });
  });

  group('models read the pin', () {
    test('order', () {
      final o = OrderModel.fromMap(
          _order({'delivery_lat': 28.75, 'delivery_lng': 80.59}));
      expect(o.deliveryLat, 28.75);
      expect(o.deliveryLng, 80.59);
      expect(OrderModel.fromMap(_order()).deliveryLat, isNull);
    });

    test('restaurant details send the pin', () {
      const input = RestaurantDetailsInput(
        name: 'Momo Ghar',
        cuisineType: 'Momo',
        address: 'Attariya Chowk',
        phone: '9800000000',
        deliveryTimeMin: 30,
        latitude: 28.7,
        longitude: 80.5,
      );
      expect(input.toMap()['latitude'], 28.7);
      expect(input.toMap()['longitude'], 80.5);
      expect(OwnerRestaurant.columns, contains('latitude'));
    });
  });

  testWidgets('pin field offers to add a pin when none is set', (tester) async {
    LatLng? changed = const LatLng(1, 1);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: LocationPinField(value: null, onChanged: (v) => changed = v),
      ),
    ));
    expect(find.text(S.en.common.addMapPin), findsOneWidget);
    expect(find.text(S.en.common.changeMapPin), findsNothing);
    expect(changed, const LatLng(1, 1));
  });
}
