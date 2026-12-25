import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/language_toggle.dart';
import '../../../../shared/widgets/quantity_stepper.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../notifications/application/notification_provider.dart';
import 'deliver_to_button.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;

    return SliverAppBar(
      floating: true,
      snap: true,
      automaticallyImplyLeading: false,
      backgroundColor: p.background,
      surfaceTintColor: p.background,
      scrolledUnderElevation: 0,
      toolbarHeight: 22 + 44 * scale,
      titleSpacing: AppSpacing.screenHorizontal,
      title: DeliverToButton(userId: user?.id),
      actions: [
        if (user != null)
          _NotificationBell(userId: user!.id)
        else ...[
          const Center(child: LanguageToggle()),
          const SizedBox(width: AppSpacing.sm),
          Center(
            child: SoftPillButton(
              label: context.s.common.login,
              onPressed: () => context.pushOnce(RouteNames.login),
            ),
          ),
        ],
        const SizedBox(width: AppSpacing.md),
      ],
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(30 + 24 * scale),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
              AppSpacing.screenHorizontal, AppSpacing.xs),
          child: AppSearchField(
            hint: context.s.customer.searchHint,
            readOnly: true,
            onTap: () => context.pushOnce(RouteNames.search),
          ),
        ),
      ),
    );
  }
}

class _NotificationBell extends ConsumerWidget {
  const _NotificationBell({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.customer;
    final unread = ref.watch(unreadCountProvider(userId)).valueOrNull ?? 0;
    return IconButton(
      tooltip: unread > 0 ? s.notificationsUnread(unread) : s.notifications,
      onPressed: () => context.pushOnce(RouteNames.notifications),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}
