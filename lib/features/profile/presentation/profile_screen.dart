import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/s.dart';
import '../../../core/router/navigation_extensions.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/providers/app_version_provider.dart';
import '../../../shared/widgets/account_row.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../../auth/application/auth_provider.dart';
import '../../auth/application/biometric_login.dart';
import '../../auth/presentation/biometric_actions.dart';
import '../../auth/domain/models/user_model.dart';
import '../../home/presentation/widgets/customer_scaffold.dart';
import '../../notifications/application/notification_provider.dart';
import 'widgets/about_sheet.dart';
import 'widgets/edit_profile_sheet.dart';
import 'widgets/preference_rows.dart';
import 'widgets/profile_header.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final a = context.s.account;
    final userAsync = ref.watch(authStateProvider);
    final user = userAsync.valueOrNull;
    final body = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: CustomerScaffold.listWidth),
        child: user != null
            ? _page(context, user)
            : userAsync.hasError
                ? AppErrorState(
                    error: userAsync.error,
                    onRetry: () => ref.invalidate(authStateProvider))
                : const AppShimmerCardList(count: 5, itemHeight: 48),
      ),
    );
    if (user != null && !user.isCustomer) {
      return Scaffold(
        appBar: AppTopBar(title: a.accountTitle, large: true),
        body: body,
      );
    }
    return CustomerScaffold(
        tab: CustomerTab.account, title: a.accountTitle, body: body);
  }

  Widget _page(BuildContext context, UserModel user) {
    final a = context.s.account;
    final c = context.s.common;
    final auth = context.s.auth;
    final p = context.palette;
    final unread = ref.watch(unreadCountProvider(user.id)).valueOrNull ?? 0;
    final bio = ref.watch(biometricLoginProvider).valueOrNull;
    final version = ref.watch(appVersionProvider).valueOrNull;

    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xl),
      children: [
        ProfileHeader(
            user: user, onEdit: () => showEditProfileSheet(context, user)),
        if (user.isCustomer) ...[
          AccountRow(
              title: a.savedAddresses,
              onTap: () => context.pushOnce(RouteNames.addressBook)),
          AccountRow(
              title: a.savedRestaurants,
              onTap: () => context.pushOnce(RouteNames.favorites)),
        ] else
          AccountRow(
              title: a.backToDashboard,
              onTap: () => context.go(user.userRole.homeRoute)),
        AccountRow(
            title: a.notifications,
            badgeCount: unread,
            onTap: () => context.pushOnce(RouteNames.notifications)),
        AccountRow(
            title: a.help, onTap: () => context.pushOnce(RouteNames.support)),
        AccountRow(
            title: a.termsAndPrivacy,
            onTap: () => context.pushOnce('${RouteNames.legal}/terms')),
        if (bio != null && bio.supported)
          AccountRow(
              title: auth.bioTile(biometricName(context, bio.kind!)),
              value: bio.enabledFor(user.id) ? auth.bioOn : auth.bioOff,
              onTap: () => showBiometricSheet(context, user)),
        PreferenceRows(onLoggedOut: () => context.go(RouteNames.home)),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: AppSpacing.sm),
            child: TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: p.textSecondary,
                  textStyle: context.text.caption),
              onPressed: () => showAboutSheet(context),
              child: Text([
                c.appName,
                if (version != null) a.version(version),
              ].join(' · ')),
            ),
          ),
        ),
      ],
    );
  }
}
