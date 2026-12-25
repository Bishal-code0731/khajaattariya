import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/motion/reduced_motion.dart';
import '../../core/theme/app_palette.dart';
import 'moment_scene.dart';
import 'scene_art.dart';

/// A thali that fills up as the order moves on: 0 is empty, 5 is delivered.
class ThaliScene extends StatefulWidget {
  const ThaliScene({super.key, required this.level, this.size = 190});

  final int level;
  final double size;

  @override
  State<ThaliScene> createState() => _ThaliSceneState();
}

class _ThaliSceneState extends State<ThaliScene>
    with SingleTickerProviderStateMixin {
  static const _seconds = 4.0;

  late final AnimationController _play = AnimationController(
      vsync: this, duration: Duration(milliseconds: (_seconds * 1000).round()));
  int _from = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _run();
  }

  @override
  void didUpdateWidget(ThaliScene old) {
    super.didUpdateWidget(old);
    if (old.level == widget.level) return;
    _from = old.level < widget.level ? old.level : 0;
    _run();
  }

  void _run() {
    if (reducedMotion(context)) {
      _play.value = 1;
    } else {
      _play.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: ScenePainter(
            design: const Size(250, 250),
            time: _play,
            seconds: _seconds,
            paintScene: (art, t, _) =>
                _paint(art, t, _from, widget.level, dark),
          ),
        ),
      ),
    );
  }

  static const _bowlAngles = [-126.0, -54.0, 18.0, 90.0, 162.0];

  static void _paint(SceneArt art, double t, int from, int level, bool dark) {
    const c = 125.0;
    final plate = dark ? const Color(0xFFB98A45) : const Color(0xFFE6BE74);
    final inner = dark ? const Color(0xFFA67A3A) : const Color(0xFFDDB064);
    final rim = dark ? const Color(0xFF8A6430) : const Color(0xFFBF9148);

    /// Foods that were already there stay; new ones pop in one after another.
    double pop(int step, int order) {
      if (step > level) return 0;
      if (step <= from) return 1;
      final start = (step - from - 1) * .16 + order * .1;
      return part(t, start, start + .5, Curves.easeOutBack);
    }

    final done = level >= 5 ? part(t, .5, 1.3, Curves.easeOutBack) : 0.0;
    art
      ..circle(c, c + 6, 114, const Color(0x1F3A2A12))
      ..around(c, c, () {
        art
          ..circle(c, c, 112, plate)
          ..ring(c, c, 106, 1.6, rim)
          ..circle(c, c, 100, inner);
        for (var i = 0; i < 5; i++) {
          final a = _bowlAngles[i] * math.pi / 180;
          final x = c + 70 * math.cos(a), y = c + 70 * math.sin(a);
          art
            ..circle(x, y + 2, 25, rim.withValues(alpha: .6))
            ..circle(x, y, 25, plate)
            ..circle(x, y, 20.5, rim);
          final step = i < 2 ? 2 : (i < 4 ? 3 : 4);
          art.around(x, y, () => _food(art, i, x, y),
              scale: pop(step, i.isOdd ? 1 : 0));
        }
        art.around(c, c, () => _rice(art, c), scale: pop(1, 0));
      }, scale: 1 + .05 * done, turn: .12 * done);
    if (level >= 5 && t > .8) {
      final fade = part(t, .8, 1.4) * (1 - part(t, 3.2, 4));
      art.steam(c, 78, t, const Color(0xFFFFFFFF), fade);
    }
  }

  static void _rice(SceneArt art, double c) {
    art.fill(
        'M93 130Q89 102 109 96Q125 86 143 97Q163 104 158 130Q157 152 129 156Q97 152 93 130Z',
        const Color(0xFFFFFEF9));
    for (var i = 0; i < 30; i++) {
      final a = i * 2.4, r = 4.8 * math.sqrt(i);
      final x = c + r * math.cos(a), y = c + 1 + r * .95 * math.sin(a);
      art.around(x, y, () => art.oval(x, y, 3.4, 1.4, const Color(0xFFEFE8D6)),
          turn: i * .8);
    }
  }

  static const _foods = [
    (Color(0xFFE9B84A), Color(0xFF5E8A52)), // dal
    (Color(0xFFC07B45), Color(0xFFE6B267)), // tarkari
    (Color(0xFF55845A), Color(0xFF3E6A45)), // saag
    (Color(0xFFC4694A), Color(0xFFE0987A)), // achar
    (Color(0xFFFFFDF7), Color(0xFFF0E9DA)), // dahi
  ];
  static const _bits = [
    Offset(-8, -6),
    Offset(7, -8),
    Offset(-2, 4),
    Offset(9, 7),
    Offset(-10, 7),
  ];

  static void _food(SceneArt art, int i, double x, double y) {
    final (base, bit) = _foods[i];
    art.circle(x, y, 19.5, base);
    final size = i == 0 ? 2.2 : (i == 4 ? 4.0 : 3.6);
    for (final o in i == 4 ? _bits.take(2) : _bits) {
      art.circle(x + o.dx, y + o.dy, size, bit);
    }
  }
}
