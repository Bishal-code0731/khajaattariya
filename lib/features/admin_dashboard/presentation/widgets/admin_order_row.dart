import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/admin_models.dart';
import 'admin_rows.dart';

/// Running orders with the slow ones first, then the longest waiting.
List<AdminOrder> runningFirstLate(List<AdminOrder> orders) {
  final now = DateTime.now();
  return orders.where((o) => o.isRunning).toList()
    ..sort((a, b) {
      final late = (b.isLateAt(now) ? 1 : 0) - (a.isLateAt(now) ? 1 : 0);
      return late != 0 ? late : a.createdAt.compareTo(b.createdAt);
    });
}

class AdminOrderRow extends StatelessWidget {
  const AdminOrderRow(this.order, {super.key, this.showCode = false});

  final AdminOrder order;

  /// Search results show the code that was looked for.
  final bool showCode;

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final o = order;
    final when = o.isRunning
        ? AppFormat.waited(context, o.createdAt)
        : AppFormat.dateTime(context, o.createdAt);
    final step = o.isRunning
        ? s.orderStep(o.step.name)
        : showCode
            ? OrderStatusStyle.label(context, o.step)
            : null;
    return AdminRow(
      title: o.restaurantName ?? s.unknown,
      amount: AppFormat.money(context, o.totalAmount),
      lines: [
        s.customerLine(o.customerName ?? s.unknown),
        if (showCode) AppFormat.orderCode(o.id),
      ],
      side: [if (step != null) step, when].join(', '),
      sideLate: o.isLateAt(DateTime.now()),
      onTap: () => context.pushOnce('${RouteNames.orderDetail}/${o.id}'),
    );
  }
}
