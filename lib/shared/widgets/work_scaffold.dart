import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/responsive/responsive.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'fitted_text.dart';
import 'glass_bottom_nav.dart';
import 'offline_banner.dart';
import 'text_tabs.dart';

class WorkTab {
  const WorkTab({required this.icon, required this.label, this.count = 0});

  final IconData icon;
  final String label;
  final int count;
}

/// Frame of the restaurant and rider pages: tabs at the bottom on a phone, in
/// a bar at the top on a wide screen.
class WorkScaffold extends StatelessWidget {
  const WorkScaffold({
    super.key,
    required this.title,
    required this.tabs,
    required this.index,
    required this.onTab,
    required this.body,
    this.brand,
    this.status,
    this.action,
    this.notice,
    this.titleOnWide = true,
    this.maxWidth = pageWidth,
  });

  /// Reading width of pages that are one list.
  static const double pageWidth = 720;

  final String title;

  /// Name at the start of the wide bar, when it isn't [title].
  final String? brand;

  /// Open or closed, online or offline: beside the brand on a wide screen,
  /// beside the title on a phone.
  final Widget? status;

  /// The page's own button, beside its title.
  final Widget? action;

  /// Something to know on every page, such as a pending approval.
  final Widget? notice;
  final List<WorkTab> tabs;
  final int index;
  final ValueChanged<int> onTab;
  final Widget body;

  /// False when the tab name already says enough.
  final bool titleOnWide;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final wide = Responsive.isDesktop(context);
    final heading = Semantics(
      header: true,
      child: FittedText(title, maxLines: 2, style: context.text.h1),
    );
    final page = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth), child: body),
    );
    if (!wide) {
      final side =
          math.max(0.0, (MediaQuery.sizeOf(context).width - maxWidth) / 2);
      final end = action ?? status;
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          // Room for a long name with larger text.
          toolbarHeight:
              math.max(64, MediaQuery.textScalerOf(context).scale(64)),
          titleSpacing: AppSpacing.screenHorizontal + side,
          title: heading,
          actions: [
            if (end != null) end,
            SizedBox(width: AppSpacing.screenHorizontal + side),
          ],
        ),
        body: Column(children: [
          const OfflineBanner(),
          if (notice != null) notice!,
          Expanded(child: page),
        ]),
        bottomNavigationBar: GlassBottomNav(
          currentIndex: index,
          onTap: onTab,
          items: [
            for (final t in tabs)
              GlassNavItem(icon: t.icon, label: t.label, badgeCount: t.count),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: _WideBar(
        brand: brand ?? title,
        status: status,
        tabs: tabs,
        index: index,
        onTab: onTab,
      ),
      body: Column(children: [
        const OfflineBanner(),
        if (notice != null) notice!,
        if (titleOnWide)
          Center(
            child: Container(
              width: maxWidth,
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
                  AppSpacing.xl, AppSpacing.screenHorizontal, AppSpacing.sm),
              child: Row(children: [
                Expanded(child: heading),
                if (action != null) action!,
              ]),
            ),
          ),
        Expanded(child: page),
      ]),
    );
  }
}

class _WideBar extends StatelessWidget implements PreferredSizeWidget {
  const _WideBar({
    required this.brand,
    required this.status,
    required this.tabs,
    required this.index,
    required this.onTab,
  });

  final String brand;
  final Widget? status;
  final List<WorkTab> tabs;
  final int index;
  final ValueChanged<int> onTab;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surface,
      shape: Border(bottom: BorderSide(color: p.border)),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(
              left: AppSpacing.xxl, right: AppSpacing.screenHorizontal),
          child: Row(children: [
            Expanded(
              child: Row(children: [
                Flexible(
                  child: FittedText(brand,
                      maxLines: 2,
                      style: context.text.h2.copyWith(color: p.brand)),
                ),
                if (status != null) ...[
                  const SizedBox(width: AppSpacing.screenHorizontal),
                  status!,
                ],
              ]),
            ),
            TextTabs(
              height: 67,
              divider: false,
              tabs: [for (final t in tabs) TextTab(t.label, count: t.count)],
              index: index,
              onChanged: onTab,
            ),
          ]),
        ),
      ),
    );
  }
}
