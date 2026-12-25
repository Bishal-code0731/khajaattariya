import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/s.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/work_scaffold.dart';
import '../../auth/application/auth_provider.dart';
import '../../auth/domain/models/user_model.dart';
import '../../orders/application/order_provider.dart';
import '../../orders/domain/models/order_model.dart';
import '../../rider/application/rider_cash_providers.dart';
import '../../rider/application/rider_provider.dart';
import '../../tracking/application/tracking_provider.dart';
import 'vehicle_page.dart';
import 'widgets/deliver_step.dart';
import 'widgets/delivery_help_sheet.dart';
import 'widgets/money_tab.dart';
import 'widgets/online_switch.dart';
import 'widgets/pick_up_step.dart';
import 'widgets/rider_account_tab.dart';
import 'widgets/rider_actions.dart';
import 'widgets/waiting_tab.dart';

/// Rider home: the delivery, the money and the account.
class RiderDashboardScreen extends ConsumerStatefulWidget {
  const RiderDashboardScreen({super.key});

  @override
  ConsumerState<RiderDashboardScreen> createState() =>
      _RiderDashboardScreenState();
}

class _RiderDashboardScreenState extends ConsumerState<RiderDashboardScreen> {
  int _tab = 0;
  String? _statusLoadedFor;
  bool _statusKnown = false;
  bool _givingBack = false;

  Future<void> _loadStatus(String riderId) async {
    await ref.read(riderOnlineNotifierProvider.notifier).loadStatus(riderId);
    if (mounted) setState(() => _statusKnown = true);
  }

  Future<void> _toggleOnline(String riderId) async {
    final r = context.s.rider;
    final wasOnline =
        ref.read(riderOnlineNotifierProvider).valueOrNull ?? false;
    final error =
        await ref.read(riderOnlineNotifierProvider.notifier).toggle(riderId);
    if (!mounted) return;
    if (error != null) {
      AppSnackbar.error(context, error);
    } else {
      AppSnackbar.info(context, wasOnline ? r.wentOffline : r.wentOnline);
    }
  }

  Future<void> _refresh(String riderId) async {
    ref
      ..invalidate(riderProfileProvider(riderId))
      ..invalidate(riderCashBalanceProvider(riderId))
      ..invalidate(riderActiveOrderProvider(riderId))
      ..invalidate(availableOrdersProvider);
    await _loadStatus(riderId);
  }

