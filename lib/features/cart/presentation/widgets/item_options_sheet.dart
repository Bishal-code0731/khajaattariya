import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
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
    showDragHandle: true,
    backgroundColor: context.palette.surface,
    builder: (_) => ItemOptionsSheet(food: food),
  );
}

class ItemOptionsSheet extends ConsumerStatefulWidget {
  const ItemOptionsSheet({super.key, required this.food});

  final FoodItemModel food;

  @override
  ConsumerState<ItemOptionsSheet> createState() => _ItemOptionsSheetState();
}

class _ItemOptionsSheetState extends ConsumerState<ItemOptionsSheet> {
  final _selected = <String>{};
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
        _selected.removeAll(group.options.map((o) => o.id));
        _selected.add(option.id);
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
    if (g.minSelect == 0) return s.chooseUpTo(g.maxSelect);
    return s.chooseBetween(g.minSelect, g.maxSelect);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final p = context.palette;
    final text = context.text;
    final food = widget.food;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
              children: [
                Text(food.name, style: text.h2),
                Text(AppFormat.money(context, food.price), style: text.price),
                for (final g in food.optionGroups) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Row(children: [
                    Expanded(child: Text(g.name, style: text.h3)),
                    if (g.isRequired)
                      Text(s.chooseRequired,
                          style: text.caption.copyWith(
                              color: _missingGroup == g.name
                                  ? p.error
                                  : p.textSecondary)),
                  ]),
                  Text(_rule(g),
                      style: text.caption.copyWith(
                          color: _missingGroup == g.name
                              ? p.error
                              : p.textSecondary)),
                  for (final o in g.options)
                    _OptionRow(
                      option: o,
                      single: g.isSingleChoice,
                      selected: _selected.contains(o.id),
                      onTap: o.isAvailable ? () => _toggle(g, o) : null,
                    ),
                ],
                if (_missingGroup != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    liveRegion: true,
                    child: Text(s.pickOptionFor(_missingGroup!),
                        style: text.caption.copyWith(color: p.error)),
                  ),
                ],
              ],
            ),
          ),
          Container(
            decoration:
                BoxDecoration(border: Border(top: BorderSide(color: p.border))),
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.lg),
            child: SafeArea(
              top: false,
              child: Row(children: [
                QuantityStepper(
                  quantity: _quantity,
                  onIncrement: () => setState(() => _quantity++),
                  onDecrement: () => setState(
                      () => _quantity = _quantity > 1 ? _quantity - 1 : 1),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppButton(
                    label: s.addToCartFor(
                        AppFormat.money(context, _unitPrice * _quantity)),
                    onPressed: _add,
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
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
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(children: [
            Icon(icon, color: enabled && selected ? p.brand : p.textHint),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(option.name,
                  style: text.body
                      .copyWith(color: enabled ? p.textPrimary : p.textHint)),
            ),
            Text(
              !enabled
                  ? context.s.ops.soldOutTag
                  : option.priceDelta > 0
                      ? '+ ${AppFormat.money(context, option.priceDelta)}'
                      : '',
              style: text.caption,
            ),
          ]),
        ),
      ),
    );
  }
}
