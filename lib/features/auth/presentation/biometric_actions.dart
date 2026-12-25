import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/s.dart';
import '../../../core/router/route_names.dart';
import '../../../core/security/biometric_auth.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_prompt_dialog.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../application/auth_provider.dart';
import '../application/biometric_login.dart';
import '../domain/models/user_model.dart';

String biometricName(BuildContext context, BiometricKind kind) {
  final a = context.s.auth;
  if (kind == BiometricKind.fingerprint) return a.bioFingerprint;
  return defaultTargetPlatform == TargetPlatform.iOS
      ? a.bioFaceId
      : a.bioFaceUnlock;
}

IconData biometricIcon(BiometricKind kind) => kind == BiometricKind.fingerprint
    ? Icons.fingerprint_rounded
    : Icons.face_outlined;

BiometricPrompt biometricPrompt(BuildContext context, String reason) =>
    BiometricPrompt(
      reason: reason,
      title: 'Khaja Attariya',
      cancelLabel: context.s.common.cancel,
    );

/// Shows feedback for a failed check; true only when the check passed.
bool reportBiometricResult(
    BuildContext context, BiometricResult result, BiometricKind kind) {
  final a = context.s.auth;
  switch (result) {
    case BiometricResult.passed:
      return true;
    case BiometricResult.lockedOut:
      AppSnackbar.warning(context, a.bioLockedOut);
    case BiometricResult.unavailable:
      AppSnackbar.warning(
          context, a.bioNoneSetUp(biometricName(context, kind)));
    case BiometricResult.invalidated:
      AppSnackbar.warning(context, a.bioStale(biometricName(context, kind)));
    case BiometricResult.cancelled:
      break;
  }
  return false;
}

/// Asks for the fingerprint / face before money or account actions when the
/// signed-in user turned biometric login on. Otherwise returns true at once.
Future<bool> confirmIdentity(BuildContext context, WidgetRef ref) async {
  final userId = ref.read(authStateProvider).valueOrNull?.id;
  final notifier = ref.read(biometricLoginProvider.notifier);
  final BiometricResult result;
  try {
    result = await notifier.confirm(
        userId, biometricPrompt(context, context.s.auth.bioConfirmReason));
  } catch (_) {
    return true;
  }
  if (result == BiometricResult.passed) return true;
  if (result == BiometricResult.lockedOut && context.mounted) {
    AppSnackbar.warning(context, context.s.auth.bioLockedOut);
  }
  return false;
}

/// Right after a password login: offer biometric login once per account.
Future<void> offerBiometricLogin(BuildContext context, WidgetRef ref,
    UserModel user, String password) async {
  final notifier = ref.read(biometricLoginProvider.notifier);
  try {
    await notifier.keepOnlyUser(user.id);
    if (!await notifier.shouldOffer(user.id)) return;
  } catch (_) {
    return;
  }
  final kind = ref.read(biometricLoginProvider).valueOrNull?.kind;
  if (kind == null || !context.mounted) return;
  final a = context.s.auth;
  final name = biometricName(context, kind);
  final yes = await AppDialog.confirm(
    context,
    title: a.bioOfferTitle(name),
    message: a.bioOfferBody(name),
    confirmLabel: a.bioTurnOn,
    cancelLabel: a.bioNotNow,
    icon: biometricIcon(kind),
  );
  if (!context.mounted) return;
  if (!yes) {
    await notifier.declineOffer(user.id).catchError((_) {});
    return;
  }
  try {
    final result = await notifier.enable(
      userId: user.id,
      email: user.email,
      password: password,
      prompt: biometricPrompt(context, a.bioEnableReason(name)),
    );
    if (!context.mounted) return;
    if (reportBiometricResult(context, result, kind)) {
      AppSnackbar.success(context, a.bioEnabled(name));
    }
  } catch (e) {
    if (context.mounted) AppSnackbar.error(context, e);
  }
}

