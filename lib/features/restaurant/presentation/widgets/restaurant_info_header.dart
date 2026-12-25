import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/rating_badge.dart';
import '../../../cart/application/delivery_fee_provider.dart';
import '../../../home/domain/models/restaurant_model.dart';
import '../../../restaurant_hours/domain/models/restaurant_hours_model.dart';
import 'restaurant_info_section.dart';

/// Name, then two short lines: rating, time and fee; open or closed and the offer.
class RestaurantInfoHeader extends ConsumerWidget {
  const RestaurantInfoHeader(
      {super.key, required this.restaurant, this.today, this.onRatingTap});

  final RestaurantModel restaurant;

  /// Today's opening hours row, when the restaurant has set them.
  final RestaurantHoursModel? today;
  final VoidCallback? onRatingTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final s = context.s.customer;
    final text = context.text;
    final r = restaurant;
    final fee = ref.watch(estimatedDeliveryFeeProvider);
    final feeText = fee == 0
        ? s.freeDelivery
        : s.deliveryFeeLine(AppFormat.money(context, fee));

    final t = today;
    final closedToday =
        t != null && (!t.isOpen || t.openTime == null || t.closeTime == null);
    final hours = t == null
        ? null
        : closedToday
            ? s.closedToday
            : s.todayHours(formatHoursTime(context, t.openTime!),
                formatHoursTime(context, t.closeTime!));

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal, 14, AppSpacing.screenHorizontal, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(r.name, style: text.h1)),
          InkWell(
            onTap: onRatingTap,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
            child: Text.rich(
              TextSpan(children: [
                ratingSpan(context,
                    rating: r.reviewCount > 0 ? r.rating : 0,
                    count: r.reviewCount > 0 ? r.reviewCount : null,
                    newLabel: s.newRestaurant),
                TextSpan(
                    text:
                        ' · ${s.deliveryMinutes(r.deliveryTimeMin)} · $feeText'),
              ]),
              style: text.secondary,
            ),
          ),
          Text.rich(
            TextSpan(children: [
              TextSpan(
                  text: r.isOpen ? s.openNow : s.closedNow,
                  style: text.label.copyWith(color: r.isOpen ? p.brand : null)),
              if (!r.isOpen && hours != null) TextSpan(text: ' · $hours'),
              if (r.hasOffer) ...[
                const TextSpan(text: ' · '),
                TextSpan(text: r.offer!.trim(), style: text.offer),
              ],
            ]),
            style: text.secondary,
          ),
          if (!r.isOpen) Text(s.closedNotice, style: text.secondary),
        ],
      ),
    );
  }
}
