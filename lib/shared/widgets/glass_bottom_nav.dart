import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';

const bottomNavMaxWidth = 640.0;

/// Bottom navigation for the customer app (Material 3 NavigationBar, no glass/blur).
class GlassBottomNav extends StatelessWidget {
  const GlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items = const [
      GlassNavItem(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: 'Home'),
      GlassNavItem(icon: Icons.search_rounded, label: 'Search'),
      GlassNavItem(
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          label: 'Orders'),
      GlassNavItem(
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: 'Account'),
    ],
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<GlassNavItem> items;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final background = theme.navigationBarTheme.backgroundColor ??
        theme.colorScheme.surfaceContainer;
    return DecoratedBox(
      decoration: BoxDecoration(
          color: background, border: Border(top: BorderSide(color: p.border))),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: bottomNavMaxWidth),
          child: _bar(background),
        ),
      ),
    );
  }

  Widget _bar(Color background) {
    return NavigationBar(
      backgroundColor: background,
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: [
        for (final item in items)
          NavigationDestination(
            icon: item.badgeCount > 0
                ? Badge.count(count: item.badgeCount, child: Icon(item.icon))
                : Icon(item.icon),
            selectedIcon: item.badgeCount > 0
                ? Badge.count(
                    count: item.badgeCount,
                    child: Icon(item.selectedIcon ?? item.icon))
                : Icon(item.selectedIcon ?? item.icon),
            label: item.label,
            tooltip: item.label,
          ),
      ],
    );
  }
}

class GlassNavItem {
  const GlassNavItem(
      {required this.icon,
      required this.label,
      this.selectedIcon,
      this.badgeCount = 0});

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final int badgeCount;
}
