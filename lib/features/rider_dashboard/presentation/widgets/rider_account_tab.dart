import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/account_row.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../notifications/application/notification_provider.dart';
import '../../../payments/application/payment_provider.dart';
import '../../../profile/presentation/widgets/edit_profile_sheet.dart';
import '../../../profile/presentation/widgets/preference_rows.dart';
import '../../../profile/presentation/widgets/profile_header.dart';
import '../../../rider/application/rider_provider.dart';
import '../../../rider/application/rider_settings.dart';
import '../../../rider/domain/models/rider_model.dart';
import 'approval_banner.dart';
import 'office_help_sheet.dart';

/// Who the rider is, their vehicle, help and settings.
class RiderAccountTab extends ConsumerWidget {
  const RiderAccountTab(
      {super.key, required this.user, required this.onOpenVehicle});

  final UserModel user;
  final VoidCallback onOpenVehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.text;
    final a = context.s.account;
    final r = context.s.rider;
    final riderAsync = ref.watch(riderProfileProvider(user.id));
    final rider = riderAsync.valueOrNull;
    final office =
        RiderSettings.from(ref.watch(platformSettingsProvider).valueOrNull)
            .supportPhone;

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
              AppSpacing.sm, AppSpacing.screenHorizontal),
          child: Row(
            children: [
              ProfileAvatar(name: user.fullName, url: user.avatarUrl),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.fullName.isEmpty ? user.email : user.fullName,
                        style: text.h2),
                    if (rider != null)
                      Text(r.deliveriesCount(rider.totalDeliveries),
                          style: text.secondary),
                  ],
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(textStyle: text.labelLarge),
                onPressed: () => showEditProfileSheet(context, user),
                child: Text(a.edit),
              ),
            ],
          ),
        ),
        AccountRow(
          title: rider == null
              ? riderAsync.hasValue
                  ? r.notRegisteredTitle
                  : r.vehicleTitle
              : r.vehicleTypeLabel(rider.vehicleType),
          subtitle: rider == null
              ? riderAsync.hasError
                  ? r.profileLoadError
                  : null
              : _vehicleLine(context, rider),
          onTap: onOpenVehicle,
        ),
        AccountRow(
            title: a.notifications,
            badgeCount:
                ref.watch(unreadCountProvider(user.id)).valueOrNull ?? 0,
            onTap: () => context.pushOnce(RouteNames.notifications)),
        AccountRow(
            title: a.help,
            subtitle: office == null ? r.messageOffice : r.callOrMessage,
            onTap: () => office == null
                ? context.pushOnce(RouteNames.support)
                : showOfficeHelp(context, office)),
        AccountRow(
            title: a.termsAndPrivacy,
            onTap: () => context.pushOnce('${RouteNames.legal}/terms')),
        AccountRow(
            title: r.yourAccount,
            subtitle: r.yourAccountHint,
            onTap: () => context.pushOnce(RouteNames.profile)),
        PreferenceRows(logoutMessage: r.logoutConfirmBody),
      ],
    );
  }

  static String _vehicleLine(BuildContext context, RiderModel rider) {
    final r = context.s.rider;
    final number = rider.vehicleNumber?.trim() ?? '';
    return [
      if (number.isNotEmpty) number,
      switch (approvalStateOf(rider)) {
        RiderApprovalState.approved => r.approvedTitle,
        RiderApprovalState.rejected => r.approvalRejectedTitle,
        _ => r.approvalPendingTitle,
      },
    ].join(' · ');
  }
}
