import 'package:flutter/material.dart';
import '../../../../core/l10n/strings/admin_strings.dart';
import '../../domain/admin_models.dart';

/// The five tabs of a phone.
enum AdminTab {
  today(Icons.wb_sunny_outlined),
  orders(Icons.receipt_long_outlined),
  money(Icons.payments_outlined),
  people(Icons.people_outline_rounded),
  more(Icons.menu_rounded);

  const AdminTab(this.icon);
  final IconData icon;

  String label(AdminStrings s) => switch (this) {
        today => s.navToday,
        orders => s.navOrders,
        money => s.tabMoney,
        people => s.tabPeople,
        more => s.tabMore,
      };

  List<AdminPlace> get places =>
      AdminPlace.values.where((p) => p.tab == this).toList();
}

/// Every page of the admin. A wide screen lists them all in the side menu.
enum AdminPlace {
  today(AdminTab.today),
  orders(AdminTab.orders),
  refunds(AdminTab.money),
  cash(AdminTab.money),
  payouts(AdminTab.money),
  restaurants(AdminTab.people),
  riders(AdminTab.people),
  everyone(AdminTab.people),
  help(AdminTab.more),
  coupons(AdminTab.more),
  fees(AdminTab.more),
  version(AdminTab.more),
  audit(AdminTab.more),
  account(AdminTab.more);

  const AdminPlace(this.tab);
  final AdminTab tab;

  bool get startsGroup =>
      this == refunds || this == restaurants || this == help;

  String label(AdminStrings s) => switch (this) {
        today => s.navToday,
        orders => s.navOrders,
        refunds => s.navRefunds,
        cash => s.navRiderCash,
        payouts => s.navPayouts,
        restaurants => s.navRestaurants,
        riders => s.navRiders,
        everyone => s.navEveryone,
        help => s.navHelp,
        coupons => s.navCoupons,
        fees => s.navFees,
        version => s.navVersion,
        audit => s.navAudit,
        account => s.navAccount,
      };

  /// Shorter where the tab above already names the subject.
  String tabLabel(AdminStrings s) => this == cash ? s.navCash : label(s);

  /// How much work waits here.
  int waiting(AdminOverview? o) {
    if (o == null) return 0;
    return switch (this) {
      refunds => o.pendingRefunds,
      cash => o.pendingSettlements,
      restaurants => o.pendingRestaurants,
      riders => o.pendingRiders,
      help => o.openTickets,
      _ => 0,
    };
  }
}
