import '../../../home/domain/models/food_item_model.dart';
import '../../../home/domain/models/menu_option.dart';

class CartItem {
  final FoodItemModel food;
  final int quantity;
  final List<SelectedOption> options;

  const CartItem({
    required this.food,
    required this.quantity,
    this.options = const [],
  });

  static String keyFor(String foodId, List<SelectedOption> options) {
    if (options.isEmpty) return foodId;
    final ids = options.map((o) => o.id).toList()..sort();
    return '$foodId|${ids.join(',')}';
  }

  String get lineKey => keyFor(food.id, options);

  double get unitPrice =>
      food.price + options.fold<double>(0, (sum, o) => sum + o.priceDelta);

  double get totalPrice => unitPrice * quantity;

  String get optionsLabel => options.map((o) => o.name).join(', ');

  CartItem copyWith({int? quantity}) {
    return CartItem(
        food: food, quantity: quantity ?? this.quantity, options: options);
  }
}
