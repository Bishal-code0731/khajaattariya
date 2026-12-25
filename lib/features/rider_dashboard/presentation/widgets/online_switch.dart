import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// The switch that starts and stops new deliveries.
class OnlineSwitch extends StatelessWidget {
  const OnlineSwitch({
    super.key,
    required this.isOnline,
    required this.isBusy,
    required this.canGoOnline,
    required this.onToggle,
  });

  final bool isOnline;
  final bool isBusy;

  /// False until the rider is approved (the server refuses otherwise).
  final bool canGoOnline;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final r = context.s.rider;
    return Semantics(
      label: isOnline ? r.onlineTitle : r.offlineTitle,
      child: SizedBox(
        width: 60,
        height: AppSpacing.minTouchTarget,
        child: isBusy
            ? const Center(
                child: SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.4)))
            : Switch(
                value: isOnline,
                onChanged: isOnline || canGoOnline ? (_) => onToggle() : null,
              ),
      ),
    );
  }
}

/// "Online" or "Offline" beside the app name on a wide screen.
class OnlineMark extends StatelessWidget {
  const OnlineMark({super.key, required this.isOnline});

  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final r = context.s.rider;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: isOnline ? p.brand : p.textHint),
        const SizedBox(width: AppSpacing.sm),
        Text(isOnline ? r.statusOnline : r.statusOffline,
            style: context.text.labelSecondary),
      ],
    );
  }
}
