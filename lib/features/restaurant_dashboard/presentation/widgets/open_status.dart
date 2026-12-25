import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/l10n/strings/restaurant_strings.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../restaurant_hours/application/restaurant_hours_provider.dart';
import '../../application/owner_restaurant_provider.dart';
import '../../domain/models/owner_restaurant.dart';

/// "Today 10 AM to 9 PM", or null while the hours are loading.
String? hoursLine(BuildContext context, WidgetRef ref, String restaurantId) {
  final s = context.s.restaurant;
  final hours = ref.watch(restaurantHoursProvider(restaurantId)).valueOrNull;
  if (hours == null) return null;
  final today =
      hours.where((h) => h.weekday == DateTime.now().weekday).firstOrNull;
  if (today == null) return s.hoursUnset;
  final (from, to) = (today.openTime, today.closeTime);
  if (!today.isOpen || from == null || to == null) return s.hoursClosedToday;
  return s.hoursToday(_clock(s, from), _clock(s, to));
}

String _clock(RestaurantStrings s, String hm) {
  final [h, m, ...] = [...hm.split(':').map(int.tryParse), 0];
  return h == null ? hm : s.clock(h, m ?? 0);
}

/// "Open", "Busy +20 min" or "Closed". Tapping it changes the state.
class OpenStatusPill extends StatelessWidget {
  const OpenStatusPill(
      {super.key, required this.restaurant, required this.ownerId});

  final OwnerRestaurant restaurant;
  final String ownerId;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.restaurant;
    final busy = restaurant.activeBusyMinutes;
    final (Color back, Color ink, Color dot, String label) = !restaurant.isOpen
        ? (p.surfaceAlt, p.textSecondary, p.textSecondary, s.closed)
        : busy > 0
            ? (p.accentSoft, p.accentText, p.accent, s.busyFor(busy))
            : (p.brandSoft, p.onBrandSoft, p.brand, s.open);
    return Semantics(
      button: true,
      hint: s.takingOrdersTitle,
      child: Material(
        color: back,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showOpenStatusSheet(context,
              restaurant: restaurant, ownerId: ownerId),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.lg, right: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration:
                        BoxDecoration(color: dot, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(label, style: context.text.label.copyWith(color: ink)),
                  Icon(Icons.expand_more_rounded, color: ink, size: 22),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showOpenStatusSheet(BuildContext context,
        {required OwnerRestaurant restaurant, required String ownerId}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) =>
          _OpenStatusSheet(restaurant: restaurant, ownerId: ownerId),
    );

class _OpenStatusSheet extends ConsumerStatefulWidget {
  const _OpenStatusSheet({required this.restaurant, required this.ownerId});

  final OwnerRestaurant restaurant;
  final String ownerId;

  @override
  ConsumerState<_OpenStatusSheet> createState() => _OpenStatusSheetState();
}

class _OpenStatusSheetState extends ConsumerState<_OpenStatusSheet> {
  bool _saving = false;

  Future<void> _set({required bool open, int busy = 0}) async {
    if (_saving) return;
    final r = widget.restaurant;
    final s = context.s.restaurant;
    setState(() => _saving = true);
    final actions = ref.read(ownerRestaurantActionsProvider);
    try {
      if (open && r.activeBusyMinutes != busy) {
        await actions.setBusy(r.id, busy);
      }
      if (r.isOpen != open) await actions.setOpen(r.id, open);
      ref.invalidate(ownerRestaurantProvider(widget.ownerId));
      if (!mounted) return;
      AppSnackbar.success(
          context,
          !open
              ? s.nowClosedToast
              : busy > 0
                  ? s.nowBusyToast
                  : s.nowOpenToast);
      Navigator.of(context).pop();
    } catch (e) {
      ref.invalidate(ownerRestaurantProvider(widget.ownerId));
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.restaurant;
    final s = context.s.restaurant;
    final text = context.text;
    final p = context.palette;
    final busy = r.isOpen ? r.activeBusyMinutes : 0;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
            AppSpacing.md, AppSpacing.md, AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                      header: true,
                      child: Text(s.takingOrdersTitle, style: text.h2)),
                ),
                IconButton(
                  tooltip: context.s.common.close,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            if (_saving) const LinearProgressIndicator(minHeight: 2),
            _Choice(
              title: s.open,
              hint: s.openHint,
              chosen: r.isOpen && busy == 0,
              onTap: _saving ? null : () => _set(open: true),
            ),
            Divider(height: 1, color: p.border),
            _Choice(
              title: s.openButBusy,
              hint: s.busyHint,
              chosen: busy > 0,
              onTap: _saving
                  ? null
                  : () => _set(open: true, busy: busy > 0 ? busy : 20),
              below: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final m in const [10, 20, 30])
                    AppButton(
                      label: s.plusMinutes(m),
                      size: AppButtonSize.medium,
                      variant: busy == m
                          ? AppButtonVariant.primary
                          : AppButtonVariant.tonal,
                      pill: true,
                      expand: false,
                      onPressed:
                          _saving ? null : () => _set(open: true, busy: m),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: p.border),
            _Choice(
              title: s.closedForNow,
              hint: s.closedHint,
              chosen: !r.isOpen,
              onTap: _saving ? null : () => _set(open: false),
            ),
            Divider(height: 1, color: p.border),
            InkWell(
              onTap: () => openHours(context, r.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.hoursTitle, style: text.bodyLarge),
                          Text(hoursLine(context, ref, r.id) ?? '',
                              style: text.secondary),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: p.textSecondary),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void openHours(BuildContext context, String restaurantId) =>
    context.pushOnce('${RouteNames.restaurantHours}/$restaurantId');

class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.hint,
    required this.chosen,
    required this.onTap,
    this.below,
  });

  final String title;
  final String hint;
  final bool chosen;
  final VoidCallback? onTap;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: chosen,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.only(
                  top: 14, bottom: below == null ? 14 : AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                      chosen
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: chosen ? p.brand : p.textSecondary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.h3),
                        Text(hint, style: text.secondary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (below != null)
          Padding(
            padding:
                const EdgeInsets.only(left: 36, bottom: 14, top: AppSpacing.xs),
            child: below,
          ),
      ],
    );
  }
}
