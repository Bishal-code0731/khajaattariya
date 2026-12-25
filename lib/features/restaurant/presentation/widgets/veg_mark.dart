import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Green dot in a square for vegetarian, brown triangle for the rest.
class VegMark extends StatelessWidget {
  const VegMark({super.key, required this.isVeg, this.size = 15});

  final bool isVeg;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = context.s.customer;
    return Semantics(
      label: isVeg ? s.veg : s.nonVeg,
      child: CustomPaint(
          size: Size.square(size), painter: _VegMarkPainter(isVeg: isVeg)),
    );
  }
}

/// Dish name with its [VegMark] in front.
class DishName extends StatelessWidget {
  const DishName(
      {super.key, required this.name, required this.isVeg, this.style});

  final String name;
  final bool isVeg;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 7),
              child: VegMark(isVeg: isVeg),
            ),
          ),
          TextSpan(text: name),
        ]),
        style: style ?? context.text.h3,
      );
}

class _VegMarkPainter extends CustomPainter {
  const _VegMarkPainter({required this.isVeg});

  final bool isVeg;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 16);
    final color = isVeg ? AppColors.vegMark : AppColors.nonVegMark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(1, 1, 14, 14), const Radius.circular(3)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    final fill = Paint()..color = color;
    if (isVeg) {
      canvas.drawCircle(const Offset(8, 8), 3.4, fill);
    } else {
      canvas.drawPath(
          Path()
            ..moveTo(8, 4.5)
            ..lineTo(11.8, 11.2)
            ..lineTo(4.2, 11.2)
            ..close(),
          fill);
    }
  }

  @override
  bool shouldRepaint(_VegMarkPainter old) => old.isVeg != isVeg;
}
