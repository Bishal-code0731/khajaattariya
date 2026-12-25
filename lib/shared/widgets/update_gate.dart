import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/l10n/s.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/app_version.dart';
import '../../features/payments/application/payment_provider.dart';
import '../providers/app_version_provider.dart';
import 'app_button.dart';
import 'app_logo.dart';

class UpdateGate extends ConsumerWidget {
  const UpdateGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kIsWeb) return child;
    final current = ref.watch(appVersionProvider).valueOrNull;
    final settings = ref.watch(platformSettingsProvider).valueOrNull;
    final minimum = settings?['min_app_version'];
    if (current == null || !isUpdateRequired(current, minimum)) return child;
    final link = settings?['app_update_url']?.trim() ?? '';
    return UpdateRequiredScreen(
        current: current, required: minimum!, link: link.isEmpty ? null : link);
  }
}

class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen(
      {super.key, required this.current, required this.required, this.link});

  final String current;
  final String required;
  final String? link;

  @override
  Widget build(BuildContext context) {
    final c = context.s.common;
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AppLogoMark(size: 72)),
                  const SizedBox(height: AppSpacing.xl),
                  Text(c.updateTitle,
                      textAlign: TextAlign.center, style: context.text.h1),
                  const SizedBox(height: AppSpacing.md),
                  Text(c.updateBody,
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Text(c.updateVersions(current, required),
                      textAlign: TextAlign.center,
                      style: context.text.caption
                          .copyWith(color: p.textSecondary)),
                  const SizedBox(height: AppSpacing.xl),
                  if (link != null)
                    AppButton(
                      label: c.updateButton,
                      leadingIcon: Icons.system_update_rounded,
                      onPressed: () => launchUrl(Uri.parse(link!),
                          mode: LaunchMode.externalApplication),
                    )
                  else
                    Text(c.updateNoLink,
                        textAlign: TextAlign.center,
                        style: context.text.caption),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
