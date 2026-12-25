import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/errors/user_message.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

enum _ToastKind { success, error, info, warning }

/// Short, friendly feedback after an action.
class AppSnackbar {
  AppSnackbar._();

  static void success(BuildContext context, String message) =>
      _show(context, message, _ToastKind.success);
  static void info(BuildContext context, String message) =>
      _show(context, message, _ToastKind.info);
  static void warning(BuildContext context, String message) =>
      _show(context, message, _ToastKind.warning);
  static void error(BuildContext context, Object? error) =>
      _show(context, userMessage(context, error), _ToastKind.error);

  /// Shows [message] with an undo button; completes true if the user tapped it.
  static Future<bool> undoable(
      BuildContext context, String message, String undoLabel) async {
    final controller =
        _show(context, message, _ToastKind.success, actionLabel: undoLabel);
    if (controller == null) return false;
    return await controller.closed == SnackBarClosedReason.action;
  }

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _show(
      BuildContext context, String message, _ToastKind kind,
      {String? actionLabel}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return null;
    final p = context.palette;
    final (Color accent, IconData icon) = switch (kind) {
      _ToastKind.success => (p.success, Icons.check_circle_rounded),
      _ToastKind.error => (p.error, Icons.error_rounded),
      _ToastKind.warning => (p.warning, Icons.warning_amber_rounded),
      _ToastKind.info => (p.info, Icons.info_rounded),
    };
    final duration = Duration(seconds: kind == _ToastKind.error ? 5 : 3);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      side: BorderSide(color: accent.withValues(alpha: 0.35)),
    );
    final content = Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: accent, width: 4)),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(message, style: context.text.body),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: () => messenger.hideCurrentSnackBar(
                  reason: SnackBarClosedReason.action),
              child: Text(actionLabel),
            ),
        ],
      ),
    );

    // A snack bar would lie behind an open sheet or dialog.
    final route = ModalRoute.of(context);
    if (route is PopupRoute && route.isCurrent) {
      _showOnTop(
        Overlay.of(context, rootOverlay: true),
        Material(
            color: p.surface,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: content),
        duration,
      );
      return null;
    }
    messenger.hideCurrentSnackBar();
    return messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.surface,
        elevation: 0,
        duration: duration,
        margin: const EdgeInsets.fromLTRB(
            AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        padding: EdgeInsets.zero,
        shape: shape,
        content: content,
      ),
    );
  }

  static OverlayEntry? _onTop;

  static void _showOnTop(OverlayState overlay, Widget card, Duration duration) {
    _onTop?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopToast(
        duration: duration,
        onDone: () {
          if (_onTop != entry) return;
          entry.remove();
          _onTop = null;
        },
        child: card,
      ),
    );
    _onTop = entry;
    overlay.insert(entry);
  }
}

class _TopToast extends StatefulWidget {
  const _TopToast(
      {required this.duration, required this.onDone, required this.child});

  final Duration duration;
  final VoidCallback onDone;
  final Widget child;

  @override
  State<_TopToast> createState() => _TopToastState();
}

class _TopToastState extends State<_TopToast> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, widget.onDone);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 560),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: widget.child,
          ),
        ),
      );
}
