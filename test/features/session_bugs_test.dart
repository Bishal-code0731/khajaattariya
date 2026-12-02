import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/features/auth/application/session_reset.dart';
import 'package:khaja_attariya/features/auth/data/supabase/auth_repository_impl.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/cart/application/cart_notifier.dart';
import 'package:khaja_attariya/features/home/domain/models/food_item_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent;

final _user = UserModel(
  id: 'u1',
  fullName: 'Sita',
  email: 'sita@test.com',
  role: 'customer',
  isActive: true,
  createdAt: DateTime(2026),
);

void main() {
  group('B-08: logging out clears the previous user\'s session data', () {
    test('the cart is emptied', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(cartNotifierProvider.notifier).addItem(const FoodItemModel(
            id: 'momo',
            name: 'Momo',
            imageUrl: '',
            price: 150,
            restaurantName: 'Momo Ghar',
            restaurantId: 'r1',
            rating: 4,
            deliveryTimeMin: 30,
            isVeg: false,
            isAvailable: true,
          ));
      expect(container.read(cartNotifierProvider).isEmpty, isFalse);

      resetSessionState(container.invalidate);

      expect(container.read(cartNotifierProvider).isEmpty, isTrue);
    });

    test('the reset list covers the cart and payment state', () {
      expect(sessionScopedProviders, contains(cartNotifierProvider));
      expect(sessionScopedProviders.length, greaterThanOrEqualTo(10));
    });
  });

  group('B-14: the profile is not fetched twice', () {
    final at = DateTime(2026, 12, 3, 12);

    test('the sign-in event reuses the profile login just loaded', () {
      expect(
          reusableProfile(_user, at, 'u1', AuthChangeEvent.signedIn,
              now: at.add(const Duration(seconds: 2))),
          same(_user));
    });

    test('an hourly token refresh does not reload the profile', () {
      expect(
          reusableProfile(_user, at, 'u1', AuthChangeEvent.tokenRefreshed,
              now: at.add(const Duration(hours: 3))),
          same(_user));
    });

    test('app start, profile edits and other users always reload', () {
      expect(
          reusableProfile(_user, at, 'u1', AuthChangeEvent.initialSession,
              now: at),
          isNull);
      expect(
          reusableProfile(_user, at, 'u1', AuthChangeEvent.userUpdated,
              now: at),
          isNull);
      expect(
          reusableProfile(_user, at, 'u2', AuthChangeEvent.signedIn, now: at),
          isNull);
      expect(
          reusableProfile(_user, at, 'u1', AuthChangeEvent.signedIn,
              now: at.add(const Duration(minutes: 5))),
          isNull);
    });
  });
}