/// Account → Security: turns biometric login on (password once) or off.
Future<void> toggleBiometricLogin(
    BuildContext context, WidgetRef ref, UserModel user) async {
  final state = ref.read(biometricLoginProvider).valueOrNull;
  final kind = state?.kind;
  if (state == null || kind == null) return;
  final notifier = ref.read(biometricLoginProvider.notifier);
  final a = context.s.auth;
  final name = biometricName(context, kind);

  if (state.enabledFor(user.id)) {
    final off = await AppDialog.confirm(
      context,
      title: a.bioTurnOffTitle(name),
      message: a.bioTurnOffBody,
      confirmLabel: a.bioTurnOff,
      destructive: true,
      icon: biometricIcon(kind),
    );
    if (!off || !context.mounted) return;
    await notifier.disable();
    if (context.mounted) AppSnackbar.info(context, a.bioDisabled(name));
    return;
  }

  final password = await showAppPromptDialog(
    context,
    title: a.bioPasswordTitle,
    message: a.bioPasswordBody(name),
    label: context.s.common.fieldPassword,
    confirmLabel: a.bioTurnOn,
    validator: context.validators.loginPassword,
    password: true,
    icon: biometricIcon(kind),
  );
  if (password == null || !context.mounted) return;
  try {
    final result = await notifier.enable(
      userId: user.id,
      email: user.email,
      password: password,
      prompt: biometricPrompt(context, a.bioEnableReason(name)),
    );
    if (!context.mounted) return;
    if (reportBiometricResult(context, result, kind)) {
      AppSnackbar.success(context, a.bioEnabled(name));
    }
  } catch (e) {
    if (context.mounted) AppSnackbar.error(context, e);
  }
}

Future<void> showBiometricSheet(BuildContext context, UserModel user) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _BiometricSheet(user),
    );

class _BiometricSheet extends ConsumerStatefulWidget {
  const _BiometricSheet(this.user);

  final UserModel user;

  @override
  ConsumerState<_BiometricSheet> createState() => _BiometricSheetState();
}

class _BiometricSheetState extends ConsumerState<_BiometricSheet> {
  bool _busy = false;

  Future<void> _toggle() async {
    setState(() => _busy = true);
    await toggleBiometricLogin(context, ref, widget.user);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(biometricLoginProvider).valueOrNull;
    final kind = state?.kind;
    if (state == null || kind == null) return const SizedBox.shrink();
    final a = context.s.auth;
    final p = context.palette;
    final name = biometricName(context, kind);
    final on = state.enabledFor(widget.user.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(a.bioTile(name), style: context.text.h2),
          const SizedBox(height: AppSpacing.sm),
          Text(a.bioSheetBody(name), style: context.text.body),
          const SizedBox(height: AppSpacing.lg),
          Material(
            color: on ? p.brandSoft : p.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              side: BorderSide(color: on ? p.brand : p.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile.adaptive(
              value: on,
              onChanged: _busy ? null : (_) => _toggle(),
              secondary: Icon(biometricIcon(kind),
                  color: on ? p.onBrandSoft : p.textSecondary),
              title: Text(a.bioSwitch(name),
                  style: context.text.label
                      .copyWith(color: on ? p.onBrandSoft : p.textPrimary)),
              subtitle:
                  Text(on ? a.bioOn : a.bioOff, style: context.text.caption),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, size: 16, color: p.textHint),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                  child: Text(a.bioSheetNote, style: context.text.caption)),
            ],
          ),
        ],
      ),
    );
  }
}

void listenForBiometricOffer(WidgetRef ref, GoRouter router) {
  ref.listen(pendingBiometricOfferProvider, (_, offer) {
    if (offer == null) return;
    ref.read(pendingBiometricOfferProvider.notifier).state = null;
    _offerWhenHomeIsOpen(ref, router, offer);
  });
}

Future<void> _offerWhenHomeIsOpen(
    WidgetRef ref, GoRouter router, PendingBiometricOffer offer) async {
  for (var i = 0; i < 30; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (path != RouteNames.login && path != RouteNames.splash) break;
  }
  final context = router.routerDelegate.navigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  await offerBiometricLogin(context, ref, offer.user, offer.password);
}
