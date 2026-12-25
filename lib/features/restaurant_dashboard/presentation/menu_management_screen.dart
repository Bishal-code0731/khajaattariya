import 'package:flutter/material.dart';
import '../../../core/l10n/s.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/work_scaffold.dart';
import 'menu_page.dart';

/// The menu on a page of its own, for links that open it directly.
class MenuManagementScreen extends StatelessWidget {
  const MenuManagementScreen(
      {super.key, required this.restaurantId, required this.restaurantName});

  final String restaurantId;
  final String restaurantName;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppTopBar(
          title: context.s.restaurant.menuTitle,
          subtitle: restaurantName,
          contentWidth: WorkScaffold.pageWidth,
          actions: [
            AddDishButton(restaurantId: restaurantId),
            const SizedBox(width: AppSpacing.lg),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: WorkScaffold.pageWidth),
            child: RestaurantMenuPage(restaurantId: restaurantId),
          ),
        ),
      );
}
