import 'package:flutter/material.dart';
import '../../core/motion/reduced_motion.dart';
import 'scene_art.dart';

/// Plays a drawn scene for [seconds], then rests on its last picture.
/// With less motion asked for, it shows that last picture right away.
class MomentScene extends StatefulWidget {
  const MomentScene({
    super.key,
    required this.design,
    required this.seconds,
    required this.paint,
    this.loop = false,
    this.fill = false,
  });

  /// The size the scene was drawn at. It is scaled to fit the space it gets.
  final Size design;
  final double seconds;

  /// Draws the scene at a time in seconds. [visible] is the area that shows,
  /// which is wider than [design] when [fill] is set.
  final void Function(SceneArt art, double t, Rect visible) paint;
  final bool loop;

  /// Lets the background run to the edges instead of leaving empty sides.
  final bool fill;

  @override
  State<MomentScene> createState() => _MomentSceneState();
}

class _MomentSceneState extends State<MomentScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (widget.seconds * 1000).round()));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reducedMotion(context)) {
      _play.value = 1;
    } else if (widget.loop) {
      _play.repeat();
    } else {
      _play.forward();
    }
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
            size: Size.infinite,
            painter: ScenePainter(
              design: widget.design,
              time: _play,
              seconds: widget.seconds,
              fill: widget.fill,
              paintScene: widget.paint,
            ),
          ),
        ),
      );
}

class ScenePainter extends CustomPainter {
  ScenePainter({
    required this.design,
    required this.time,
    required this.seconds,
    required this.paintScene,
    this.fill = false,
  }) : super(repaint: time);

  final Size design;
  final Animation<double> time;
  final double seconds;
  final bool fill;
  final void Function(SceneArt art, double t, Rect visible) paintScene;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final k = (size.width / design.width) < (size.height / design.height)
        ? size.width / design.width
        : size.height / design.height;
    final left = (size.width - design.width * k) / 2;
    final top = (size.height - design.height * k) / 2;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(left, top)
      ..scale(k);
    final visible = fill
        ? Rect.fromLTWH(-left / k, -top / k, size.width / k, size.height / k)
        : Offset.zero & design;
    paintScene(SceneArt(canvas), time.value * seconds, visible);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ScenePainter old) => true;
}
