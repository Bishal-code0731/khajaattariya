double _d(Object? v) => v is num ? v.toDouble() : (double.tryParse('$v') ?? 0);

class MenuOption {
  const MenuOption({
    required this.id,
    required this.name,
    this.priceDelta = 0,
    this.isAvailable = true,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final double priceDelta;
  final bool isAvailable;
  final int sortOrder;

  factory MenuOption.fromMap(Map<String, dynamic> m) => MenuOption(
        id: m['id'] as String,
        name: m['name'] as String? ?? '',
        priceDelta: _d(m['price_delta']),
        isAvailable: m['is_available'] as bool? ?? true,
        sortOrder: (m['sort_order'] as num?)?.toInt() ?? 0,
      );
}

class MenuOptionGroup {
  const MenuOptionGroup({
    required this.id,
    required this.name,
    this.minSelect = 0,
    this.maxSelect = 1,
    this.sortOrder = 0,
    this.options = const [],
  });

  final String id;
  final String name;
  final int minSelect;
  final int maxSelect;
  final int sortOrder;
  final List<MenuOption> options;

  bool get isRequired => minSelect > 0;
  bool get isSingleChoice => maxSelect == 1;

  factory MenuOptionGroup.fromMap(Map<String, dynamic> m) {
    final options = ((m['menu_options'] as List?) ?? const [])
        .map((o) => MenuOption.fromMap(Map<String, dynamic>.from(o as Map)))
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return MenuOptionGroup(
      id: m['id'] as String,
      name: m['name'] as String? ?? '',
      minSelect: (m['min_select'] as num?)?.toInt() ?? 0,
      maxSelect: (m['max_select'] as num?)?.toInt() ?? 1,
      sortOrder: (m['sort_order'] as num?)?.toInt() ?? 0,
      options: options,
    );
  }

  static List<MenuOptionGroup> listFrom(Object? raw) {
    final groups = ((raw as List?) ?? const [])
        .map(
            (g) => MenuOptionGroup.fromMap(Map<String, dynamic>.from(g as Map)))
        .where((g) => g.options.isNotEmpty)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return groups;
  }
}

class SelectedOption {
  const SelectedOption({
    required this.id,
    required this.groupName,
    required this.name,
    required this.priceDelta,
  });

  final String id;
  final String groupName;
  final String name;
  final double priceDelta;
}

String? validateOptionChoice(
    List<MenuOptionGroup> groups, Set<String> selectedIds) {
  for (final g in groups) {
    final count = g.options.where((o) => selectedIds.contains(o.id)).length;
    if (count < g.minSelect || count > g.maxSelect) return g.name;
  }
  return null;
}
