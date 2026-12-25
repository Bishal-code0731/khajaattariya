import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/motion/mini3d.dart';
import '../../core/motion/reduced_motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';

/// A 3D food box that opens once and shows a steaming bowl.
class FoodBox extends StatefulWidget {
  const FoodBox({super.key, this.size = 190});

  final double size;

  @override
  State<FoodBox> createState() => _FoodBoxState();
}

class _FoodBoxState extends State<FoodBox> with SingleTickerProviderStateMixin {
  static const _seconds = 5.0;

  late final AnimationController _play = AnimationController(
      vsync: this, duration: Duration(milliseconds: (_seconds * 1000).round()));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reducedMotion(context)) {
      _play.value = 1;
      return;
    }
    _play.forward();
    if (!kIsWeb) HapticFeedback.mediumImpact().catchError((_) {});
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _FoodBoxPainter(
              play: _play,
              shadow: context.isDark
                  ? AppColors.black.withValues(alpha: 0.4)
                  : AppColors.pineDeep.withValues(alpha: 0.13),
              steam: context.isDark
                  ? AppColors.white.withValues(alpha: 0.35)
                  : AppColors.lightTextHint.withValues(alpha: 0.5),
            ),
          ),
        ),
      );
}

class _FoodBoxPainter extends CustomPainter {
  _FoodBoxPainter(
      {required this.play, required this.shadow, required this.steam})
      : super(repaint: play);

  final Animation<double> play;
  final Color shadow, steam;

  static final _r = Renderer3D(capacity: 1500);
  static const _kraft = Color(0xFFE3B778);
  static const _inside = Color(0xFFC99A5B);
  static const _light =
      Light3D(direction: V3(-0.35, 0.8, 0.8), ambient: 0.66, strength: 0.44);

  // The box is 1 wide and 0.72 high, standing on y = 0.
  static const _h = 0.72;
  static final _back = _walls(front: false);
  static final _front = _walls(front: true);
  static final _bowl = _food();
  static final _flap = (MeshBuilder()
        ..quad(const V3(-0.5, 0, 0), const V3(0.5, 0, 0),
            const V3(0.47, 0, 0.5), const V3(-0.47, 0, 0.5), _kraft)
        ..quad(const V3(-0.47, 0, 0.5), const V3(0.47, 0, 0.5),
            const V3(0.5, 0, 0), const V3(-0.5, 0, 0), _inside))
      .build();

  static Mesh _walls({required bool front}) {
    final m = MeshBuilder();
    if (!front) {
      m.quad(const V3(-.5, 0, -.5), const V3(-.5, 0, .5), const V3(.5, 0, .5),
          const V3(.5, 0, -.5), _inside);
    }
    if (front) {
      m.quad(const V3(-.5, 0, .5), const V3(-.5, 0, -.5), const V3(.5, 0, -.5),
          const V3(.5, 0, .5), _kraft);
    }
    for (var i = 0; i < 4; i++) {
      m.xf = Xf.rotY(i * math.pi / 2);
      const a = V3(-.5, 0, .5), b = V3(.5, 0, .5);
      const c = V3(.5, _h, .5), d = V3(-.5, _h, .5);
      if (front) {
        m.quad(a, b, c, d, _kraft);
        // Marigold ribbon down the middle of each side.
        m.decal = true;
        m.quad(
            const V3(-.07, 0, .504),
            const V3(.07, 0, .504),
            const V3(.07, _h, .504),
            const V3(-.07, _h, .504),
            AppColors.marigold);
        m.decal = false;
      } else {
        m.quad(d, c, b, a, _inside);
      }
    }
    return m.build();
  }

