import 'package:flutter/material.dart';
import '../../core/l10n/s.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// − 2 + control for cart / menu items. A round + while nothing is added.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.itemName,
    this.max = 50,
    this.canRemove = true,
    this.filled = false,
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  /// Read out with the buttons: "Add Chicken Momo".
  final String? itemName;
  final int max;

  /// False where the last one can't be taken away.
  final bool canRemove;

  /// Green round +, for on top of a picture.
  final bool filled;

  static const double height = 40;

  @override
  Widget build(BuildContext context) {
    final s = context.s.customer;
    final p = context.palette;
    final name = itemName ?? '';
    if (quantity <= 0) {
      return AddButton(onPressed: onIncrement, itemName: name, filled: filled);
    }

    Widget button(IconData icon, String tooltip, VoidCallback? onTap) =>
        IconButton(
          tooltip: tooltip.trim(),
          onPressed: onTap,
          iconSize: 20,
          color: p.onBrandSoft,
          disabledColor: p.textHint,
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
              minimumSize: const Size(height, height),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          icon: Icon(icon),
        );

    return Material(
      color: p.brandSoft,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (quantity == 1 && canRemove)
            button(Icons.close_rounded, s.removeItem(name), onDecrement)
          else
            button(Icons.remove_rounded, s.oneLess(name),
                quantity == 1 ? null : onDecrement),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 20),
            child: Text('$quantity',
                textAlign: TextAlign.center,
                style: context.text.price.copyWith(
                    color: p.onBrandSoft, fontWeight: FontWeight.w700)),
          ),
          button(Icons.add_rounded, s.oneMore(name),
              quantity >= max ? null : onIncrement),
        ],
      ),
    );
  }
}

/// Round + that adds a dish.
class AddButton extends StatelessWidget {
  const AddButton(
      {super.key,
      required this.onPressed,
      this.itemName = '',
      this.filled = false});

  final VoidCallback? onPressed;
  final String itemName;

  /// Green, for on top of a picture.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      tooltip: '${context.s.customer.add} $itemName'.trim(),
      onPressed: onPressed,
      iconSize: 24,
      color: filled ? p.onBrand : p.brand,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: filled ? p.brand : p.surface,
        minimumSize: const Size.square(QuantityStepper.height),
        side: filled
            ? BorderSide(color: p.background, width: 3)
            : BorderSide(color: p.border),
      ),
      icon: const Icon(Icons.add_rounded),
    );
  }
}

/// Soft green pill for one quick action in a row: "Add", "Again".
class SoftPillButton extends StatelessWidget {
  const SoftPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.tooltip,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final button = TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        backgroundColor: p.brandSoft,
        foregroundColor: p.onBrandSoft,
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: const StadiumBorder(),
        textStyle: context.text.labelLarge,
      ),
      child: isLoading
          ? SizedBox(
              width: AppSpacing.lg,
              height: AppSpacing.lg,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: p.onBrandSoft),
            )
          : Text(label),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
