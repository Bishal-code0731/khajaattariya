import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/s.dart';
import '../../core/network/connectivity_provider.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Says that the phone is offline, and for a moment that it is back.
class OfflineBanner extends ConsumerStatefulWidget {
  const OfflineBanner({super.key});

  @override
  ConsumerState<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<OfflineBanner> {
  Timer? _hide;
  bool _back = false;

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isOnlineProvider, (before, now) {
      _hide?.cancel();
      setState(() => _back = before == false && now);
      if (!_back) return;
      _hide = Timer(const Duration(milliseconds: 2500), () {
        if (mounted) setState(() => _back = false);
      });
    });
    final isOnline = ref.watch(isOnlineProvider);
    final p = context.palette;
    final c = context.s.common;
    final color = isOnline ? p.success : p.warning;
    return AnimatedSize(
      duration: AppMotion.normal,
      child: isOnline && !_back
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true,
              child: Container(
                width: double.infinity,
                color: isOnline ? p.successSoft : p.warningSoft,
                padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.sm, horizontal: AppSpacing.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                        size: 16, color: color),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(isOnline ? c.backOnline : c.offlineBanner,
                          style: context.text.overline
                              .copyWith(color: p.textPrimary)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
