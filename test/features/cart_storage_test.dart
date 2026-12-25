import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/features/cart/application/cart_notifier.dart';
import 'package:khaja_attariya/features/cart/application/cart_storage.dart';
import 'package:khaja_attariya/features/home/domain/models/food_item_model.dart';
import 'package:khaja_attariya/features/home/domain/models/menu_option.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _momo = FoodItemModel(
  id: 'momo',
  name: 'Veg Momo',
  imageUrl: 'https://x/momo.jpg',
  price: 150,
  restaurantName: 'Momo House',
  restaurantId: 'r1',
  rating: 4.5,
  deliveryTimeMin: 25,
  isVeg: true,
  optionGroups: [
    MenuOptionGroup(id: 'g1', name: 'Size', minSelect: 1, options: [
      MenuOption(id: 'o1', name: 'Large', priceDelta: 40),
    ]),
  ],
);

const _large =
    SelectedOption(id: 'o1', groupName: 'Size', name: 'Large', priceDelta: 40);

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a cart survives being turned into stored data and back', () {
    final container = ProviderContainer(
        overrides: [cartStorageProvider.overrideWithValue(null)]);
    addTearDown(container.dispose);
    container
        .read(cartNotifierProvider.notifier)
        .addItem(_momo, options: [_large], quantity: 2);

    final back = cartFromMap(cartToMap(container.read(cartNotifierProvider)))!;
    final item = back.groups.single.items.single;
    expect(item.quantity, 2);
    expect(item.food.isVeg, isTrue);
    expect(item.food.restaurantName, 'Momo House');
    expect(item.food.optionGroups.single.options.single.name, 'Large');
    expect(item.options.single.priceDelta, 40);
    expect(back.totalAmount, 380);
  });

  test('broken stored data gives no cart instead of a crash', () {
    expect(cartFromMap({'groups': 'nope'}), isNull);
  });

  test('the cart is restored after the app restarts', () async {
    final first = ProviderContainer();
    first.read(cartNotifierProvider);
    await _settle();
    first.read(cartNotifierProvider.notifier).addItem(_momo);
    await _settle();
    first.dispose();

    final second = ProviderContainer();
    addTearDown(second.dispose);
    second.read(cartNotifierProvider);
    await _settle();
    expect(second.read(cartNotifierProvider).totalItems, 1);
  });

  test('clearing storage (log out) leaves an empty cart next time', () async {
    final first = ProviderContainer();
    first.read(cartNotifierProvider);
    await _settle();
    first.read(cartNotifierProvider.notifier).addItem(_momo);
    await _settle();
    await first.read(cartStorageProvider)!.clear();
    first.dispose();

    final second = ProviderContainer();
    addTearDown(second.dispose);
    second.read(cartNotifierProvider);
    await _settle();
    expect(second.read(cartNotifierProvider).isEmpty, isTrue);
  });
}
