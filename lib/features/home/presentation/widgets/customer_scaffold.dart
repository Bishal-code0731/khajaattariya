import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/glass_bottom_nav.dart';
import '../../../../shared/widgets/offline_banner.dart';
import '../../../cart/presentation/widgets/view_cart_bar.dart';
import 'customer_top_bar.dart';
import '../../../../shared/widgets/fitted_text.dart';

enum CustomerTab { home, offers, orders, account }

/// Opens [to] from the main page [from].
void openCustomerTab(BuildContext context, CustomerTab from, CustomerTab to) {
  if (from == to) return;
  switch (to) {
    case CustomerTab.home:
      context.go(RouteNames.home);
    case CustomerTab.offers:
      context.go(RouteNames.offers);
    case CustomerTab.orders || CustomerTab.account:
      final route =
          to == CustomerTab.orders ? RouteNames.orders : RouteNames.profile;
      final onTop = from == CustomerTab.orders || from == CustomerTab.account;
      // Orders and Account lie on top of Home, so back always returns there.
      if (onTop && context.canPop()) {
        context.pushReplacement(route);
      } else {
        context.pushOnce(route);
      }
  }
}

/// Frame of the four main customer pages: tabs at the bottom on a phone or
/// tablet, a top bar on a laptop.
class CustomerScaffold extends StatelessWidget {
  const CustomerScaffold({
    super.key,
    required this.tab,
    required this.body,
    this.title,
    this.showCartBar = false,
  });

  final CustomerTab tab;
  final Widget body;

  /// Page title; Home has its own header instead.
  final String? title;
  final bool showCartBar;

  /// Reading width of pages that are one list.
  static const double listWidth = 720;

  /// Side margin of page content.
  static double margin(double width) =>
      width >= 1200 ? 60 : AppSpacing.screenHorizontal;

  @override
  Widget build(BuildContext context) {
    final wide = Responsive.isDesktop(context);
    final side =
        math.max(0.0, (MediaQuery.sizeOf(context).width - listWidth) / 2);
    final heading = title == null
        ? null
        : Semantics(
            header: true,
            child: FittedText(title!, style: context.text.h1),
          );
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: _bar(wide, heading, side),
      body: Column(
        children: [
          const OfflineBanner(),
          if (wide && heading != null)
            Center(
              child: Container(
                width: listWidth,
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
                    AppSpacing.xl, AppSpacing.screenHorizontal, AppSpacing.sm),
                child: heading,
              ),
            ),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showCartBar) const ViewCartBar(safeArea: false),
                GlassBottomNav(
                  currentIndex: tab.index,
                  onTap: (i) =>
                      openCustomerTab(context, tab, CustomerTab.values[i]),
                  items: _items(context),
                ),
              ],
            ),
    );
  }

  PreferredSizeWidget? _bar(bool wide, Widget? heading, double side) {
    if (wide) return CustomerTopBar(tab: tab);
    if (heading == null) return null;
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      titleSpacing: AppSpacing.screenHorizontal + side,
      title: heading,
    );
  }

  static List<GlassNavItem> _items(BuildContext context) {
    final s = context.s.customer;
    return [
      GlassNavItem(icon: Icons.home_outlined, label: s.navHome),
      GlassNavItem(icon: Icons.sell_outlined, label: s.navOffers),
      GlassNavItem(icon: Icons.shopping_bag_outlined, label: s.navOrders),
      GlassNavItem(icon: Icons.person_outline_rounded, label: s.navAccount),
    ];
  }
}
