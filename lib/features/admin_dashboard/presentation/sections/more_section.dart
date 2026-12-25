import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/account_row.dart';
import '../../../auth/application/auth_provider.dart';
import '../../../notifications/application/notification_provider.dart';
import '../../../payments/application/payment_provider.dart';
import '../../../profile/presentation/widgets/edit_profile_sheet.dart';
import '../../../profile/presentation/widgets/preference_rows.dart';
import '../../../profile/presentation/widgets/profile_header.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_place.dart';

/// The rest of the admin pages, each with a short word on how it stands.
class MoreSection extends ConsumerWidget {
  const MoreSection({super.key, required this.onOpen});

  final ValueChanged<AdminPlace> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    final tickets = ref.watch(adminOverviewProvider).valueOrNull?.openTickets;
    final now = DateTime.now();
    final running = ref
        .watch(adminCouponsProvider)
        .valueOrNull
        ?.where((c) => c.stateAt(now) == CouponState.live)
        .length;
    final settings = ref.watch(platformSettingsProvider).valueOrNull;
    final last = ref.watch(adminAuditProvider).valueOrNull?.firstOrNull;

    Widget row(AdminPlace place, [String? subtitle, int count = 0]) =>
        AccountRow(
          title: place.label(s),
          subtitle: subtitle,
          badgeCount: count,
          waiting: true,
          onTap: () => onOpen(place),
        );

    return RefreshIndicator(
      onRefresh: () {
        ref
          ..invalidate(adminCouponsProvider)
          ..invalidate(platformSettingsProvider)
          ..invalidate(adminAuditProvider);
        return ref.refresh(adminOverviewProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xl),
        children: [
          row(
              AdminPlace.help,
              tickets == null || tickets == 0
                  ? null
                  : s.waitingForAnswer(tickets),
              tickets ?? 0),
          row(AdminPlace.coupons,
              running == null ? null : s.couponsRunning(running)),
          row(AdminPlace.fees,
              settings == null ? null : _payments(context, settings)),
          row(AdminPlace.version),
          row(
              AdminPlace.audit,
              last == null
                  ? null
                  : s.lastChange(last.actorName ?? s.system, last.action)),
          AccountRow(
              title: s.navAccount,
              onTap: () => context.pushOnce(RouteNames.profile)),
          PreferenceRows(onLoggedOut: () => context.go(RouteNames.home)),
        ],
      ),
    );
  }

  /// "Cash and Khalti on. Delivery Rs 30"
  String _payments(BuildContext context, Map<String, String> settings) {
    final s = context.s.admin;
    bool on(String key) => (settings[key] ?? 'true').toLowerCase() == 'true';
    final fee = double.tryParse(settings['default_delivery_fee'] ?? '');
    return [
      s.methodsOn([
        if (on('cash_enabled')) s.navCash,
        if (on('khalti_enabled')) s.setKhalti,
        if (on('esewa_enabled')) s.setEsewa,
      ]),
      if (fee != null) s.deliveryFeeOf(AppFormat.money(context, fee)),
    ].join('. ');
  }
}

/// The admin's own account, beside the side menu of a wide screen.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.s.account;
    final user = ref.watch(authStateProvider).valueOrNull;
    final unread = user == null
        ? 0
        : ref.watch(unreadCountProvider(user.id)).valueOrNull ?? 0;
    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xl),
      children: [
        if (user != null)
          ProfileHeader(
              user: user, onEdit: () => showEditProfileSheet(context, user)),
        AccountRow(
            title: a.notifications,
            badgeCount: unread,
            onTap: () => context.pushOnce(RouteNames.notifications)),
        AccountRow(
            title: context.s.admin.allAccountSettings,
            onTap: () => context.pushOnce(RouteNames.profile)),
        PreferenceRows(onLoggedOut: () => context.go(RouteNames.home)),
      ],
    );
  }
}
