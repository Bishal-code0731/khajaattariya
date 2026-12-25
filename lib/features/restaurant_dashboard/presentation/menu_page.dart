import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../application/menu_management_provider.dart';
import '../domain/models/owner_menu_item.dart';
import 'widgets/menu_item_form_page.dart';
import 'widgets/menu_item_row.dart';

/// Opens the dish form and reloads the menu when something was saved.
Future<void> editDish(WidgetRef ref, BuildContext context, String restaurantId,
    [OwnerMenuItem? item]) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final changed =
      await showMenuItemForm(context, restaurantId: restaurantId, item: item);
  if (changed) container.invalidate(ownerMenuItemsProvider(restaurantId));
}

class AddDishButton extends ConsumerWidget {
  const AddDishButton({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppButton(
        label: context.s.restaurant.addDish,
        leadingIcon: Icons.add_rounded,
        variant: AppButtonVariant.tonal,
        size: AppButtonSize.medium,
        pill: true,
        expand: false,
        onPressed: () => editDish(ref, context, restaurantId),
      );
}

/// Every dish under its category. The switch hides a dish, a tap edits it.
class RestaurantMenuPage extends ConsumerStatefulWidget {
  const RestaurantMenuPage({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  ConsumerState<RestaurantMenuPage> createState() => _RestaurantMenuPageState();
}

class _RestaurantMenuPageState extends ConsumerState<RestaurantMenuPage> {
  final _search = TextEditingController();
  final _saving = <String, bool>{};
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async =>
      ref.invalidate(ownerMenuItemsProvider(widget.restaurantId));

  Future<void> _setAvailable(OwnerMenuItem item, bool value) async {
    if (_saving.containsKey(item.id)) return;
    final s = context.s.restaurant;
    setState(() => _saving[item.id] = value);
    try {
      await ref.read(menuItemActionsProvider).setAvailable(item.id, value);
      await _refresh();
      if (mounted) {
        AppSnackbar.success(context,
            value ? s.nowAvailable(item.name) : s.nowHidden(item.name));
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _saving.remove(item.id));
    }
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.restaurant;
    final async = ref.watch(ownerMenuItemsProvider(widget.restaurantId));
    final items = async.valueOrNull;
    if (items == null) {
      return async.hasError
          ? AppErrorState(error: async.error, onRetry: _refresh)
          : const AppShimmerCardList(count: 6, itemHeight: 60);
    }
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.restaurant_menu_rounded,
        title: s.emptyMenuTitle,
        subtitle: s.emptyMenuBody,
        action: AppButton(
          label: s.addDish,
          expand: false,
          onPressed: () => editDish(ref, context, widget.restaurantId),
        ),
      );
    }
    return RefreshIndicator(onRefresh: _refresh, child: _list(context, items));
  }

  Widget _list(BuildContext context, List<OwnerMenuItem> items) {
    final s = context.s.restaurant;
    final categories =
        ref.watch(menuCategoriesProvider).valueOrNull ?? const <MenuCategory>[];
    final q = _query.trim().toLowerCase();
    final shown = q.isEmpty
        ? items
        : items
            .where((i) =>
                i.name.toLowerCase().contains(q) ||
                (i.description ?? '').toLowerCase().contains(q))
            .toList();
    final known = {for (final c in categories) c.id};
    final groups = [
      for (final c in categories)
        (c.name, shown.where((i) => i.categoryId == c.id).toList()),
      (
        s.otherDishes,
        shown.where((i) => !known.contains(i.categoryId)).toList()
      ),
    ].where((g) => g.$2.isNotEmpty).toList();
    const side = AppSpacing.screenHorizontal;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: side, vertical: AppSpacing.xs),
          child: AppSearchField(
            hint: s.searchDishes,
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
            onClear: _query.isEmpty ? null : _clearSearch,
          ),
        ),
        if (groups.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxl),
            child: AppEmptyState(
                icon: Icons.search_off_rounded,
                title: s.noSearchResults(_query.trim()),
                compact: true),
          ),
        for (final (name, dishes) in groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
                side, AppSpacing.lg, side, AppSpacing.xs),
            child: Semantics(
                header: true, child: Text(name, style: context.text.h2)),
          ),
          for (final item in dishes)
            MenuItemRow(
              key: ValueKey(item.id),
              item: item,
              isAvailable: _saving[item.id] ?? item.isAvailable,
              busy: _saving.containsKey(item.id),
              onToggle: (v) => _setAvailable(item, v),
              onEdit: () => editDish(ref, context, widget.restaurantId, item),
            ),
        ],
      ],
    );
  }
}
