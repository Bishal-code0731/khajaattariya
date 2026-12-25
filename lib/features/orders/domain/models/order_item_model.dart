class OrderItemModel {
  final String id;
  final String orderId;

  /// Empty when the restaurant has deleted the dish.
  final String menuItemId;
  final String name;
  final double price;
  final int quantity;
  final double subtotal;
  final List<String> optionNames;

  String get optionsLabel => optionNames.join(', ');

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.subtotal,
    this.optionNames = const [],
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      menuItemId: map['menu_item_id'] as String? ?? '',
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      subtotal: (map['subtotal'] as num).toDouble(),
      optionNames: [
        for (final o in (map['options'] as List?) ?? const [])
          if (o is Map && o['name'] is String) o['name'] as String,
      ],
    );
  }
}
