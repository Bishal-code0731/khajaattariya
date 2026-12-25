import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/l10n/s.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../widgets/app_button.dart';
import 'moment_scene.dart';
import 'scene_art.dart';

/// Shows [skeleton] while loading. When that is slow, chiya is poured, and
/// after a while the user gets a way out instead of waiting for ever.
class ChiyaLoader extends StatefulWidget {
  const ChiyaLoader({super.key, required this.skeleton, this.onRetry});

  final Widget skeleton;
  final VoidCallback? onRetry;

  static const showAfter = Duration(milliseconds: 1200);
  static const slowAfter = Duration(seconds: 10);

  @override
  State<ChiyaLoader> createState() => _ChiyaLoaderState();
}

class _ChiyaLoaderState extends State<ChiyaLoader> {
  Timer? _timer;
  bool _pouring = false;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer(ChiyaLoader.showAfter, () {
      if (mounted) setState(() => _pouring = true);
      _timer = Timer(ChiyaLoader.slowAfter - ChiyaLoader.showAfter, () {
        if (mounted) setState(() => _slow = true);
      });
    });
  }

  void _retry() {
    setState(() => _slow = false);
    _start();
    widget.onRetry?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: AppMotion.normal,
        child: _pouring ? _chiya(context) : widget.skeleton,
      );

  Widget _chiya(BuildContext context) {
    final c = context.s.common;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 180,
              height: 200,
              child: MomentScene(
                design: const Size(180, 200),
                seconds: 3.6,
                loop: true,
                paint: (art, t, _) => _paint(art, t, context.isDark),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              liveRegion: true,
              child: Column(
                children: [
                  Text(_slow ? c.chiyaSlowTitle : c.chiyaTitle,
                      textAlign: TextAlign.center, style: context.text.h2),
                  const SizedBox(height: AppSpacing.xs),
                  Text(_slow ? c.chiyaSlowBody : c.chiyaBody,
                      textAlign: TextAlign.center,
                      style: context.text.secondary),
                ],
              ),
            ),
            if (_slow && widget.onRetry != null) ...[
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: c.retry,
                leadingIcon: Icons.refresh_rounded,
                variant: AppButtonVariant.outline,
                expand: false,
                onPressed: _retry,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static void _paint(SceneArt art, double t, bool dark) {
    const tea = Color(0xFFC58A54), foam = Color(0xFFEACDA3);
    // Tilt, pour, rest, then the level sinks as if someone took a sip.
    final tilt = part(t, 0, .4) - part(t, 2.4, 2.8);
    final level = part(t, .55, 2.4, Curves.linear) - part(t, 3, 3.6);
    final glass = dark ? SceneColors.steelDark : SceneColors.steel;

    final stream = part(t, .4, .6), end = part(t, 2.35, 2.5);
    if (stream > end) {
      art.canvas
        ..save()
        ..clipRect(Rect.fromLTRB(0, 66 + 120 * end, 180, 66 + 124 * stream));
      art.line('M70 62C64 80 78 110 78 188', tea, 5);
      art.canvas.restore();
    }

    art.around(128, 46, () {
      art
        ..line('M104 26Q128 -12 152 26', SceneColors.bark, 6)
        ..fill('M97 58L70 40L77 33L101 43Z', SceneColors.steelDark)
        ..fill('M90 74Q88 26 128 24Q168 26 166 74Q128 84 90 74Z',
            SceneColors.steel)
        ..fill('M90 74Q128 84 166 74Q166 80 162 82Q128 91 94 82Q90 80 90 74Z',
            SceneColors.steelDark)
        ..circle(128, 19, 5, SceneColors.bark);
    }, turn: -.5 * tilt);

    const cup = 'M41 106L115 106L107 194L49 194Z';
    art.fill(cup, dark ? const Color(0x22FFFFFF) : const Color(0xCCFFFFFF));
    if (level > 0) {
      art.canvas
        ..save()
        ..clipPath(Path()
          ..addPolygon(const [
            Offset(41, 106),
            Offset(115, 106),
            Offset(107, 194),
            Offset(49, 194)
          ], true));
      final y = 194 - 76 * level;
      art
        ..rect(30, y, 100, 100, tea)
        ..rect(30, y, 100, 6, foam);
      for (var i = 0; i < 6; i++) {
        art.circle(46 + i * 12.5, y + 1 + (i.isOdd ? 1.5 : 0),
            2.6 + (i % 3) * .8, foam);
      }
      art.canvas.restore();
    }
    for (final x in const [-22.0, -11.0, 0.0, 11.0, 22.0]) {
      art.canvas.drawLine(
          Offset(78 + x, 112),
          Offset(78 + x * .8, 190),
          Paint()
            ..color = const Color(0x55FFFFFF)
            ..strokeWidth = 2);
    }
    art.line(cup, glass, 2.6);
    if (level > .5) {
      art.steam(78, 98, t * 2.4 / 1.8,
          dark ? SceneColors.steel : SceneColors.tan, (level - .5) * 2);
    }
  }
}
