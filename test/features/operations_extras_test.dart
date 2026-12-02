import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/features/cart/application/cart_notifier.dart';
import 'package:khaja_attariya/features/cart/application/reorder.dart';
import 'package:khaja_attariya/features/home/domain/models/food_item_model.dart';
import 'package:khaja_attariya/features/home/domain/models/menu_option.dart';
import 'package:khaja_attariya/features/home/domain/models/restaurant_model.dart';
import 'package:khaja_attariya/features/legal/presentation/legal_screen.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_item_model.dart';

const _size = MenuOptionGroup(
  id: 'g1',
  name: 'Size',
  minSelect: 1,
  maxSelect: 1,
  options: [
    MenuOption(id: 'small', name: 'Regular'),
    MenuOption(id: 'large', name: 'Large', priceDelta: 40),
  ],
);
const _extras = MenuOptionGroup(
  id: 'g2',
  name: 'Extras',
  minSelect: 0,
  maxSelect: 2,
  options: [
    MenuOption(id: 'cheese', name: 'Cheese', priceDelta: 20),
    MenuOption(
        id: 'chutney', name: 'Chutney', priceDelta: 10, isAvailable: false),
  ],
);

FoodItemModel _momo({List<MenuOptionGroup> groups = const [_size, _extras]}) =>
    FoodItemModel(
      id: 'momo',
      name: 'Momo',
      imageUrl: '',
      price: 150,
      restaurantName: 'Momo Ghar',
      restaurantId: 'r1',
      rating: 4,
      deliveryTimeMin: 30,
      isVeg: false,
      optionGroups: groups,
    );

const _large = SelectedOption(
    id: 'large', groupName: 'Size', name: 'Large', priceDelta: 40);
const _regular = SelectedOption(
    id: 'small', groupName: 'Size', name: 'Regular', priceDelta: 0);
const _cheese = SelectedOption(
    id: 'cheese', groupName: 'Extras', name: 'Cheese', priceDelta: 20);

