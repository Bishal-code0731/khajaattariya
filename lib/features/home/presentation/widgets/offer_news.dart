import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../payments/domain/models/coupon_model.dart';
import '../../domain/models/restaurant_model.dart';
import 'offer_coupon_tile.dart';

/// One offer: a coupon with a code, or something that opens a restaurant.
class OfferNews {
  const OfferNews(
      {required this.id,
      required this.title,
      this.body,
      this.place,
      this.code,
      this.restaurantId,
      this.imageUrl,
      this.dish});
  final String id;
  final String title;
  final String? body;

  /// Where or when it counts: the restaurant, or "Min. order Rs 300".
  final String? place;
  final String? code;
  final String? restaurantId;
  final String? imageUrl;
  final DishKind? dish;
}

/// Coupons first, then banners, then what open restaurants offer themselves.
List<OfferNews> offerNews(BuildContext context,
    {List<CouponModel>? coupons,
    List<Map<String, dynamic>>? banners,
    List<RestaurantModel>? restaurants}) {
  final s = context.s.customer;
  return [
    for (final c in coupons ?? const <CouponModel>[])
      OfferNews(
          id: 'coupon:${c.id}',
          title: couponHeadline(context, c),
          body: c.description,
          place: c.minOrderAmount > 0
              ? s.minOrder(AppFormat.money(context, c.minOrderAmount))
              : s.noMinOrder,
          code: c.code),
    for (final b in banners ?? const <Map<String, dynamic>>[])
      if ((b['title'] as String? ?? '').trim().isNotEmpty &&
          (b['restaurant_id'] as String? ?? '').isNotEmpty)
        OfferNews(
            id: 'banner:${b['id']}',
            title: (b['title'] as String).trim(),
            body: b['subtitle'] as String?,
            place: b['subtitle'] as String?,
            restaurantId: b['restaurant_id'] as String,
            imageUrl: b['image_url'] as String?,
            dish: DishKind.of(b['title'] as String)),
    for (final r in restaurants ?? const <RestaurantModel>[])
      if (r.isOpen && r.hasOffer)
        OfferNews(
            id: 'restaurant:${r.id}',
            title: r.offer!.trim(),
            place: r.name,
            restaurantId: r.id,
            dish: DishKind.forRestaurant(name: r.name, cuisine: r.cuisineType)),
  ];
}

Future<void> copyOfferCode(BuildContext context, String code) async {
  await Clipboard.setData(ClipboardData(text: code));
  if (context.mounted) {
    AppSnackbar.success(context, context.s.customer.codeCopied(code));
  }
}
