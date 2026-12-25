import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../../../../shared/widgets/account_row.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/segmented_switch.dart';
import '../../../auth/presentation/sign_out.dart';

/// Language, light or dark, and log out: the last rows of every account page.
class PreferenceRows extends ConsumerStatefulWidget {
  const PreferenceRows({super.key, this.logoutMessage, this.onLoggedOut});

  /// What logging out means for this person.
  final String? logoutMessage;
  final VoidCallback? onLoggedOut;

  @override
  ConsumerState<PreferenceRows> createState() => _PreferenceRowsState();
}

class _PreferenceRowsState extends ConsumerState<PreferenceRows> {
  bool _signingOut = false;

  Future<void> _logout() async {
    if (_signingOut) return;
    final a = context.s.account;
    final ok = await AppDialog.confirm(
      context,
      title: a.logoutTitle,
      message: widget.logoutMessage ?? a.logoutMessage,
      confirmLabel: context.s.common.logout,
      destructive: true,
      icon: Icons.logout_rounded,
    );
    if (!ok || !mounted) return;
    setState(() => _signingOut = true);
    final signedOut = await signOutOrReport(context, ref);
    if (!mounted) return;
    if (!signedOut) return setState(() => _signingOut = false);
    widget.onLoggedOut?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.s.common;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountRow(
          title: c.language,
          trailing: SegmentedSwitch<AppLanguage>(
            options: {for (final l in AppLanguage.values) l: l.nativeName},
            value: ref.watch(languageNotifierProvider),
            onChanged: ref.read(languageNotifierProvider.notifier).setLanguage,
          ),
        ),
        AccountRow(
          title: c.theme,
          trailing: SegmentedSwitch<AppThemeMode>(
            options: {
              AppThemeMode.light: c.themeLight,
              AppThemeMode.dark: c.themeDark,
              AppThemeMode.system: c.themeSystem,
            },
            value: ref.watch(themeNotifierProvider),
            onChanged: ref.read(themeNotifierProvider.notifier).setTheme,
          ),
        ),
        Divider(height: 1, color: context.palette.border),
        InkWell(
          onTap: _signingOut ? null : _logout,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal),
            child: Text(_signingOut ? '${c.logout}…' : c.logout,
                style: context.text.h3),
          ),
        ),
      ],
    );
  }
}