  void _openVehicle(UserModel user) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => VehiclePage(riderId: user.id, phone: user.phone)));

  Future<void> _help(OrderModel order, String riderId) async {
    final giveBack = await showDeliveryHelp(
      context,
      order: order,
      riderId: riderId,
      onToggleOnline: () => _toggleOnline(riderId),
    );
    if (!giveBack || !mounted) return;
    final actions = RiderActions(context, ref, riderId);
    if (!await actions.confirmGiveBack() || !mounted) return;
    setState(() => _givingBack = true);
    await actions.giveBack(order);
    if (mounted) setState(() => _givingBack = false);
  }

  /// Shares the location only while there is a delivery, and reads the money
  /// again whenever one ends.
  void _followDelivery(String riderId, AsyncValue<OrderModel?>? before,
      AsyncValue<OrderModel?> now) {
    final order = now.valueOrNull;
    final broadcaster = ref.read(riderLocationBroadcasterProvider.notifier);
    if (order != null &&
        (order.status == OrderStatus.assigned ||
            order.status == OrderStatus.pickedUp)) {
      broadcaster.start(orderId: order.id, riderId: riderId);
    } else if (!now.isLoading) {
      broadcaster.stop();
    }
    final last = before?.valueOrNull;
    if (last != null && now.hasValue && order?.id != last.id) {
      refreshRiderMoney(ref, riderId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.s.rider;
    ref.listen(authStateProvider, (_, next) {
      // A signed-out rider must not keep sending where they are.
      if (next.hasValue && next.value == null) {
        ref.read(riderLocationBroadcasterProvider.notifier).stop();
      }
    });
    final auth = ref.watch(authStateProvider);
    final user = auth.valueOrNull;
    if (user == null) {
      if (auth.isLoading) return const Scaffold(body: AppLoader.fullscreen());
      return Scaffold(
        appBar: AppTopBar(
            showLanguageToggle: true, title: r.dashboardTitle, showBack: false),
        body: AppEmptyState(
          icon: Icons.lock_outline_rounded,
          title: r.loginRequiredTitle,
          subtitle: r.loginRequiredBody,
          action: AppButton(
            label: context.s.common.login,
            expand: false,
            onPressed: () => context.go(RouteNames.login),
          ),
        ),
      );
    }

    if (_statusLoadedFor != user.id) {
      _statusLoadedFor = user.id;
      _statusKnown = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadStatus(user.id));
    }
    ref.listen(riderActiveOrderProvider(user.id),
        (before, now) => _followDelivery(user.id, before, now));

    final activeAsync = ref.watch(riderActiveOrderProvider(user.id));
    final active = activeAsync.valueOrNull;
    final riderAsync = ref.watch(riderProfileProvider(user.id));
    final onlineState = ref.watch(riderOnlineNotifierProvider);
    final isOnline = onlineState.valueOrNull ?? false;
    final ready = _statusKnown && activeAsync.hasValue && riderAsync.hasValue;
    final failure = [activeAsync, riderAsync]
        .where((a) => a.hasError && !a.hasValue && !a.isLoading)
        .firstOrNull;

    final (title, action, body) = switch (_tab) {
      1 => (r.tabMoney, null, MoneyTab(riderId: user.id)),
      2 => (
          context.s.account.accountTitle,
          null,
          RiderAccountTab(user: user, onOpenVehicle: () => _openVehicle(user))
        ),
      _ when active != null => (
          active.status == OrderStatus.pickedUp
              ? r.deliverTitle
              : r.pickUpTitle,
          _HelpButton(
              isBusy: _givingBack, onPressed: () => _help(active, user.id)),
          _step(active, user.id)
        ),
      _ when !ready => (
          r.tabDeliver,
          null,
          failure != null
              ? AppErrorState(
                  error: failure.error, onRetry: () => _refresh(user.id))
              : const Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenHorizontal),
                  child: RiderSkeleton(heights: [120, 220]))
        ),
      _ => (
          isOnline ? r.onlineTitle : r.offlineTitle,
          OnlineSwitch(
            isOnline: isOnline,
            isBusy: onlineState.isLoading,
            canGoOnline: riderAsync.valueOrNull?.isApproved ?? false,
            onToggle: () => _toggleOnline(user.id),
          ),
          WaitingTab(
            riderId: user.id,
            rider: riderAsync.valueOrNull,
            isOnline: isOnline,
            isToggling: onlineState.isLoading,
            actions: RiderActions(context, ref, user.id),
            onToggleOnline: () => _toggleOnline(user.id),
            onOpenVehicle: () => _openVehicle(user),
            onRefresh: () => _refresh(user.id),
          )
        ),
    };

    return WorkScaffold(
      title: title,
      brand: context.s.common.appName,
      status: Responsive.isDesktop(context) && _statusKnown
          ? OnlineMark(isOnline: isOnline)
          : null,
      action: action,
      index: _tab,
      onTab: (i) => setState(() => _tab = i),
      tabs: [
        WorkTab(
            icon: Icons.delivery_dining_outlined,
            label: r.tabDeliver,
            count: active != null && _tab != 0 ? 1 : 0),
        WorkTab(icon: Icons.payments_outlined, label: r.tabMoney),
        WorkTab(
            icon: Icons.person_outline_rounded,
            label: context.s.account.accountTitle),
      ],
      body: body,
    );
  }

  Widget _step(OrderModel order, String riderId) {
    final actions = RiderActions(context, ref, riderId);
    Future<void> refresh() => _refresh(riderId);
    return order.status == OrderStatus.pickedUp
        ? DeliverStep(
            key: ValueKey('deliver-${order.id}'),
            order: order,
            riderId: riderId,
            actions: actions,
            onRefresh: refresh)
        : PickUpStep(
            key: ValueKey('pick-up-${order.id}'),
            order: order,
            riderId: riderId,
            actions: actions,
            onRefresh: refresh);
  }
}

class _HelpButton extends StatelessWidget {
  const _HelpButton({required this.isBusy, required this.onPressed});

  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
        style: TextButton.styleFrom(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            textStyle: context.text.labelLarge),
        onPressed: isBusy ? null : onPressed,
        child: Text(context.s.account.help),
      );
}
