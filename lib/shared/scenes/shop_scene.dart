import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/motion/reduced_motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'scene_art.dart';

/// The closed shop front: striped awning over a painted shutter.
class ShopFrontPainter extends CustomPainter {
  const ShopFrontPainter({required this.band, required this.dark});

  /// Height of the plain strip above the stripes (status bar and buttons).
  final double band;
  final bool dark;

  static const stripes = 34.0;

  static void shutter(Canvas canvas, Rect area, bool dark) {
    final base = dark ? const Color(0xFF123A2C) : AppColors.pine;
    canvas.drawRect(area, Paint()..color = base);
    final groove = Paint()
      ..color = AppColors.black.withValues(alpha: dark ? .22 : .13);
    for (var y = area.bottom - 26; y > area.top - 18; y -= 18) {
      canvas.drawRect(Rect.fromLTWH(area.left, y, area.width, 2.5), groove);
    }
    canvas.drawRect(
        Rect.fromLTRB(area.left, area.bottom - 14, area.right, area.bottom),
        Paint()..color = dark ? const Color(0xFF0B261D) : AppColors.pineDeep);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(area.center.dx, area.bottom - 20),
                width: 44,
                height: 9),
            const Radius.circular(4)),
        Paint()..color = AppColors.marigold);
  }

  static void awning(Canvas canvas, double width, double band, bool dark) {
    final count = math.max(7, (width / 42).round()) | 1;
    final w = width / count;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, band),
        Paint()..color = dark ? const Color(0xFF0B261D) : AppColors.pineDeep);
    for (var i = 0; i < count; i++) {
      final x = i * w;
      canvas.drawPath(
          Path()
            ..moveTo(x, band)
            ..lineTo(x + w, band)
            ..lineTo(x + w, band + stripes - 12)
            ..quadraticBezierTo(
                x + w / 2, band + stripes + 8, x, band + stripes - 12)
            ..close(),
          Paint()
            ..color = i.isEven
                ? (dark ? const Color(0xFFC98A24) : AppColors.marigold)
                : (dark ? const Color(0xFFD9D2C2) : SceneColors.cream));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    shutter(
        canvas, Rect.fromLTWH(0, band, size.width, size.height - band), dark);
    awning(canvas, size.width, band, dark);
  }

  @override
  bool shouldRepaint(ShopFrontPainter old) =>
      old.band != band || old.dark != dark;
}

/// Rolls the shop shutter over the whole app after logging in or out.
/// It is short, a tap ends it, and the next page is already loading behind it.
class ShopShutter {
  ShopShutter._(this._overlay);

  final OverlayState _overlay;

  /// Call this before the page changes. Null when less motion is asked for.
  static ShopShutter? of(BuildContext context) {
    if (reducedMotion(context)) return null;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    return overlay == null ? null : ShopShutter._(overlay);
  }

  void play({required bool opening, required String title, String? note}) {
    if (!_overlay.mounted) return;
    late final OverlayEntry entry;
    var removed = false;
    entry = OverlayEntry(
      builder: (_) => ShutterShow(
        opening: opening,
        title: title,
        note: note,
        onDone: () {
          if (removed) return;
          removed = true;
          entry.remove();
        },
      ),
    );
    _overlay.insert(entry);
  }
}

class ShutterShow extends StatefulWidget {
  const ShutterShow({
    super.key,
    required this.opening,
    required this.title,
    this.note,
    required this.onDone,
  });

  final bool opening;
  final String title;
  final String? note;
  final VoidCallback onDone;

  @override
  State<ShutterShow> createState() => _ShutterShowState();
}

