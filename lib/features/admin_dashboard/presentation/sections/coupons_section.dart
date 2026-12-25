import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/l10n/strings/admin_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../application/admin_actions.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_busy.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';
import '../widgets/coupon_form.dart';

/// Discount codes: a tap edits one, the switch turns it on or off.
class CouponsSection extends ConsumerWidget {
  const CouponsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    return AdminPageList<List<AdminCoupon>>(
      value: ref.watch(adminCouponsProvider),
      onRefresh: () => ref.refresh(adminCouponsProvider.future),
      rows: (all) => [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
              AppSpacing.md, AppSpacing.screenHorizontal, AppSpacing.sm),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: s.newCoupon,
              leadingIcon: Icons.add_rounded,
              variant: AppButtonVariant.tonal,
              size: AppButtonSize.medium,
              expand: false,
              onPressed: () => showCouponForm(context),
            ),
          ),
        ),
        if (all.isEmpty)
          AppEmptyState(
              icon: Icons.local_offer_outlined,
              title: s.couponsEmpty,
              subtitle: s.couponsEmptyHint,
              compact: true),
        ...withLines([
          for (final c in all) _CouponRow(key: ValueKey(c.id), coupon: c),
        ]),
      ],
    );
  }
}

String _state(AdminStrings s, CouponState state) => switch (state) {
      CouponState.live => s.couponLive,
      CouponState.paused => s.couponPaused,
      CouponState.scheduled => s.couponScheduled,
      CouponState.expired => s.couponExpired,
      CouponState.usedUp => s.couponUsedUp,
    };

class _CouponRow extends ConsumerStatefulWidget {
  const _CouponRow({super.key, required this.coupon});
  final AdminCoupon coupon;

  @override
  ConsumerState<_CouponRow> createState() => _CouponRowState();
}

class _CouponRowState extends ConsumerState<_CouponRow> with AdminBusy {
  Future<void> _toggle(bool on) {
    final s = context.s.admin;
    return runAction(
        'toggle',
        () => ref
            .read(adminActionsProvider)
            .setCouponActive(widget.coupon.id, on),
        success: on ? s.couponEnabled : s.couponDisabled);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final c = widget.coupon;
    final now = DateTime.now();
    final value = c.isPercent
        ? s.percentOff(
            c.discountValue.toStringAsFixed(c.discountValue % 1 == 0 ? 0 : 1))
        : s.amountOff(AppFormat.money(context, c.discountValue));
    final dates = c.validFrom.isAfter(now)
        ? s.startsOn(AppFormat.date(context, c.validFrom))
        : c.validUntil != null
            ? s.validUntil(AppFormat.date(context, c.validUntil!))
            : s.noExpiry;
    return Row(
      children: [
        Expanded(
          child: Tooltip(
            message: s.editCoupon,
            child: AdminRow(
              title: c.code,
              lines: [
                [
                  [
                    value,
                    if (c.isPercent && c.maxDiscount != null)
                      s.upTo(AppFormat.money(context, c.maxDiscount!)),
                  ].join(', '),
                  s.minOrder(AppFormat.money(context, c.minOrderAmount)),
                ].join('. '),
                [
                  _state(s, c.stateAt(now)),
                  s.usage(c.usesCount, c.maxUses),
                  dates,
                ].join('. '),
                c.description ?? '',
              ],
              onTap: isBusy ? null : () => showCouponForm(context, coupon: c),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.md),
          child: Tooltip(
            message: s.toggleCoupon,
            child:
                Switch(value: c.isActive, onChanged: isBusy ? null : _toggle),
          ),
        ),
      ],
    );
  }
}
