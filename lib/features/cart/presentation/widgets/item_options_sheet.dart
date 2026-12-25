import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/quantity_stepper.dart';
import '../../../home/domain/models/food_item_model.dart';
import '../../../home/domain/models/menu_option.dart';
import '../../application/cart_notifier.dart';

Future<void> addFoodToCart(
    BuildContext context, WidgetRef ref, FoodItemModel food) async {
  if (!food.hasOptions) {
    ref.read(cartNotifierProvider.notifier).addItem(food);
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    backgroundColor: context.palette.background,
    builder: (_) => ItemOptionsSheet(food: food),
  );
}

/// A dish with its choices, what each one costs and the full price.
class ItemOptionsSheet extends ConsumerStatefulWidget {
  const ItemOptionsSheet({super.key, required this.food});

  final FoodItemModel food;

  @override
  ConsumerState<ItemOptionsSheet> createState() => _ItemOptionsSheetState();
}

class _ItemOptionsSheetState extends ConsumerState<ItemOptionsSheet> {
  final _selected = <String>{};
  final _groupKeys = <String, GlobalKey>{};
  int _quantity = 1;
  String? _missingGroup;

  @override
  void initState() {
    super.initState();
    for (final g in widget.food.optionGroups) {
      if (g.minSelect == 1 && g.maxSelect == 1) {
        final first = g.options.where((o) => o.isAvailable).firstOrNull;
        if (first != null) _selected.add(first.id);
      }
    }
  }

  double get _unitPrice =>
      widget.food.price +
      [
        for (final g in widget.food.optionGroups)
          for (final o in g.options)
            if (_selected.contains(o.id)) o.priceDelta,
      ].fold<double>(0, (a, b) => a + b);

  void _toggle(MenuOptionGroup group, MenuOption option) {
    setState(() {
      _missingGroup = null;
      if (group.isSingleChoice) {
        final wasChosen = _selected.contains(option.id);
        _selected.removeAll(group.options.map((o) => o.id));
        if (!wasChosen || group.isRequired) _selected.add(option.id);
        return;
      }
      if (_selected.contains(option.id)) {
        _selected.remove(option.id);
      } else {
        final chosen =
            group.options.where((o) => _selected.contains(o.id)).length;
        if (chosen < group.maxSelect) {
          _selected.add(option.id);
        } else {
          AppSnackbar.info(context, context.s.ops.chooseUpTo(group.maxSelect));
        }
      }
    });
  }

  void _add() {
    final groups = widget.food.optionGroups;
    final missing = validateOptionChoice(groups, _selected);
    if (missing != null) {
      setState(() => _missingGroup = missing);
      final target = _groupKeys[missing]?.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target,
            duration: AppMotion.normal, curve: AppMotion.curve);
      }
      return;
    }
    final options = [
      for (final g in groups)
        for (final o in g.options)
          if (_selected.contains(o.id))
            SelectedOption(
                id: o.id,
                groupName: g.name,
                name: o.name,
                priceDelta: o.priceDelta),
    ];
    ref
        .read(cartNotifierProvider.notifier)
        .addItem(widget.food, options: options, quantity: _quantity);
    Navigator.of(context).pop();
  }

  String _rule(MenuOptionGroup g) {
    final s = context.s.ops;
    if (g.minSelect == 1 && g.maxSelect == 1) return s.chooseOne;
    if (g.minSelect == 0) {
      return g.maxSelect > 1 && g.maxSelect < g.options.length
          ? s.ifYouLikeUpTo(g.maxSelect)
          : s.ifYouLike;
    }
    return s.chooseBetween(g.minSelect, g.maxSelect);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final p = context.palette;
    final text = context.text;
    final food = widget.food;
    final description = food.description?.trim() ?? '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    AppNetworkImage(
                      url: food.imageUrl,
                      dish: DishKind.of(food.name),
                      width: double.infinity,
                      height: 190,
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: IconButton(
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        style: IconButton.styleFrom(
                            backgroundColor: p.surface,
                            minimumSize:
                                const Size.square(AppSpacing.minTouchTarget)),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: p.textPrimary),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      14,
                      AppSpacing.screenHorizontal,
                      AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Semantics(
                                header: true,
                                child: Text(food.name, style: text.h1)),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(AppFormat.money(context, food.price),
                              style: text.priceLarge),
                        ],
                      ),
                      if (description.isNotEmpty)
                        Text(description, style: text.secondary),
                      for (final g in food.optionGroups) _group(g),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
              color: p.surface,
              border: Border(top: BorderSide(color: p.border))),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal, vertical: 15),
              child: Row(children: [
                QuantityStepper(
                  quantity: _quantity,
                  canRemove: false,
                  itemName: food.name,
                  onIncrement: () => setState(() => _quantity++),
                  onDecrement: () => setState(
                      () => _quantity = _quantity > 1 ? _quantity - 1 : 1),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppButton(
                    label: s.addToCart,
                    trailingLabel:
                        AppFormat.money(context, _unitPrice * _quantity),
                    onPressed: _add,
                  ),
                ),
              ]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _group(MenuOptionGroup g) {
    final s = context.s.ops;
    final p = context.palette;
    final text = context.text;
    final missing = _missingGroup == g.name;
    return Column(
      key: _groupKeys.putIfAbsent(g.name, () => GlobalKey()),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: Text(g.name, style: text.h3)),
          const SizedBox(width: AppSpacing.sm),
          Text(_rule(g),
              style: text.secondary.copyWith(color: missing ? p.error : null)),
        ]),
        if (missing)
          Semantics(
            liveRegion: true,
            child: Text(s.pickOptionFor(g.name),
                style: text.label.copyWith(color: p.error)),
          ),
        for (final o in g.options)
          _OptionRow(
            option: o,
            single: g.isSingleChoice,
            selected: _selected.contains(o.id),
            onTap: o.isAvailable ? () => _toggle(g, o) : null,
          ),
      ],
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.single,
    required this.selected,
    required this.onTap,
  });

  final MenuOption option;
  final bool single;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final enabled = onTap != null;
    final icon = single
        ? (selected
            ? Icons.radio_button_checked_rounded
            : Icons.radio_button_unchecked_rounded)
        : (selected
            ? Icons.check_box_rounded
            : Icons.check_box_outline_blank_rounded);
    return Semantics(
      checked: selected,
      enabled: enabled,
      inMutuallyExclusiveGroup: single,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          child: Row(children: [
            Icon(icon,
                color: !enabled
                    ? p.textHint
                    : selected
                        ? p.brand
                        : p.textSecondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(option.name,
                  style: text.bodyLarge
                      .copyWith(color: enabled ? null : p.textHint)),
            ),
            if (!enabled)
              Text(context.s.ops.soldOutTag, style: text.secondary)
            else if (option.priceDelta > 0)
              Text('+ ${AppFormat.money(context, option.priceDelta)}',
                  style: text.bodyLarge),
          ]),
        ),
      ),
    );
  }
}
