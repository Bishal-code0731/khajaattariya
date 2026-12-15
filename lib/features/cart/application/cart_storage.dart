import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/cache/local_store.dart';
import '../../home/domain/models/food_item_model.dart';
import '../../home/domain/models/menu_option.dart';
import '../domain/models/cart_item_model.dart';
import '../domain/models/cart_state.dart';

class CartStorage {
  const CartStorage();
  static const _key = 'cart';

  Future<CartState?> load() async {
    final map = await LocalStore.instance.loadMap(_key);
    return map == null ? null : cartFromMap(map);
  }

  Future<void> save(CartState cart) => cart.isEmpty
      ? LocalStore.instance.clear(_key)
      : LocalStore.instance.saveMap(_key, cartToMap(cart));

  Future<void> clear() => LocalStore.instance.clear(_key);
}

final cartStorageProvider =
    Provider<CartStorage?>((ref) => const CartStorage());

Map<String, dynamic> cartToMap(CartState cart) => {
      'groups': [
        for (final g in cart.groups)
          {
            'restaurant_id': g.restaurantId,
            'restaurant_name': g.restaurantName,
            'items': [for (final i in g.items) _itemToMap(i)],
          },
      ],
    };

Map<String, dynamic> _itemToMap(CartItem item) {
  final f = item.food;
  return {
    'quantity': item.quantity,
    'options': [
      for (final o in item.options)
        {
          'id': o.id,
          'group_name': o.groupName,
          'name': o.name,
          'price_delta': o.priceDelta,
        },
    ],
    'food': {
      'id': f.id,
      'name': f.name,
      'image_url': f.imageUrl,
      'price': f.price,
      'restaurant_id': f.restaurantId,
      'category_id': f.categoryId,
      'is_veg': f.isVeg,
      'offer': f.offer,
      'description': f.description,
      'is_available': f.isAvailable,
      'restaurants': {
        'name': f.restaurantName,
        'rating': f.rating,
        'delivery_time_min': f.deliveryTimeMin,
        'is_open': f.restaurantOpen,
      },
      'menu_option_groups': [
        for (final g in f.optionGroups)
          {
            'id': g.id,
            'name': g.name,
            'min_select': g.minSelect,
            'max_select': g.maxSelect,
            'sort_order': g.sortOrder,
            'menu_options': [
              for (final o in g.options)
                {
                  'id': o.id,
                  'name': o.name,
                  'price_delta': o.priceDelta,
                  'is_available': o.isAvailable,
                  'sort_order': o.sortOrder,
                },
            ],
          },
      ],
    },
  };
}

CartState? cartFromMap(Map<String, dynamic> map) {
  try {
    final groups = <CartRestaurantGroup>[];
    for (final raw in map['groups'] as List) {
      final g = Map<String, dynamic>.from(raw as Map);
      final items = <CartItem>[];
      for (final rawItem in g['items'] as List) {
        final i = Map<String, dynamic>.from(rawItem as Map);
        final quantity = (i['quantity'] as num).toInt();
        if (quantity < 1) continue;
        items.add(CartItem(
          food: FoodItemModel.fromMap(
              Map<String, dynamic>.from(i['food'] as Map)),
          quantity: quantity,
          options: [
            for (final rawOption in i['options'] as List)
              _optionFromMap(Map<String, dynamic>.from(rawOption as Map)),
          ],
        ));
      }
      if (items.isEmpty) continue;
      groups.add(CartRestaurantGroup(
        restaurantId: g['restaurant_id'] as String,
        restaurantName: g['restaurant_name'] as String? ?? '',
        items: items,
      ));
    }
    return CartState(groups: groups);
  } catch (_) {
    return null;
  }
}

SelectedOption _optionFromMap(Map<String, dynamic> m) => SelectedOption(
      id: m['id'] as String,
      groupName: m['group_name'] as String? ?? '',
      name: m['name'] as String? ?? '',
      priceDelta: (m['price_delta'] as num?)?.toDouble() ?? 0,
    );
