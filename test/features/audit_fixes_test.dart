import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/utils/formatters.dart';
import 'package:khaja_attariya/features/auth/data/supabase/auth_repository_impl.dart';
import 'package:khaja_attariya/features/orders/application/checkout_key.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_item_model.dart';
import 'package:khaja_attariya/shared/order_timeline_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _session = Session(
  accessToken: 'token',
  tokenType: 'bearer',
  user: const User(
    id: 'u1',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-12-01T00:00:00Z',
  ),
);

void main() {
  group('checkout key', () {
    test('a retry keeps its key, a changed order gets a new one', () {
      final keys = CheckoutKeys();
      final first = keys.keyFor('momo x1');
      expect(keys.keyFor('momo x1'), first);
      expect(keys.keyFor('momo x2'), isNot(first));
    });

    test('ordering the same food again later is a new order', () {
      final keys = CheckoutKeys();
      final first = keys.keyFor('momo x1');
      keys.clear();
      expect(keys.keyFor('momo x1'), isNot(first));
    });

    test('the key is a valid UUID', () {
      expect(
          CheckoutKeys().keyFor('x'),
          matches(RegExp(
              r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    });
  });

  group('a failed token refresh', () {
    test('keeps the user signed in while the session exists', () async {
      final events = await keepSessionOnError(
          Stream<AuthState>.error(const AuthException('no signal')),
          () => _session).toList();
      expect(events.single.session, same(_session));
    });

    test('is still an error when there is no session', () {
      expect(
          keepSessionOnError(
              Stream<AuthState>.error(const AuthException('gone')), () => null),
          emitsError(isA<AuthException>()));
    });
  });

  test('a refund amount keeps its paisa', () {
    expect(editableAmount(149.5), '149.50');
    expect(editableAmount(150), '150');
  });

  test('timeline ids give an equal key on every rebuild', () {
    expect(timelineKey(['a', 'b']), timelineKey(['a', 'b'].toList()));
  });

  test('an order still opens after its dish was deleted', () {
    final item = OrderItemModel.fromMap({
      'id': 'i1',
      'order_id': 'o1',
      'menu_item_id': null,
      'name': 'Momo',
      'price': 150,
      'quantity': 1,
      'subtotal': 150,
    });
    expect(item.menuItemId, isEmpty);
    expect(item.name, 'Momo');
  });
}