  static Mesh _food() {
    final m = MeshBuilder()
      ..tube(0, 0, 0, 0.2, 0.36, 0.2, AppColors.pine,
          sides: 14, top: const Color(0xFFE9A23B));
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      m.ball(0.2 * math.cos(a), 0.23, 0.2 * math.sin(a), 0.1,
          const Color(0xFFFFF6E6),
          squash: 0.75);
    }
    m
      ..ball(0, 0.28, 0, 0.11, const Color(0xFFFFF6E6), squash: 0.8)
      ..ball(0.06, 0.36, 0.05, 0.03, const Color(0xFF55A84F), sides: 5)
      ..ball(-0.05, 0.36, 0.04, 0.026, const Color(0xFFD8452E), sides: 5);
    return m.build();
  }

  static double _part(double t, double from, double to, Curve curve) =>
      curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final t = play.value * _FoodBoxState._seconds;
    final p = (t / 1.5).clamp(0.0, 1.0);
    final u = size.shortestSide;

    // 0 = flaps wide open, 1 = shut.
    final shut = 1 - _part(p, 0.2, 0.55, Curves.easeOutBack);
    final food = 0.12 + _part(p, 0.45, 0.95, Curves.easeOutBack) * 0.5;
    final turn = 0.5 + (1 - _part(p, 0, 0.7, Curves.easeOutCubic)) * 1.4;
    final squash =
        1 - math.sin(_part(p, 0, 0.25, Curves.linear) * math.pi) * 0.1;

    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(size.width / 2, size.height * 0.83),
            width: u * 0.66,
            height: u * 0.13),
        Paint()..color = shadow);

    _r.begin(
      origin: Offset(size.width / 2, size.height * 0.76),
      scale: u * 0.44,
      camera: 5.5,
      light: _light,
    );
    final box = Xf.rotX(0.42) *
        Xf.rotY(turn) *
        Xf(const V3(1, 0, 0), V3(0, squash, 0), const V3(0, 0, 1));

    _r.add(_back, box);
    final flaps = [
      for (var i = 0; i < 4; i++)
        box *
            Xf.rotY(i * math.pi / 2) *
            Xf.move(0, _h, 0.5) *
            Xf.rotX(-_flapAngle(shut, i.isEven)),
    ];
    // Flaps behind the food first, then the food, then what is in front.
    final order = List.generate(4, (i) => i)
      ..sort((a, b) => flaps[a]
          .apply(const V3(0, 0, .25))
          .z
          .compareTo(flaps[b].apply(const V3(0, 0, .25)).z));
    final closed = shut > 0.85;
    if (!closed) {
      for (final i in order.take(2)) {
        _r.add(_flap, flaps[i]);
      }
      _r.add(_bowl, box * Xf.move(0, food, 0));
    }
    if (food > 0.3) {
      _r.flush(canvas);
      _steam(canvas, _r.project(box.apply(V3(0, food + 0.42, 0))), u, t, p);
    }
    _r.add(_front, box);
    for (final i in closed ? order : order.skip(2)) {
      _r.add(_flap, flaps[i]);
    }
    _r.flush(canvas);
  }

  /// Side flaps close first, so the long ones end up on top.
  double _flapAngle(double shut, bool last) {
    final s = last ? (shut * 1.3 - 0.3) : shut * 1.3;
    final k = s.clamp(-0.2, 1.0);
    return (1 - k) * 0.75 + k * math.pi - (last && k == 1 ? 0.012 : 0);
  }

  void _steam(Canvas canvas, Offset at, double u, double t, double p) {
    final show = _part(p, 0.7, 1, Curves.ease);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = u * 0.018;
    for (var i = -1; i <= 1; i++) {
      final path = Path();
      for (var k = 0; k <= 10; k++) {
        final f = k / 10;
        final x = at.dx +
            i * u * 0.09 +
            math.sin(f * 5 + t * 2.4 + i) * u * 0.02 * (0.3 + f);
        final y = at.dy - f * u * 0.17 - (i == 0 ? u * 0.03 : 0);
        k == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      final pulse = 0.65 + 0.35 * math.sin(t * 1.8 + i * 1.7);
      paint.color = steam.withValues(alpha: steam.a * show * pulse);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_FoodBoxPainter old) =>
      old.shadow != shadow || old.steam != steam;
}
