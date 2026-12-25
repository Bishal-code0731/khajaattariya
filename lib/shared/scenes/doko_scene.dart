import 'package:flutter/material.dart';
import '../../core/motion/reduced_motion.dart';
import 'moment_scene.dart';
import 'scene_art.dart';

/// The basket that holds the cart. It leans over while [tipped].
class DokoScene extends StatefulWidget {
  const DokoScene({super.key, required this.tipped, this.height = 160});

  final bool tipped;
  final double height;

  @override
  State<DokoScene> createState() => _DokoSceneState();
}

class _DokoSceneState extends State<DokoScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lean = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 550));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _move();
  }

  @override
  void didUpdateWidget(DokoScene old) {
    super.didUpdateWidget(old);
    if (old.tipped != widget.tipped) _move();
  }

  void _move() {
    final to = widget.tipped ? 1.0 : 0.0;
    if (reducedMotion(context)) {
      _lean.value = to;
    } else {
      _lean.animateTo(to,
          duration: Duration(milliseconds: widget.tipped ? 700 : 300),
          curve: Curves.easeOutBack);
    }
  }

  @override
  void dispose() {
    _lean.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: CustomPaint(
            painter: ScenePainter(
              design: const Size(200, 160),
              time: _lean,
              seconds: 1,
              paintScene: (art, t, _) => _paint(art, t),
            ),
          ),
        ),
      );

  static void _paint(SceneArt art, double lean) {
    art
      ..oval(100, 149, 56, 6, SceneColors.bark.withValues(alpha: .18))
      ..around(128, 146, () {
        art.around(100, 60, () {
          art
            ..momo(76, 46)
            ..momo(103, 40, 1.05)
            ..fill('M116 16h22l-4 42h-14Z', const Color(0xFFC58A54))
            ..rect(115, 12, 24, 6, const Color(0xFFEACDA3), r: 3)
            ..ring(64, 56, 13, 7, SceneColors.clay);
        }, dx: 7 * lean, dy: -7 * lean);
        final basket = Path()
          ..addPolygon(const [
            Offset(46, 56),
            Offset(154, 56),
            Offset(128, 146),
            Offset(72, 146)
          ], true);
        art.canvas
          ..drawPath(basket, Paint()..color = SceneColors.clay)
          ..save()
          ..clipPath(basket);
        for (var i = 0; i < 15; i++) {
          final a = 32.0 + i * 11, b = 168.0 - i * 11;
          final paint = Paint()..strokeWidth = 3.6;
          art.canvas
            ..drawLine(Offset(a, 50), Offset(a + 34, 154),
                paint..color = SceneColors.wood)
            ..drawLine(
                Offset(b, 50),
                Offset(b - 34, 154),
                Paint()
                  ..strokeWidth = 3.6
                  ..color = SceneColors.tan);
        }
        art
          ..rect(40, 96, 120, 4, SceneColors.wood)
          ..rect(40, 121, 120, 4, SceneColors.wood);
        art.canvas.restore();
        art.rect(41, 50, 118, 11, SceneColors.wood, r: 5.5);
      }, turn: .4 * lean);
  }
}
