import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/motion/reduced_motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import 'moment_scene.dart';
import 'scene_art.dart';

/// Two knocks, then the door opens to the rider with the food.
class DoorScene extends StatefulWidget {
  const DoorScene({super.key, this.height = 220});

  final double height;

  @override
  State<DoorScene> createState() => _DoorSceneState();
}

class _DoorSceneState extends State<DoorScene> {
  bool _knocked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_knocked) return;
    _knocked = true;
    if (!kIsWeb && !reducedMotion(context)) {
      HapticFeedback.mediumImpact().catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: MomentScene(
        design: const Size(250, 235),
        seconds: 3,
        fill: true,
        paint: (art, t, area) => _paint(art, t, area, dark),
      ),
    );
  }

  static void _paint(SceneArt art, double t, Rect area, bool dark) {
    final wall = dark ? const Color(0xFF2A302B) : SceneColors.sand;
    final joint = dark ? const Color(0xFF353C36) : const Color(0xFFEADABB);
    final ground = dark ? const Color(0xFF1F2521) : SceneColors.tan;
    art.canvas.drawRect(area, Paint()..color = wall);
    for (var row = 0; row < 12; row++) {
      final y = row * 20.0;
      final offset = row.isOdd ? 23.0 : 0.0;
      for (var x = (area.left / 46).floor() * 46.0 - offset;
          x < area.right;
          x += 46) {
        if ((x ~/ 23 * 3 + row * 5) % 4 == 0) {
          art.rect(x + 2, y + 2, 42, 16, joint, r: 2);
        }
      }
    }
    art.canvas.drawRect(Rect.fromLTRB(area.left, 222, area.right, area.bottom),
        Paint()..color = ground);

    const left = 70.0, right = 180.0, top = 34.0, bottom = 224.0;
    art
      ..fill('M52 20H198L206 8H44Z', SceneColors.bark)
      ..rect(57, 20, 136, 206, SceneColors.bark)
      ..rect(left, top, 110, 190, const Color(0xFFFBE7BE));

    final open = part(t, 1.1, 1.8, Curves.easeInOutCubic);
    art.canvas
      ..save()
      ..clipRect(const Rect.fromLTRB(left, top, right, bottom));
    if (open > 0) {
      art
        ..circle(158, 66, 15, const Color(0xFFFFF6DF))
        ..fill(
            'M60 150L98 104L124 140L150 100L192 150V230H60Z', SceneColors.sage);
      art.around(125, 224, () => _rider(art),
          dy: 12 * (1 - part(t, 1.3, 1.9, Curves.easeOutBack)));
    }
    art.canvas.restore();

    double knock(double at) {
      final k = (t - at) / .32;
      return k <= 0 || k >= 1 ? 0 : math.sin(k * math.pi * 3) * (1 - k) * 2.4;
    }

    final shake = knock(.15) + knock(.6);
    art.around(0, 0, () {
      art
        ..around(left, 129, () => _leaf(art, left, false),
            scaleX: 1 - .85 * open, skewY: .14 * open)
        ..around(right, 129, () => _leaf(art, 125, true),
            scaleX: 1 - .85 * open, skewY: -.14 * open);
    }, dx: shake);

    art.around(125, 0, () => art.garland(58, 192, 14, 14, loops: 2, flowers: 6),
        turn: math.sin(t * 1.6) * .012);

    void bubble(double x, double y, double from) {
      final k =
          part(t, from, from + .2, Curves.easeOutBack) - part(t, 1.05, 1.25);
      if (k <= 0) return;
      art.around(x, y, () {
        art
          ..rect(x - 34, y - 15, 68, 30,
              dark ? SceneColors.night : AppColors.white,
              r: 15)
          ..text(x, y, 'ढक ढक', 15,
              dark ? AppColors.marigold : AppColors.pineDeep);
      }, scale: k);
    }

    bubble(34, 86, .15);
    bubble(216, 116, .6);
  }

  static void _leaf(SceneArt art, double x, bool rightSide) {
    art.rect(x, 34, 55, 190, SceneColors.wood);
    for (final y in const [44.0, 104.0, 164.0]) {
      art
        ..rect(x + 8, y, 39, 50, SceneColors.bark, r: 3)
        ..rect(x + 11, y + 3, 33, 44, const Color(0xFFAA7A50), r: 2)
        ..ring(x + 27.5, y + 25, 9, 2, SceneColors.bark);
    }
    art.ring(rightSide ? x + 5 : x + 50, 129, 4.4, 2.6, AppColors.marigold);
  }

  static void _rider(SceneArt art) {
    art
      ..fill('M84 226Q82 150 125 148Q168 150 166 226Z', AppColors.pine)
      ..line('M125 150V226', AppColors.pineDeep, 2)
      ..rect(115, 136, 20, 18, const Color(0xFFB57F58), r: 7)
      ..circle(125, 118, 25, SceneColors.skin)
      ..fill(
          'M97 117Q96 82 125 81Q154 82 153 117Q145 106 125 106Q105 106 97 117Z',
          AppColors.marigold)
      ..rect(119, 81, 12, 25, SceneColors.cream)
      ..circle(116, 120, 2.6, SceneColors.bark)
      ..circle(134, 120, 2.6, SceneColors.bark)
      ..line('M116 128Q125 136 134 128', SceneColors.bark, 2)
      ..line('M108 184Q125 166 142 184', SceneColors.steelDark, 4);
    for (var i = 0; i < 3; i++) {
      art
        ..rect(103, 184 + i * 15, 44, 14,
            i.isOdd ? SceneColors.steel : const Color(0xFFE1E6E3),
            r: 4)
        ..rect(103, 195 + i * 15, 44, 3, SceneColors.steelDark);
    }
    art
      ..circle(100, 206, 8, SceneColors.skin)
      ..circle(150, 206, 8, SceneColors.skin);
  }
}
