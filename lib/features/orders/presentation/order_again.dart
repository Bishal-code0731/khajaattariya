import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/router/navigation_extensions.dart';
import '../../../core/router/route_names.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../../cart/application/reorder.dart';
import '../domain/models/order_model.dart';
import 'widgets/order_labels.dart';

/// Puts a past order back in the cart; true when something was added.
Future<bool> orderAgain(
    BuildContext context, WidgetRef ref, OrderModel order) async {
  final ops = context.s.ops;
  try {
    final result = await reorderIntoCart(ref, order);
    if (!context.mounted) return false;
    if (result.closed) {
      AppSnackbar.warning(context, context.s.customer.restaurantClosedCantAdd);
      return false;
    }
    if (result.added == 0) {
      AppSnackbar.info(context, ops.reorderNothing);
      context.pushOnce('${RouteNames.restaurant}/${order.restaurantId}');
      return false;
    }
    AppSnackbar.success(
        context,
        result.missing == 0
            ? ops.reorderAdded
            : ops.reorderPartial(result.missing));
    return true;
  } catch (e) {
    if (context.mounted) AppSnackbar.error(context, e);
    return false;
  }
}

/// "Add" / "Again" pill next to a past order.
class OrderAgainButton extends ConsumerStatefulWidget {
  const OrderAgainButton({
    super.key,
    required this.order,
    required this.label,
    this.openCart = false,
  });

  final OrderModel order;
  final String label;

  /// Go to the cart afterwards, on pages that don't show the cart bar.
  final bool openCart;

  @override
  ConsumerState<OrderAgainButton> createState() => _OrderAgainButtonState();
}

class _OrderAgainButtonState extends ConsumerState<OrderAgainButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    final added = await orderAgain(context, ref, widget.order);
    if (!mounted) return;
    setState(() => _busy = false);
    if (added && widget.openCart) context.pushOnce(RouteNames.cart);
  }

  @override
  Widget build(BuildContext context) => SoftPillButton(
        label: widget.label,
        tooltip: '${context.s.orders.orderAgain}: '
            '${OrderLabels.restaurant(context, widget.order)}',
        isLoading: _busy,
        onPressed: _run,
      );
}