class _ShutterShowState extends State<ShutterShow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.opening ? 1900 : 1500))
    ..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    final band = MediaQuery.paddingOf(context).top + 48;
    final onShutter = widget.opening ? AppColors.pineDeep : SceneColors.cream;
    final color = widget.opening && dark ? SceneColors.cream : onShutter;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onDone,
      child: AnimatedBuilder(
        animation: _play,
        builder: (context, child) {
          final t = _play.value * (widget.opening ? 1.9 : 1.5);
          final words = widget.opening ? part(t, .4, .75) : part(t, .45, .7);
          final end = widget.opening ? 1.9 : 1.5;
          return Opacity(
            opacity: 1 - part(t, end - .3, end, Curves.easeIn),
            child: CustomPaint(
              painter: _ShowPainter(
                  t: t, opening: widget.opening, band: band, dark: dark),
              child: Opacity(
                opacity: words,
                child: Transform.translate(
                    offset: Offset(0, 12 * (1 - words)), child: child),
              ),
            ),
          );
        },
        child: LayoutBuilder(
          builder: (context, box) => Padding(
            padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                band + ShopFrontPainter.stripes + box.maxHeight * .12,
                AppSpacing.xl,
                box.maxHeight * .45),
            child: Align(
              alignment: Alignment.topCenter,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Semantics(
                  liveRegion: true,
                  child: DefaultTextStyle(
                    style: context.text.bodyLarge.copyWith(color: color),
                    textAlign: TextAlign.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                              maxWidth: math.min(
                                  460, box.maxWidth - AppSpacing.xl * 2)),
                          child: Text(widget.title,
                              style: context.text.h1.copyWith(color: color)),
                        ),
                        if (widget.note != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(widget.note!),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShowPainter extends CustomPainter {
  const _ShowPainter(
      {required this.t,
      required this.opening,
      required this.band,
      required this.dark});

  final double t;
  final bool opening;
  final double band;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (opening) _kitchen(canvas, size);
    final h = size.height - band;
    final closed = opening
        ? 1 - part(t, 0, .8, Curves.easeInOutCubic)
        : part(t, 0, .6, Curves.easeOutCubic);
    if (closed > 0) {
      canvas
        ..save()
        ..clipRect(Rect.fromLTWH(0, band, size.width, h));
      ShopFrontPainter.shutter(canvas,
          Rect.fromLTWH(0, band - h * (1 - closed), size.width, h), dark);
      canvas.restore();
    }
    if (opening || closed > 0) {
      ShopFrontPainter.awning(canvas, size.width, band, dark);
    }
  }

  void _kitchen(Canvas canvas, Size size) {
    final wall = dark ? const Color(0xFF2B2A22) : const Color(0xFFFCEBC8);
    canvas.drawRect(Offset.zero & size, Paint()..color = wall);
    final k = math.min(size.width / 280, size.height / 580).clamp(.4, 1.6);
    // Drawn 280 wide and measured from the floor up, so it fits any screen.
    canvas
      ..save()
      ..translate(size.width / 2 - 140 * k, size.height - 580 * k)
      ..scale(k);
    final art = SceneArt(canvas);
    final side = size.width / k;
    const jars = [
      SceneColors.clay,
      AppColors.marigold,
      SceneColors.sage,
      SceneColors.tan
    ];
    for (var i = -6; i < 10; i++) {
      final x = 24.0 + i * 66;
      art
        ..rect(x, 268, 34, 38, jars[i % 4], r: 7)
        ..rect(x - 2, 261, 38, 9, SceneColors.bark, r: 3);
    }
    art
      ..rect(-side, 306, side * 3, 8, SceneColors.wood)
      ..rect(-side, 446, side * 3, 140,
          dark ? SceneColors.bark : const Color(0xFFB98658))
      ..rect(-side, 438, side * 3, 14, SceneColors.clay)
      ..fill('M34 384H128L120 438H42Z', SceneColors.steelDark)
      ..rect(28, 376, 106, 11, SceneColors.steel, r: 5)
      ..line(
          'M20 396q-8 14 14 14M142 396q8 14 -14 14', SceneColors.steelDark, 4.5)
      ..steam(81, 366, t, AppColors.white)
      ..oval(204, 434, 52, 8, SceneColors.steel)
      ..momo(178, 420)
      ..momo(230, 420)
      ..momo(204, 415, 1.12)
      ..steam(204, 390, t + .6, AppColors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShowPainter old) => old.t != t || old.dark != dark;
}