void main() {
  group('Option rules', () {
    test('a required single choice must be picked once', () {
      expect(validateOptionChoice([_size, _extras], {}), 'Size');
      expect(
          validateOptionChoice([_size, _extras], {'small', 'large'}), 'Size');
      expect(validateOptionChoice([_size, _extras], {'large'}), isNull);
    });

    test('optional groups respect their maximum', () {
      expect(validateOptionChoice([_extras], {'cheese', 'chutney'}), isNull);
      const tight = MenuOptionGroup(
          id: 'g', name: 'Sauce', maxSelect: 1, options: _extrasOptions);
      expect(validateOptionChoice([tight], {'cheese', 'chutney'}), 'Sauce');
    });

    test('groups without choices are hidden from customers', () {
      final groups = MenuOptionGroup.listFrom([
        {'id': 'a', 'name': 'Empty', 'menu_options': []},
        {
          'id': 'b',
          'name': 'Size',
          'min_select': 1,
          'max_select': 1,
          'menu_options': [
            {'id': 'x', 'name': 'Big', 'price_delta': '25.00', 'sort_order': 1},
            {'id': 'y', 'name': 'Small', 'price_delta': 0, 'sort_order': 0},
          ],
        },
      ]);
      expect(groups.map((g) => g.name), ['Size']);
      expect(groups.single.options.first.name, 'Small');
      expect(groups.single.options.last.priceDelta, 25);
    });
  });

  group('Cart with options', () {
    late ProviderContainer container;
    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('different choices make separate lines with their own price', () {
      final cart = container.read(cartNotifierProvider.notifier);
      cart.addItem(_momo(), options: [_large, _cheese]);
      cart.addItem(_momo(), options: [_cheese, _large]);
      cart.addItem(_momo(), options: [_regular]);
      final items = container.read(cartNotifierProvider).groups.single.items;
      expect(items, hasLength(2));
      expect(items.first.quantity, 2);
      expect(items.first.unitPrice, 210);
      expect(items.first.totalPrice, 420);
      expect(items.first.optionsLabel, 'Large, Cheese');
      expect(container.read(cartNotifierProvider).quantityOf('r1', 'momo'), 3);
    });

    test('steppers change only the line they belong to', () {
      final cart = container.read(cartNotifierProvider.notifier);
      cart.addItem(_momo(), options: [_large]);
      cart.addItem(_momo(), options: [_regular]);
      final large = container
          .read(cartNotifierProvider)
          .groups
          .single
          .items
          .firstWhere((i) => i.options.first.id == 'large');
      cart.incrementQuantity('r1', large.lineKey);
      cart.decrementQuantity('r1', large.lineKey);
      cart.decrementQuantity('r1', large.lineKey);
      final items = container.read(cartNotifierProvider).groups.single.items;
      expect(items.single.options.single.id, 'small');
    });

    test('plain dishes still step by dish id', () {
      final cart = container.read(cartNotifierProvider.notifier);
      final tea = _momo(groups: const []);
      cart.addItem(tea);
      cart.incrementQuantity('r1', tea.id);
      expect(container.read(cartNotifierProvider).totalItems, 2);
      cart.decrementQuantity('r1', tea.id);
      cart.decrementQuantity('r1', tea.id);
      expect(container.read(cartNotifierProvider).isEmpty, isTrue);
    });
  });

  group('Order again with options', () {
    OrderItemModel line(List<String> options) => OrderItemModel.fromMap({
          'id': 'i1',
          'order_id': 'o1',
          'menu_item_id': 'momo',
          'name': 'Momo',
          'price': 190,
          'quantity': 2,
          'subtotal': 380,
          'options': [
            for (final o in options)
              {'group': 'g', 'name': o, 'price_delta': 0},
          ],
        });

    test('restores the same choices', () {
      final plan = planReorder([
        line(['Large', 'Cheese'])
      ], [
        _momo()
      ]);
      expect(plan.missing, 0);
      expect(plan.lines.single.$3.map((o) => o.id), ['large', 'cheese']);
    });

    test('skips a dish whose choice is gone or no longer valid', () {
      expect(
          planReorder([
            line(['Large', 'Chutney'])
          ], [
            _momo()
          ]).missing,
          1);
      expect(
          planReorder([
            line(['Cheese'])
          ], [
            _momo()
          ]).missing,
          1);
    });

    test('order lines keep option names for receipts', () {
      expect(line(['Large']).optionsLabel, 'Large');
    });
  });

  group('Busy mode', () {
    Map<String, dynamic> row(Object? until) => {
          'id': 'r1',
          'name': 'Momo Ghar',
          'cuisine_type': 'Nepali',
          'rating': 4.5,
          'review_count': 10,
          'delivery_time_min': 25,
          'delivery_fee': 30,
          'is_open': true,
          'busy_extra_minutes': 20,
          'busy_until': until,
        };

    test('adds the extra minutes while busy', () {
      final r = RestaurantModel.fromMap(
          row(DateTime.now().add(const Duration(hours: 1)).toIso8601String()));
      expect(r.deliveryTimeMin, 45);
      expect(r.isBusy, isTrue);
    });

    test('ignores an expired busy window', () {
      final r = RestaurantModel.fromMap(row(DateTime.now()
          .subtract(const Duration(minutes: 1))
          .toIso8601String()));
      expect(r.deliveryTimeMin, 25);
      expect(r.isBusy, isFalse);
    });
  });

  test('legal text is split into headings, notices, bullets and paragraphs',
      () {
    final blocks = parseLegalText(
        '# Terms\n! Draft\n\n## 1. Accounts\n- Be honest\nPlain text.\n');
    expect(blocks.map((b) => b.runtimeType.toString()), [
      'LegalTitle',
      'LegalNotice',
      'LegalHeading',
      'LegalBullet',
      'LegalParagraph',
    ]);
    expect(blocks[2].text, '1. Accounts');
  });
}

const _extrasOptions = [
  MenuOption(id: 'cheese', name: 'Cheese', priceDelta: 20),
  MenuOption(id: 'chutney', name: 'Chutney', priceDelta: 10),
];
