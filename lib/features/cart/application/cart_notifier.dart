import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../domain/models/cart_item_model.dart';
import '../domain/models/cart_state.dart';
import 'cart_storage.dart';
import '../../home/domain/models/food_item_model.dart';
import '../../home/domain/models/menu_option.dart';

part 'cart_notifier.g.dart';

@Riverpod(keepAlive: true)
class CartNotifier extends _$CartNotifier {
  @override
  CartState build() {
    final storage = ref.watch(cartStorageProvider);
    if (storage != null) {
      var restored = false;
      var disposed = false;
      ref.onDispose(() => disposed = true);
      listenSelf((_, next) {
        if (restored) storage.save(next).catchError((_) {});
      });
      storage
          .load()
          .then((saved) {
            if (!disposed && saved != null && state.isEmpty) state = saved;
          })
          .catchError((_) {})
          .whenComplete(() {
            if (disposed) return;
            restored = true;
            storage.save(state).catchError((_) {});
          });
    }
    return const CartState();
  }

  void addItem(FoodItemModel food,
      {List<SelectedOption> options = const [], int quantity = 1}) {
    if (quantity < 1) return;
    final groups = [...state.groups];
    final groupIndex =
        groups.indexWhere((g) => g.restaurantId == food.restaurantId);
    final key = CartItem.keyFor(food.id, options);

    if (groupIndex == -1) {
      groups.add(CartRestaurantGroup(
        restaurantId: food.restaurantId,
        restaurantName: food.restaurantName,
        items: [CartItem(food: food, quantity: quantity, options: options)],
      ));
    } else {
      final group = groups[groupIndex];
      final itemIndex = group.items.indexWhere((i) => i.lineKey == key);
      final updatedItems = [...group.items];
      if (itemIndex >= 0) {
        updatedItems[itemIndex] = updatedItems[itemIndex]
            .copyWith(quantity: updatedItems[itemIndex].quantity + quantity);
      } else {
        updatedItems
            .add(CartItem(food: food, quantity: quantity, options: options));
      }
      groups[groupIndex] = group.copyWith(items: updatedItems);
    }

    state = state.copyWith(groups: groups);
  }

  void incrementQuantity(String restaurantId, String lineKeyOrFoodId) {
    _updateGroup(restaurantId, (items) {
      final index = _indexOf(items, lineKeyOrFoodId);
      if (index < 0) return items;
      final updated = [...items];
      updated[index] =
          items[index].copyWith(quantity: items[index].quantity + 1);
      return updated;
    });
  }

  void decrementQuantity(String restaurantId, String lineKeyOrFoodId) {
    _updateGroup(restaurantId, (items) {
      final index = _indexOf(items, lineKeyOrFoodId);
      if (index < 0) return items;
      final updated = [...items];
      final next = items[index].quantity - 1;
      if (next <= 0) {
        updated.removeAt(index);
      } else {
        updated[index] = items[index].copyWith(quantity: next);
      }
      return updated;
    });
  }

  void removeItem(String restaurantId, String lineKeyOrFoodId) {
    _updateGroup(restaurantId, (items) {
      final index = _indexOf(items, lineKeyOrFoodId);
      if (index < 0) return items;
      return [...items]..removeAt(index);
    });
  }

  void clearRestaurant(String restaurantId) {
    final groups =
        state.groups.where((g) => g.restaurantId != restaurantId).toList();
    state = state.copyWith(groups: groups);
  }

  void clearCart() => state = const CartState();

  int _indexOf(List<CartItem> items, String lineKeyOrFoodId) {
    final exact = items.indexWhere((i) => i.lineKey == lineKeyOrFoodId);
    if (exact >= 0) return exact;
    return items.lastIndexWhere((i) => i.food.id == lineKeyOrFoodId);
  }

  void _updateGroup(
      String restaurantId, List<CartItem> Function(List<CartItem>) update) {
    final groups = [...state.groups];
    final groupIndex = groups.indexWhere((g) => g.restaurantId == restaurantId);
    if (groupIndex == -1) return;

    final updatedItems = update(groups[groupIndex].items);
    if (updatedItems.isEmpty) {
      groups.removeAt(groupIndex);
    } else {
      groups[groupIndex] = groups[groupIndex].copyWith(items: updatedItems);
    }
    state = state.copyWith(groups: groups);
  }
}
