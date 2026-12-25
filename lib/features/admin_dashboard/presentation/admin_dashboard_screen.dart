import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/router/navigation_extensions.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/count_badge.dart';
import '../../../shared/widgets/glass_bottom_nav.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../../shared/widgets/text_tabs.dart';
import '../../../shared/widgets/work_scaffold.dart';
import '../../auth/application/auth_provider.dart';
import '../../notifications/application/notification_provider.dart';
import '../../payments/application/payment_provider.dart';
import '../../payouts/application/payouts_providers.dart';
import '../../rider/application/rider_provider.dart';
import '../../support/application/support_provider.dart';
import '../application/admin_queries.dart';
import '../domain/admin_models.dart';
import 'sections/audit_section.dart';
import 'sections/cash_section.dart';
import 'sections/coupons_section.dart';
import 'sections/more_section.dart';
import 'sections/orders_section.dart';
import 'sections/payouts_section.dart';
import 'sections/refunds_section.dart';
import 'sections/restaurants_section.dart';
import 'sections/riders_section.dart';
import 'sections/settings_section.dart';
import 'sections/support_section.dart';
import 'sections/today_section.dart';
import 'sections/users_section.dart';
import 'widgets/admin_place.dart';
import '../../../shared/widgets/fitted_text.dart';

const _listWidth = WorkScaffold.pageWidth;

