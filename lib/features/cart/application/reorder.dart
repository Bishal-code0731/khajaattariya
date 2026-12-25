import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/application/restaurant_provider.dart';
import '../../home/domain/models/food_item_model.dart';
import '../../home/domain/models/menu_option.dart';
import '../../orders/domain/models/order_item_model.dart';
import '../../orders/domain/models/order_model.dart';
import 'cart_notifier.dart';

class ReorderResult {
  const ReorderResult(
      {required this.added, required this.missing, this.closed = false});
  final int added;
  final int missing;

  /// Nothing was added because the restaurant is closed now.
  final bool closed;
}

typedef ReorderLine = (FoodItemModel, int, List<SelectedOption>);

({List<ReorderLine> lines, int missing}) planReorder(
    List<OrderItemModel> items, List<FoodItemModel> menu) {
  final byId = {for (final m in menu) m.id: m};
  final lines = <ReorderLine>[];
  var missing = 0;
  for (final item in items) {
    final food = byId[item.menuItemId];
    if (food == null || !food.isAvailable) {
      missing++;
      continue;
    }
    final options = <SelectedOption>[];
    var ok = true;
    for (final name in item.optionNames) {
      SelectedOption? match;
      for (final g in food.optionGroups) {
        for (final o in g.options) {
          if (o.name == name && o.isAvailable) {
            match = SelectedOption(
                id: o.id,
                groupName: g.name,
                name: o.name,
                priceDelta: o.priceDelta);
          }
        }
      }
      if (match == null) {
        ok = false;
        break;
      }
      options.add(match);
    }
    if (ok &&
        validateOptionChoice(
                food.optionGroups, options.map((o) => o.id).toSet()) !=
            null) {
      ok = false;
    }
    if (!ok) {
      missing++;
      continue;
    }
    lines.add((food, item.quantity, options));
  }
  return (lines: lines, missing: missing);
}

Future<ReorderResult> reorderIntoCart(WidgetRef ref, OrderModel order) async {
  final menu = await ref
      .read(restaurantRepositoryProvider)
      .getMenuItems(order.restaurantId);
  final plan = planReorder(order.items, menu);
  if (plan.lines.any((line) => !line.$1.restaurantOpen)) {
    return const ReorderResult(added: 0, missing: 0, closed: true);
  }
  final cart = ref.read(cartNotifierProvider.notifier);
  for (final (food, qty, options) in plan.lines) {
    cart.addItem(food, options: options, quantity: qty);
  }
  return ReorderResult(added: plan.lines.length, missing: plan.missing);
}
