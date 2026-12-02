import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../application/owner_restaurant_provider.dart';
import '../../domain/models/owner_restaurant.dart';

class BusyModeButton extends ConsumerStatefulWidget {
  const BusyModeButton(
      {super.key, required this.restaurant, required this.ownerId});

  final OwnerRestaurant restaurant;
  final String ownerId;

  @override
  ConsumerState<BusyModeButton> createState() => _BusyModeButtonState();
}

class _BusyModeButtonState extends ConsumerState<BusyModeButton> {
  bool _saving = false;

  Future<void> _set(int minutes) async {
    setState(() => _saving = true);
    try {
      await ref
          .read(ownerRestaurantActionsProvider)
          .setBusy(widget.restaurant.id, minutes);
      ref.invalidate(ownerRestaurantProvider(widget.ownerId));
      if (mounted) AppSnackbar.success(context, context.s.ops.busySaved);
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final p = context.palette;
    final busy = widget.restaurant.activeBusyMinutes;
    final fg = busy > 0 ? p.warning : p.textSecondary;

    return PopupMenuButton<int>(
      enabled: !_saving && widget.restaurant.isOpen,
      tooltip: s.busyMenuTitle,
      onSelected: _set,
      itemBuilder: (context) => [
        PopupMenuItem<int>(
          enabled: false,
          child: Text(s.busyHint, style: context.text.caption),
        ),
        CheckedPopupMenuItem<int>(
            value: 0, checked: busy == 0, child: Text(s.busyOff)),
        for (final m in const [10, 20, 30])
          CheckedPopupMenuItem<int>(
              value: m, checked: busy == m, child: Text(s.busyOption(m))),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: busy > 0 ? p.warningSoft : p.surfaceAlt,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.timer_outlined, size: 18, color: fg),
          const SizedBox(width: AppSpacing.xs),
          Text(busy > 0 ? s.busyOn(busy) : s.busyOff,
              style: context.text.label.copyWith(color: fg)),
          Icon(Icons.arrow_drop_down_rounded, color: fg),
        ]),
      ),
    );
  }
}
