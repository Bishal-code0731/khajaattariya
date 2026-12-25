import 'package:flutter/material.dart';
import '../../core/l10n/s.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';

/// Star, "4.3 (120)" for the start of a details line.
TextSpan ratingSpan(BuildContext context,
    {required double rating, int? count, String? newLabel}) {
  final p = context.palette;
  final strong = TextStyle(color: p.textPrimary, fontWeight: FontWeight.w700);
  if (rating <= 0 || (count ?? 1) <= 0) {
    return TextSpan(
        text: newLabel ?? context.s.customer.newRestaurant,
        style: strong.copyWith(color: p.brand));
  }
  return TextSpan(children: [
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.only(right: 2),
        child: Icon(Icons.star_rounded, size: 16, color: p.accent),
      ),
    ),
    TextSpan(text: rating.toStringAsFixed(1), style: strong),
    if (count != null) TextSpan(text: ' ($count)'),
  ]);
}

class RatingBadge extends StatelessWidget {
  const RatingBadge(
      {super.key, required this.rating, this.count, this.newLabel});

  final double rating;
  final int? count;

  /// Shown instead of a number when there are no reviews yet.
  final String? newLabel;

  @override
  Widget build(BuildContext context) => Text.rich(
        ratingSpan(context, rating: rating, count: count, newLabel: newLabel),
        style: context.text.secondary,
      );
}
