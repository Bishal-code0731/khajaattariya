import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/motion/reduced_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'scene_art.dart';

/// Prints the bill out of a slot, then the stamp lands on it.
/// The bill takes its full space from the start, so nothing below it moves.
class BillPrinter extends StatefulWidget {
  const BillPrinter({super.key, required this.builder});

  /// [stamp] runs from 0 to 1 while the stamp comes down.
  final Widget Function(BuildContext context, Animation<double> stamp) builder;

  @override
  State<BillPrinter> createState() => _BillPrinterState();
}

class _BillPrinterState extends State<BillPrinter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300));
  late final Animation<Offset> _paper =
      Tween(begin: const Offset(0, -1), end: Offset.zero).animate(
          CurvedAnimation(
              parent: _play,
              curve: const Interval(0, .72, curve: Curves.easeOut)));
  late final Animation<double> _stamp =
      CurvedAnimation(parent: _play, curve: const Interval(.8, 1));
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
    _play.forward().whenComplete(() {
      if (mounted && !kIsWeb) {
        HapticFeedback.mediumImpact().catchError((_) {});
      }
    });
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, BillSlot.height / 2, 14, 0),
            child: ClipRect(
              child: SlideTransition(
                  position: _paper, child: widget.builder(context, _stamp)),
            ),
          ),
          const BillSlot(),
        ],
      );
}

/// The dark opening the paper comes out of.
class BillSlot extends StatelessWidget {
  const BillSlot({super.key});

  static const height = 18.0;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              bottom: height / 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.isDark
                      ? context.palette.border
                      : SceneColors.steelDark,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppSpacing.radiusSm)),
                ),
              ),
            ),
            const Positioned(
              left: 8,
              right: 8,
              top: height / 2 - 2,
              height: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: SceneColors.night,
                  borderRadius:
                      BorderRadius.all(Radius.circular(AppSpacing.xxs)),
                ),
              ),
            ),
          ],
        ),
      );
}

/// Paper with a torn lower edge.
class BillPaper extends StatelessWidget {
  const BillPaper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return CustomPaint(
      painter: _PaperPainter(p.surface, p.border),
      child: Padding(
        padding: const EdgeInsets.only(bottom: _PaperPainter.tooth),
        child: child,
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter(this.color, this.border);

  static const tooth = 7.0;

  final Color color;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final teeth = (size.width / 12).round().clamp(4, 200);
    final w = size.width / teeth;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - tooth);
    for (var i = teeth - 1; i >= 0; i--) {
      path
        ..lineTo((i + .5) * w, size.height)
        ..lineTo(i * w, size.height - tooth);
    }
    path.close();
    canvas
      ..drawPath(path, Paint()..color = color)
      ..drawPath(
          path,
          Paint()
            ..color = border
            ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_PaperPainter old) =>
      old.color != color || old.border != border;
}

/// A rubber stamp in English and Nepali that lands on the bill.
class BillStamp extends StatelessWidget {
  const BillStamp({
    super.key,
    required this.label,
    required this.labelNe,
    required this.animation,
  });

  final String label;
  final String labelNe;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final color = context.palette.brand;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Opacity(
          opacity: (t * 3).clamp(0.0, 1.0),
          child: Transform.rotate(
            angle: -.14 - .1 * (1 - t),
            child: Transform.scale(
                scale: 1 + 1.1 * (1 - Curves.easeIn.transform(t)),
                child: child),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 3),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.xxs),
          decoration: BoxDecoration(
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(AppSpacing.xs),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: context.text.h1
                      .copyWith(color: color, letterSpacing: 1.5, height: 1.1)),
              Text(labelNe,
                  style: context.text.overline
                      .copyWith(color: color, height: 1.2)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Half of the bill showing while the payment is still open.
class WaitingBill extends StatefulWidget {
  const WaitingBill({super.key, required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  State<WaitingBill> createState() => _WaitingBillState();
}

class _WaitingBillState extends State<WaitingBill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _nudge = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reducedMotion(context)) {
      _nudge.stop();
    } else if (!_nudge.isAnimating) {
      _nudge.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _nudge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, BillSlot.height / 2, 14, 0),
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _nudge,
              builder: (context, child) => Transform.translate(
                  offset: Offset(
                      0, -5 * Curves.easeInOut.transform(1 - _nudge.value)),
                  child: child),
              child: BillPaper(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg,
                      AppSpacing.xl, AppSpacing.lg, AppSpacing.lg),
                  child: Row(
                    children: [
                      Expanded(
                          child: Text(widget.label, style: text.titleMedium)),
                      Text(widget.amount,
                          style: context.text.priceLarge
                              .copyWith(color: context.palette.textPrimary)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const BillSlot(),
      ],
    );
  }
}
