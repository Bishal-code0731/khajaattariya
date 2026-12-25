import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/motion/svg_path.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// The few colours every scene is drawn with: pine, marigold and soft neutrals.
class SceneColors {
  SceneColors._();

  static const cream = Color(0xFFFBF5E9);
  static const sand = Color(0xFFF3E6CC);
  static const tan = Color(0xFFE2CDA4);
  static const clay = Color(0xFFC98F5E);
  static const wood = Color(0xFF9A6A43);
  static const bark = Color(0xFF5F4029);
  static const steel = Color(0xFFC9CFCC);
  static const steelDark = Color(0xFF8E9894);
  static const night = Color(0xFF15211C);
  static const sage = Color(0xFFB9CDBD);
  static const mist = Color(0xFFDDE8E0);
  static const skin = Color(0xFFC48E66);
}

/// How far [t] is between [from] and [to], shaped by [curve].
double part(double t, double from, double to,
        [Curve curve = Curves.easeOutCubic]) =>
    curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

/// Small drawing helper shared by the scenes.
class SceneArt {
  SceneArt(this.canvas);

  final Canvas canvas;

  void fill(String d, Color color) =>
      canvas.drawPath(svgPath(d), Paint()..color = color);

  void line(String d, Color color, double width) => canvas.drawPath(
      svgPath(d),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round);

  void rect(double x, double y, double w, double h, Color color,
          {double r = 0}) =>
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          Paint()..color = color);

  void circle(double x, double y, double r, Color color) =>
      canvas.drawCircle(Offset(x, y), r, Paint()..color = color);

  void ring(double x, double y, double r, double width, Color color) =>
      canvas.drawCircle(
          Offset(x, y),
          r,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = width);

  void oval(double x, double y, double rx, double ry, Color color) =>
      canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
          Paint()..color = color);

  /// Draws [body] turned and scaled around ([x], [y]), then moved.
  void around(double x, double y, VoidCallback body,
      {double turn = 0,
      double scale = 1,
      double? scaleX,
      double skewY = 0,
      double dx = 0,
      double dy = 0}) {
    if (scale == 0 || scaleX == 0) return;
    canvas
      ..save()
      ..translate(x + dx, y + dy)
      ..rotate(turn)
      ..scale(scaleX ?? scale, scale)
      ..skew(0, math.tan(skewY))
      ..translate(-x, -y);
    body();
    canvas.restore();
  }

  void faded(double opacity, Rect bounds, VoidCallback body) {
    if (opacity <= 0) return;
    if (opacity >= 1) return body();
    canvas.saveLayer(
        bounds, Paint()..color = AppColors.black.withValues(alpha: opacity));
    body();
    canvas.restore();
  }

  void text(double x, double y, String text, double size, Color color) {
    final painter = TextPainter(
      text: TextSpan(
          text: text,
          style: AppTypography.headingMedium
              .copyWith(fontSize: size, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, Offset(x - painter.width / 2, y - painter.height / 2))
      ..dispose();
  }

  void flower(double x, double y, double r, Color color) {
    for (var i = 0; i < 7; i++) {
      final a = i * 2 * math.pi / 7;
      circle(
          x + r * .72 * math.cos(a), y + r * .72 * math.sin(a), r * .46, color);
    }
    circle(x, y, r * .74, color);
    circle(x, y, r * .34, AppColors.marigoldDeep.withValues(alpha: .55));
  }

  /// Marigold garland hanging from ([x1], [y]) to ([x2], [y]).
  void garland(double x1, double x2, double y, double sag,
      {int loops = 1, int flowers = 9}) {
    const light = AppColors.marigold, dark = Color(0xFFE48A17);
    final w = (x2 - x1) / loops;
    for (var l = 0; l < loops; l++) {
      for (var i = 0; i <= flowers; i++) {
        final k = i / flowers;
        flower(x1 + (l + k) * w, y + sag * 4 * k * (1 - k), 6.4,
            i % 3 == 1 ? dark : light);
      }
    }
    for (var l = 0; l <= loops; l++) {
      final x = x1 + l * w;
      for (var j = 1; j < 4; j++) {
        flower(x, y + j * 11, 5.4, j.isOdd ? dark : light);
      }
      around(0, 0, () => fill('M0 0q-7 9 0 18q7 -9 0 -18', AppColors.pine),
          dx: x, dy: y + 40);
    }
  }

  /// A dumpling about 30 wide.
  void momo(double x, double y, [double scale = 1]) => around(0, 0, () {
        fill('M-15 7Q-15 -12 0 -15Q15 -12 15 7Q0 14 -15 7Z',
            const Color(0xFFFFFAF0));
        line('M-15 7Q-15 -12 0 -15Q15 -12 15 7Q0 14 -15 7Z', SceneColors.tan,
            1.2);
        line('M0 -15q-7 7 -8 15M0 -15q0 7 0 14M0 -15q7 7 8 15', SceneColors.tan,
            1.4);
      }, dx: x, dy: y, scale: scale);

  /// Three rising wisps above ([x], [y]); [t] is in seconds.
  void steam(double x, double y, double t, Color color, [double strength = 1]) {
    for (var i = 0; i < 3; i++) {
      final k = (t / 2.4 + i * .33) % 1;
      final alpha = (k < .4 ? k / .4 : (1 - k) / .6) * .75 * strength;
      if (alpha <= 0) continue;
      around(
          0,
          0,
          () => line('M0 0q-7 -9 0 -18q7 -9 0 -18',
              color.withValues(alpha: color.a * alpha), 3.6),
          dx: x + (i - 1) * 14,
          dy: y + 8 - k * 22);
    }
  }
}
