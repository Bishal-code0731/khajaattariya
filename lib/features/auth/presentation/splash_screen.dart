import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/s.dart';
import '../../../core/motion/reduced_motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/scenes/diyo_scene.dart';
import '../../../shared/scenes/scene_art.dart';
import '../../../shared/widgets/app_logo.dart';
import 'widgets/loading_dots.dart';

/// Shown only while the app gets ready. It never adds waiting time.
/// `web/index.html` draws the same picture before it: change them together.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static final _since = Stopwatch()..start();

  static Duration get shownFor => _since.elapsed;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => _t.value = _seconds);
  final _t = ValueNotifier<double>(0);

  /// The splash is built twice while starting. The time is shared so that the
  /// flame doesn't jump.
  static double get _seconds => SplashScreen.shownFor.inMilliseconds / 1000;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reducedMotion(context)) {
      _ticker.stop();
      _t.value = 0;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    final s = context.s;
    final ink = dark ? SceneColors.cream : AppColors.pineDeep;
    final size = MediaQuery.sizeOf(context);
    final safe = MediaQuery.paddingOf(context);
    final top = safe.top + 60;
    final room = DiyoPainter.flameTop(size) - AppSpacing.md - top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: dark ? DiyoPainter.night : DiyoPainter.day,
        body: ValueListenableBuilder<double>(
          valueListenable: _t,
          builder: (context, t, words) => Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                      painter: DiyoPainter(t: t, dark: dark, top: safe.top)),
                ),
              ),
              Positioned(
                top: top,
                left: AppSpacing.xl,
                right: AppSpacing.xl,
                height: math.max(0, room),
                child: words!,
              ),
              Positioned(
                left: AppSpacing.xl,
                right: AppSpacing.xl,
                bottom: safe.bottom + AppSpacing.xl + AppSpacing.md,
                child: Column(
                  children: [
                    LoadingDots(
                      color: AppColors.marigold,
                      semanticLabel: s.auth.splashLoading,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(t > 8 ? s.auth.splashSlow : s.common.tagline,
                        textAlign: TextAlign.center,
                        style: context.text.bodyLarge
                            .copyWith(color: ink, letterSpacing: 0)),
                  ],
                ),
              ),
            ],
          ),
          // Gets smaller instead of touching the flame on a short screen.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: const Alignment(0, .15),
            child: Column(
              children: [
                const ExcludeSemantics(child: AppLogoMark(size: 72)),
                const SizedBox(height: AppSpacing.md),
                Text(s.common.appName,
                    style:
                        context.text.h1.copyWith(color: ink, letterSpacing: 0)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
