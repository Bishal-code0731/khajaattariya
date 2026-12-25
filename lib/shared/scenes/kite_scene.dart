import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import 'moment_scene.dart';
import 'scene_art.dart';

/// No internet: the string snaps and the kite drifts away.
class KiteScene extends StatelessWidget {
  const KiteScene({super.key, this.height = 190});

  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: MomentScene(
          design: const Size(300, 190),
          seconds: 3.6,
          fill: true,
          paint: (art, t, area) => _paint(art, t, area, dark),
        ),
      ),
    );
  }

  static void _paint(SceneArt art, double t, Rect area, bool dark) {
    final sky = dark ? const Color(0xFF1C2A25) : SceneColors.mist;
    final far = dark ? const Color(0xFF26372F) : const Color(0xFFC9DACE);
    final near = dark ? const Color(0xFF2F463B) : SceneColors.sage;
    final cloud = AppColors.white.withValues(alpha: dark ? .08 : .75);
    final a = (area.left / 100).floor() * 100.0;

    art.canvas.drawRect(area, Paint()..color = sky);
    final drift = math.sin(t * .8) * 5;
    art
      ..rect(150 + drift, 34, 54, 14, cloud, r: 7)
      ..rect(162 + drift, 26, 28, 18, cloud, r: 9);
    for (var x = a; x < area.right; x += 100) {
      art.around(
          0, 0, () => art.fill('M0 200V150L34 112L62 138L100 150V200Z', far),
          dx: x);
    }
    art
      ..canvas.drawRect(Rect.fromLTRB(area.left, 166, area.right, area.bottom),
          Paint()..color = near)
      ..rect(24, 126, 74, 80, dark ? SceneColors.wood : SceneColors.sand)
      ..rect(18, 119, 86, 10, SceneColors.clay, r: 2)
      ..rect(38, 144, 16, 20, SceneColors.wood)
      ..rect(68, 144, 16, 20, SceneColors.wood)
      // The child on the roof.
      ..fill('M53 119V104Q53 95 61 95Q69 95 69 104V119Z', AppColors.pine)
      ..circle(61, 86, 8, SceneColors.skin)
      ..fill('M53 85Q53 77 61 77Q69 77 69 85Q61 81 53 85Z', SceneColors.bark)
      ..line('M65 101L76 90', SceneColors.skin, 4.4);

    final snap = part(t, 1.1, 1.5);
    final away = part(t, 1.2, 3.2, Curves.easeInOut);
    if (snap < 1) {
      art.around(76, 90, () {
        art.line(
            'M76 90Q120 90 178 86',
            (dark ? SceneColors.steel : SceneColors.bark)
                .withValues(alpha: .8 * (1 - snap)),
            1.3);
      }, turn: .9 * snap);
    }
    final sway = math.sin(t * 2.1);
    art.around(196, 74, () {
      art
        ..fill('M196 36L230 74L196 120L162 74Z', AppColors.pine)
        ..fill('M196 36L230 74H196Z', AppColors.marigold)
        ..fill('M196 120L162 74H196Z', AppColors.marigold)
        ..line('M196 36V120M162 74Q196 61 230 74', SceneColors.bark, 1.6)
        ..fill('M196 120l-6 11h12Z', AppColors.pine);
    },
        turn: .08 * sway + .6 * away,
        scale: 1 - .5 * away,
        dx: 60 * away,
        dy: 5 * sway - 34 * away);
  }
}
