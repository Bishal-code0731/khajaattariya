import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../../../../core/motion/reduced_motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/scenes/scene_art.dart';

/// How far along a delivery is.
enum RoadStop {
  shop(0),
  onTheWay(.5),
  door(1);

  const RoadStop(this.at);

  /// 0 beside the shop, 1 beside the house.
  final double at;
}

/// Small picture of the trip: shop, scooter, house.
class RoadStrip extends StatelessWidget {
  const RoadStrip({super.key, required this.stop, required this.label});

  final RoadStop stop;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: label,
      image: true,
      child: Container(
        // Short phones keep the room for the address and the amount.
        height: MediaQuery.sizeOf(context).height < 700 ? 76 : 108,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            color: p.surfaceAlt, borderRadius: BorderRadius.circular(20)),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: stop.at),
          duration: reducedMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 900),
          curve: Curves.easeInOutCubic,
          builder: (context, at, _) => CustomPaint(
            size: Size.infinite,
            painter: _RoadPainter(at: at, road: p.border, done: p.brand),
          ),
        ),
      ),
    );
  }
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter(
      {required this.at, required this.road, required this.done});

  final double at;
  final Color road;
  final Color done;

  static const _wall = Color(0xFFFFFAF0);
  static const _edge = Color(0xFFDCC79E);
  static const _glass = Color(0xFFF3D9A4);
  static const _roof = Color(0xFFB9684A);
  static const _door = Color(0xFF2F6FA3);
  static const _tyre = Color(0xFF2A2F2D);

  @override
  void paint(Canvas canvas, Size size) {
    final art = SceneArt(canvas);
    canvas.translate(0, (size.height - 92) / 2);
    const from = 46.0 + AppSpacing.sm;
    final to = size.width - from;
    // The scooter never covers the shop, however short the road.
    final x = lerpDouble(from + 72, to - 42, at)!;
    void line(double end, Color color) => canvas.drawLine(
        const Offset(from, 74),
        Offset(end, 74),
        Paint()
          ..color = color
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round);
    line(to, road);
    line(x, done);
    art
      ..around(0, 0, () => _shop(art), dx: from - 34, dy: 14)
      ..around(0, 0, () => _house(art), dx: to - 28, dy: 14)
      ..around(0, 0, () => _scooter(art), dx: x - 32, dy: 30);
  }

  static void _block(SceneArt art, double x, double y, double w, double h) =>
      art
        ..rect(x - .8, y - .8, w + 1.6, h + 1.6, _edge, r: 3.8)
        ..rect(x + .8, y + .8, w - 1.6, h - 1.6, _wall, r: 2.2);

  static void _shop(SceneArt art) {
    _block(art, 7, 22, 48, 33);
    art
      ..rect(13, 32, 14, 23, AppColors.pine, r: 2)
      ..rect(33, 32, 16, 12, _glass, r: 2)
      ..fill('M8 6H54L58 21H4Z', AppColors.marigold)
      ..fill('M17.5 6H26.5L25.5 21H14.8ZM35.5 6H44.5L47.2 21H36.5Z', _wall);
    for (var i = 0; i < 5; i++) {
      art.circle(
          9.4 + i * 10.8, 21, 5.4, i.isEven ? AppColors.marigold : _wall);
    }
  }

  static void _house(SceneArt art) {
    _block(art, 10, 26, 42, 29);
    art
      ..fill('M31 4L59 28H3Z', _roof)
      ..rect(26, 36, 12, 19, _door, r: 2)
      ..rect(42, 33, 7, 8, _glass, r: 1.5)
      ..rect(14, 33, 7, 8, _glass, r: 1.5);
  }

  static void _scooter(SceneArt art) {
    for (final x in [15.0, 52.0]) {
      art
        ..circle(x, 38, 8, _tyre)
        ..circle(x, 38, 3.4, SceneColors.steel);
    }
    art
      ..rect(2, 6, 22, 18, AppColors.marigold, r: 3)
      ..line('M2 13H24', AppColors.marigoldDeep, 1.6)
      ..fill(
          'M6 34C6 26 12 25 20 25H31C33 25 34 27 34 30H41C41 22 42 17 44 12L49 12C48 20 50 26 55 30L58 34H46L42 38H24C24 30 8 28 6 34Z',
          AppColors.pine)
      ..line('M41 9H50', _tyre, 3)
      ..rect(24, 20, 14, 5, _tyre, r: 2.5);
  }

  @override
  bool shouldRepaint(_RoadPainter old) =>
      old.at != at || old.road != road || old.done != done;
}
