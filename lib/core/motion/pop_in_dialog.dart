import 'package:flutter/material.dart';
import '../l10n/s.dart';
import 'reduced_motion.dart';

/// A dialog that swings up towards the viewer instead of just fading in.
Future<T?> showPopInDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  final reduced = reducedMotion(context);
  final themes = InheritedTheme.capture(
      from: context, to: Navigator.of(context, rootNavigator: true).context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: context.s.common.close,
    barrierColor: Theme.of(context).colorScheme.scrim,
    transitionDuration: Duration(milliseconds: reduced ? 100 : 320),
    pageBuilder: (context, _, __) =>
        SafeArea(child: themes.wrap(Builder(builder: builder))),
    transitionBuilder: (context, animation, _, child) {
      final fade =
          CurvedAnimation(parent: animation, curve: const Interval(0, 0.6));
      if (reduced) return FadeTransition(opacity: fade, child: child);
      final move = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic);
      return FadeTransition(
        opacity: fade,
        child: AnimatedBuilder(
          animation: move,
          child: child,
          builder: (_, child) {
            final k = 1 - move.value;
            return Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..translateByDouble(0, k * 60, 0, 1)
                ..rotateX(k * 0.5)
                ..scaleByDouble(1 - k * 0.08, 1 - k * 0.08, 1, 1),
              child: child,
            );
          },
        ),
      );
    },
  );
}