/// What each page shows, for the refresh button.
List<ProviderOrFamily> _sources(AdminPlace place) => switch (place) {
      AdminPlace.today => [adminOrdersProvider, adminRefundsProvider],
      AdminPlace.orders => [adminOrdersProvider],
      AdminPlace.refunds => [adminRefundsProvider],
      AdminPlace.cash => [adminSettlementsProvider, adminRiderCashProvider],
      AdminPlace.payouts => [
          unsettledRestaurantsProvider,
          unpaidRidersProvider,
          restaurantPayoutsProvider,
        ],
      AdminPlace.restaurants => [adminRestaurantsProvider],
      AdminPlace.riders => [allRidersProvider, adminRiderCashProvider],
      AdminPlace.everyone => [adminUsersProvider, adminUserCountsProvider],
      AdminPlace.help => [allTicketsProvider],
      AdminPlace.coupons => [adminCouponsProvider],
      AdminPlace.fees || AdminPlace.version => [platformSettingsProvider],
      AdminPlace.audit => [adminAuditProvider],
      AdminPlace.account => [authStateProvider],
    };

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  AdminPlace _place = AdminPlace.today;
  final _orderSearch = TextEditingController();
  bool _covered = false;

  /// The page last seen behind each tab.
  final _last = {for (final t in AdminTab.values) t: t.places.first};

  @override
  void initState() {
    super.initState();
    _orderSearch.addListener(_onSearch);
  }

  @override
  void dispose() {
    _orderSearch.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final covered = !(ModalRoute.isCurrentOf(context) ?? true);
    // An order opened from here may have been cancelled or moved on.
    if (_covered && !covered) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reloadOrders());
    }
    _covered = covered;
  }

  void _reloadOrders() {
    if (!mounted || _place.tab.index > AdminTab.orders.index) return;
    ref
      ..invalidate(adminOrdersProvider)
      ..invalidate(adminOverviewProvider);
  }

  /// On a wide screen the search is on Today too and leads to Orders.
  void _onSearch() {
    if (_orderSearch.text.isNotEmpty && _place != AdminPlace.orders) {
      setState(() => _place = AdminPlace.orders);
    }
  }

  void _go(AdminPlace place) {
    if (place.tab == AdminTab.more && !Responsive.isDesktop(context)) {
      if (place == AdminPlace.account) {
        setState(() => _place = place);
        return;
      }
      Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => _PlacePage(place: place)));
      return;
    }
    if (place == _place) return;
    if (_place == AdminPlace.orders) _orderSearch.clear();
    setState(() => _place = _last[place.tab] = place);
    _refresh();
  }

  void _refresh() {
    ref.invalidate(adminOverviewProvider);
    _sources(_place).forEach(ref.invalidate);
  }

  Widget _page({required bool wide}) => switch (_place) {
        AdminPlace.today => TodaySection(onOpen: _go),
        AdminPlace.orders => OrdersSection(
            search: _orderSearch,
            showSearch: !wide,
            onRiders: () => _go(AdminPlace.riders)),
        _ => wide || _place.tab != AdminTab.more
            ? _placeBody(_place)
            : MoreSection(onOpen: _go),
      };

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(adminOverviewProvider).valueOrNull;
    return Responsive.isDesktop(context)
        ? _wide(context, overview)
        : _phone(context, overview);
  }

  Widget _phone(BuildContext context, AdminOverview? overview) {
    final s = context.s.admin;
    final tab = _place.tab;
    final hasTabs = tab == AdminTab.money || tab == AdminTab.people;
    final side =
        math.max(0.0, (MediaQuery.sizeOf(context).width - _listWidth) / 2);
    int waiting(AdminTab t) =>
        t.places.fold(0, (sum, p) => sum + p.waiting(overview));
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        titleSpacing: AppSpacing.screenHorizontal + side,
        title: _Title(tab.label(s)),
        actions: [
          if (tab == AdminTab.today) const _Bell(),
          SizedBox(width: AppSpacing.sm + side),
        ],
      ),
      body: Column(children: [
        const OfflineBanner(),
        Expanded(
          child: _Column(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasTabs)
                  TextTabs(
                    tabs: [
                      for (final p in tab.places)
                        TextTab(p.tabLabel(s), count: p.waiting(overview)),
                    ],
                    index: tab.places.indexOf(_place),
                    onChanged: (i) => _go(tab.places[i]),
                  ),
                Expanded(
                  child: KeyedSubtree(
                      key: ValueKey(_place), child: _page(wide: false)),
                ),
              ],
            ),
          ),
        ),
      ]),
      bottomNavigationBar: GlassBottomNav(
        currentIndex: tab.index,
        onTap: (i) {
          final t = AdminTab.values[i];
          _go(t == AdminTab.more ? AdminPlace.account : _last[t]!);
        },
        items: [
          for (final t in AdminTab.values)
            GlassNavItem(
                icon: t.icon, label: t.label(s), badgeCount: waiting(t)),
        ],
      ),
    );
  }

  Widget _wide(BuildContext context, AdminOverview? overview) {
    final s = context.s.admin;
    final full = _place == AdminPlace.today || _place == AdminPlace.help;
    return Scaffold(
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SideMenu(selected: _place, overview: overview, onSelected: _go),
            Expanded(
              child: Column(children: [
                const OfflineBanner(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(48, 30, 36, 0),
                  child: Row(children: [
                    Expanded(child: _Title(_place.label(s))),
                    if (_place.tab.index <= AdminTab.orders.index)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: SizedBox(
                            width: 320, child: AdminOrderSearch(_orderSearch)),
                      ),
                    IconButton(
                        tooltip: s.refresh,
                        icon: const Icon(Icons.refresh_rounded),
                        onPressed: _refresh),
                  ]),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: Padding(
                    // The rows bring their own side space.
                    padding: const EdgeInsets.symmetric(
                        horizontal: 48 - AppSpacing.screenHorizontal),
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                            maxWidth:
                                full ? AppSpacing.maxContentWidth : _listWidth),
                        child: KeyedSubtree(
                            key: ValueKey(_place), child: _page(wide: true)),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pages that need nothing from the frame around them.
Widget _placeBody(AdminPlace place) => switch (place) {
      AdminPlace.refunds => const RefundsSection(),
      AdminPlace.cash => const CashSection(),
      AdminPlace.payouts => const PayoutsSection(),
      AdminPlace.restaurants => const RestaurantsSection(),
      AdminPlace.riders => const RidersSection(),
      AdminPlace.everyone => const UsersSection(),
      AdminPlace.help => const SupportSection(),
      AdminPlace.coupons => const CouponsSection(),
      AdminPlace.fees => const SettingsSection(SettingsPart.fees),
      AdminPlace.version => const SettingsSection(SettingsPart.app),
      AdminPlace.audit => const AuditSection(),
      AdminPlace.account => const AccountSection(),
      AdminPlace.today || AdminPlace.orders => const SizedBox.shrink(),
    };

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: FittedText(text, style: context.text.h1),
      );
}

/// Keeps one list at a readable width on a tablet.
class _Column extends StatelessWidget {
  const _Column({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _listWidth),
            child: child),
      );
}

/// A page from "More" on a phone.
class _PlacePage extends StatelessWidget {
  const _PlacePage({required this.place});
  final AdminPlace place;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppTopBar(
          title: place.label(context.s.admin),
          large: true,
          showBack: true,
          contentWidth: _listWidth,
          onBack: () => Navigator.of(context).maybePop(),
        ),
        body: SafeArea(
          top: false,
          child: Column(children: [
            const OfflineBanner(),
            Expanded(child: _Column(child: _placeBody(place))),
          ]),
        ),
      );
}

class _Bell extends ConsumerWidget {
  const _Bell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.customer;
    final userId = ref.watch(authStateProvider).valueOrNull?.id;
    final unread = userId == null
        ? 0
        : ref.watch(unreadCountProvider(userId)).valueOrNull ?? 0;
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

class _SideMenu extends ConsumerWidget {
  const _SideMenu({
    required this.selected,
    required this.overview,
    required this.onSelected,
  });

  final AdminPlace selected;
  final AdminOverview? overview;
  final ValueChanged<AdminPlace> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final running = ref
            .watch(adminOrdersProvider)
            .valueOrNull
            ?.where((o) => o.isRunning)
            .length ??
        0;
    return Material(
      color: p.surface,
      shape: Border(right: BorderSide(color: p.border)),
      child: SizedBox(
        width: 248,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 28),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
              child: Text(context.s.common.appName,
                  style: context.text.h2.copyWith(color: p.brand)),
            ),
            for (final place in AdminPlace.values) ...[
              if (place.startsGroup) const SizedBox(height: 14),
              _MenuRow(
                label: place.label(context.s.admin),
                selected: place == selected,
                count: place == AdminPlace.orders
                    ? running
                    : place.waiting(overview),
                quiet: place == AdminPlace.orders,
                onTap: () => onSelected(place),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    required this.selected,
    required this.count,
    required this.quiet,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final int count;
  final bool quiet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final radius = BorderRadius.circular(AppSpacing.radiusMd);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? p.brandSoft : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 42),
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              child: Row(children: [
                Expanded(
                  child: Text(label,
                      style: selected
                          ? text.h3.copyWith(color: p.onBrandSoft)
                          : text.bodyLarge),
                ),
                if (count > 0) CountBadge(count, quiet: quiet),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
