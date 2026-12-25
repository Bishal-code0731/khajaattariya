import 'package:flutter/material.dart';
import '../../../../core/errors/user_message.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../payments/domain/models/coupon_model.dart';
import 'cart_line.dart';

/// "Use a coupon": opens a code field on tap, then shows the applied coupon.
class CouponLine extends StatelessWidget {
  const CouponLine({
    super.key,
    required this.controller,
    required this.applied,
    required this.estimatedDiscount,
    required this.isOpen,
    required this.isLoading,
    required this.error,
    required this.onOpen,
    required this.onApply,
    required this.onRemove,
  });

  final TextEditingController controller;
  final CouponModel? applied;
  final double estimatedDiscount;
  final bool isOpen;
  final bool isLoading;
  final Object? error;
  final VoidCallback onOpen;
  final VoidCallback onApply;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.customer;
    final text = context.text;
    final coupon = applied;

    if (coupon != null) {
      return CartLine(
        icon: Icons.sell_outlined,
        title: s.couponApplied(coupon.code),
        subtitle:
            s.couponSaving(AppFormat.money(context, estimatedDiscount.round())),
        action: TextButton(
            style: TextButton.styleFrom(textStyle: text.labelLarge),
            onPressed: onRemove,
            child: Text(context.s.common.remove)),
      );
    }
    if (!isOpen && error == null) {
      return CartLine(
          icon: Icons.sell_outlined, title: s.useCoupon, onTap: onOpen);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  label: s.couponLabel,
                  hint: s.couponHint,
                  controller: controller,
                  autofocus: isOpen,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  maxLength: 30,
                  onSubmitted: (_) => onApply(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppButton(
                label: context.s.common.apply,
                variant: AppButtonVariant.tonal,
                expand: false,
                isLoading: isLoading,
                onPressed: onApply,
              ),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              liveRegion: true,
              child: Text(couponErrorText(context, error),
                  style: text.body.copyWith(color: p.error)),
            ),
          ],
        ],
      ),
    );
  }
}

String couponErrorText(BuildContext context, Object? error) {
  if (error is! CouponProblem) return userMessage(context, error);
  final s = context.s.customer;
  return switch (error.kind) {
    CouponProblemKind.notFound => s.couponNotFound,
    CouponProblemKind.expired => s.couponExpired,
    CouponProblemKind.full => s.couponFull,
    CouponProblemKind.belowMinimum =>
      s.couponMinimum(AppFormat.money(context, error.minOrderAmount.round())),
    CouponProblemKind.alreadyUsed => s.couponAlreadyUsed,
  };
}
