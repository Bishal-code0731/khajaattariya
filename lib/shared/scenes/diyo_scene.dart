import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'scene_art.dart';

/// A lit diyo under a garland. `web/index.html` draws the same picture while
/// the website loads, so change both together.
class DiyoPainter extends CustomPainter {
  const DiyoPainter({required this.t, required this.dark, this.top = 0});

  /// Seconds since the app opened.
  final double t;
  final bool dark;

  /// Height of the status bar. The garland hangs below it.
  final double top;

  static const night = SceneColors.night;
  static const day = SceneColors.cream;

  static double _scale(Size size) =>
      math.min(size.width / 280, size.height / 520).clamp(.5, 1.7);

  /// Where the flame ends. Everything above it is free for words.
  static double flameTop(Size size) => size.height * .62 - 84 * _scale(size);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = dark ? night : day);
    final k = _scale(size);
    final centre = Offset(size.width / 2, size.height * .62);
    final flame = centre.translate(0, -40 * k);
    final glow = 118 * k * (1 + .03 * math.sin(t * 7));
    canvas.drawCircle(
        flame,
        glow,
        Paint()
          ..shader = RadialGradient(colors: [
            AppColors.marigold.withValues(alpha: dark ? .5 : .34),
            AppColors.marigold.withValues(alpha: 0),
          ]).createShader(Rect.fromCircle(center: flame, radius: glow)));

    canvas
      ..save()
      ..translate(centre.dx - 140 * k, centre.dy - 340 * k)
      ..scale(k);
    final art = SceneArt(canvas)
      ..oval(140, 388, 66, 7, const Color(0x24000000))
      ..fill('M76 322Q140 346 204 322Q198 382 140 384Q82 382 76 322Z',
          const Color(0xFFB4683F))
      ..fill(
          'M76 322Q140 346 204 322Q202 336 198 344Q140 364 82 344Q78 336 76 322Z',
          SceneColors.clay)
      ..oval(140, 323, 63, 11, SceneColors.bark)
      ..oval(140, 325, 52, 7, AppColors.marigoldDeep);
    for (final x in const [96.0, 118.0, 140.0, 162.0, 184.0]) {
      art.circle(x, 357 - (x - 140).abs() * .09, 3.2, SceneColors.cream);
    }
    art.line('M140 326v-9', SceneColors.bark, 4);
    final flicker = math.sin(t * 9) * .035 + math.sin(t * 5.3) * .03;
    art.around(140, 322, () {
      art
        ..fill('M140 256C164 288 162 312 140 322C118 312 116 288 140 256Z',
            AppColors.marigold)
        ..fill('M140 282C153 298 152 313 140 320C128 313 127 298 140 282Z',
            const Color(0xFFFFEDB8));
    }, scale: 1 + flicker, turn: flicker * .5);
    canvas.restore();

    final loops = math.max(2, (size.width / 190).round());
    SceneArt(canvas).around(size.width / 2, 0, () {
      SceneArt(canvas)
          .garland(-6, size.width + 6, 0, 26, loops: loops, flowers: 9);
    }, dy: top, turn: math.sin(t * 1.4) * .004);
  }

  @override
  bool shouldRepaint(DiyoPainter old) => old.t != t || old.dark != dark;
}
