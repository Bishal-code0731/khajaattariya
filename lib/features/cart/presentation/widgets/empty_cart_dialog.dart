import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/motion/pop_in_dialog.dart';
import '../../../../core/motion/reduced_motion.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/scenes/doko_scene.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/models/cart_state.dart';

/// Returns true when the customer really wants an empty cart.
Future<bool> confirmEmptyCart(BuildContext context, CartState cart) async =>
    await showPopInDialog<bool>(
        context: context, builder: (_) => EmptyCartDialog(cart: cart)) ??
    false;

class EmptyCartDialog extends StatefulWidget {
  const EmptyCartDialog({super.key, required this.cart});

  final CartState cart;

  @override
  State<EmptyCartDialog> createState() => _EmptyCartDialogState();
}

class _EmptyCartDialogState extends State<EmptyCartDialog> {
  bool _keeping = false;

  /// The basket stands back up while the dialog closes.
  Future<void> _keep() async {
    if (_keeping) return;
    setState(() => _keeping = true);
    if (!reducedMotion(context)) {
      await Future<void>.delayed(const Duration(milliseconds: 260));
    }
    if (mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.customer;
    final groups = widget.cart.groups;
    final from = groups.length == 1
        ? groups.first.restaurantName
        : s.restaurantCount(groups.length);
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ColoredBox(
                color: context.isDark ? p.surfaceAlt : p.accentSoft,
                child: Padding(
                  padding: const EdgeInsets.only(
                      top: AppSpacing.lg, bottom: AppSpacing.sm),
                  child: DokoScene(tipped: !_keeping),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    Text(s.emptyCartAsk,
                        textAlign: TextAlign.center, style: context.text.h1),
                    const SizedBox(height: AppSpacing.xs),
                    Text(s.emptyCartAskBody(widget.cart.totalItems, from),
                        textAlign: TextAlign.center,
                        style: context.text.secondary),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(label: s.keepMyFood, onPressed: _keep),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      label: s.emptyIt,
                      variant: AppButtonVariant.text,
                      color: p.error,
                      onPressed: _keeping
                          ? null
                          : () => Navigator.of(context).pop(true),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
