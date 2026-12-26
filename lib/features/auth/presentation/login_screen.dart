import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/s.dart';
import '../../../core/router/navigation_extensions.dart';
import '../../../core/router/route_names.dart';
import '../../../core/security/biometric_auth.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../application/auth_provider.dart';
import '../application/biometric_login.dart';
import '../domain/auth_exceptions.dart';
import '../domain/models/user_model.dart';
import 'biometric_actions.dart';
import 'widgets/auth_footer_link.dart';
import 'widgets/shop_scaffold.dart';
import '../../../core/enums/user_role.dart';
import '../../../shared/scenes/shop_scene.dart';
import '../../../shared/widgets/busy_overlay.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final shutter = ShopShutter.of(context);
    final password = _passwordController.text;
    final email = _emailController.text.trim();
    final user =
        await _signIn((auth) => auth.signIn(email: email, password: password));
    if (user == null || !mounted) return;
    ref.read(pendingBiometricOfferProvider.notifier).state =
        PendingBiometricOffer(user, password);
    _openShop(shutter, user);
    _goOn(user);
  }

  void _goOn(UserModel user) {
    final next = afterLogin(user, GoRouterState.of(context).uri);
    final hasPageBelow = user.userRole == UserRole.customer && context.canPop();
    if (!hasPageBelow) return context.go(next ?? user.userRole.homeRoute);
    next == null ? context.pop() : context.pushReplacement(next);
  }

  Future<void> _loginWithBiometrics(BiometricKind kind) async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    final shutter = ShopShutter.of(context);
    final notifier = ref.read(biometricLoginProvider.notifier);
    final prompt = biometricPrompt(context, context.s.auth.bioLoginReason);
    setState(() => _isLoading = true);
    final BiometricResult result;
    final DeviceProof? proof;
    try {
      (result, proof) = await notifier.unlock(prompt);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppSnackbar.error(
        context,
        e is DeviceNotTrustedException
            ? context.s.auth.bioStale(biometricName(context, kind))
            : e,
      );
      return;
    }
    if (!mounted) return;
    if (proof == null) {
      setState(() => _isLoading = false);
      reportBiometricResult(context, result, kind);
      return;
    }
    final user =
        await _signIn((auth) => auth.signInWithDevice(proof!), biometric: kind);
    if (user == null || !mounted) return;
    _openShop(shutter, user);
    _goOn(user);
  }

  void _openShop(ShopShutter? shutter, UserModel user) {
    final a = context.s.auth;
    final name = user.fullName.trim().split(RegExp(r'\s+')).first;
    shutter?.play(
      opening: true,
      title: name.isEmpty ? a.shopWelcomeNoName : a.shopWelcome(name),
      note: user.userRole == UserRole.customer ? a.shopHungry : null,
    );
  }

  Future<UserModel?> _signIn(Future<void> Function(AuthNotifier auth) attempt,
      {BiometricKind? biometric}) async {
    setState(() => _isLoading = true);
    await attempt(ref.read(authNotifierProvider.notifier));
    if (!mounted) return null;

    final authState = ref.read(authNotifierProvider);
    final user = authState.valueOrNull;
    final error = authState.error;
    if (error is EmailNotVerifiedException) {
      setState(() => _isLoading = false);
      AppSnackbar.info(context, context.s.auth.verifyBeforeLogin);
      context.go(RouteNames.verifyEmail, extra: {'email': error.email});
      return null;
    }
    if (authState.hasError || user == null) {
      setState(() => _isLoading = false);
      final staleLogin = biometric != null &&
          (error is DeviceNotTrustedException ||
              error is AccountDisabledException);
      if (staleLogin) {
        await ref.read(biometricLoginProvider.notifier).disable();
        if (!mounted) return null;
      }
      AppSnackbar.error(
        context,
        error is AccountDisabledException
            ? context.s.common.errAccountDisabled
            : staleLogin
                ? context.s.auth.bioStale(biometricName(context, biometric))
                : (error ?? context.s.common.errGeneric),
      );
      return null;
    }
    return user;
  }

  @override
  Widget build(BuildContext context) =>
      BusyOverlay(busy: _isLoading, child: _buildBusyContent(context));

  Widget _buildBusyContent(BuildContext context) {
    ref.watch(authNotifierProvider);
    final bio = ref.watch(biometricLoginProvider).valueOrNull;
    final s = context.s;
    final v = context.validators;

    return ShopScaffold(
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(s.auth.loginTitle, style: context.text.h1),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: s.common.fieldEmail,
                hint: s.auth.emailHint,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.mail_outline_rounded,
                autofillHints: const [
                  AutofillHints.email,
                  AutofillHints.username
                ],
                validator: v.email,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: s.common.fieldPassword,
                hint: s.auth.loginPasswordHint,
                controller: _passwordController,
                isPassword: true,
                textInputAction: TextInputAction.done,
                prefixIcon: Icons.lock_outline_rounded,
                autofillHints: const [AutofillHints.password],
                showToggleTooltip: s.auth.showPassword,
                hideToggleTooltip: s.auth.hidePassword,
                validator: v.loginPassword,
                onSubmitted: (_) => _login(),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => context.push(RouteNames.forgotPassword),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child:
                      Text(s.auth.forgotPasswordLink, style: context.text.link),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: s.auth.loginButton,
                isLoading: _isLoading,
                onPressed: _login,
              ),
              if (bio != null && bio.canLogIn) ...[
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: s.auth.loginWith(biometricName(context, bio.kind!)),
                  leadingIcon: biometricIcon(bio.kind!),
                  variant: AppButtonVariant.outline,
                  onPressed:
                      _isLoading ? null : () => _loginWithBiometrics(bio.kind!),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  s.auth.bioSavedFor(bio.email!),
                  textAlign: TextAlign.center,
                  style: context.text.caption,
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              AuthFooterLink(
                prompt: s.auth.noAccount,
                action: s.auth.createAccountLink,
                onTap: () => context.push(RouteNames.signup),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
