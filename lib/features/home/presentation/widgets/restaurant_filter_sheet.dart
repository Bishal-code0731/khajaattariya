import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../application/restaurant_filter.dart';

/// "Sort", with the number of filters in use.
class RestaurantSortButton extends StatelessWidget {
  const RestaurantSortButton(
      {super.key, required this.filter, required this.onChanged});

  final RestaurantFilter filter;
  final ValueChanged<RestaurantFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final used = filter.activeCount;
    final label = context.s.customer.sort;
    return TextButton(
      onPressed: () async {
        final picked = await showRestaurantFilterSheet(context, filter);
        if (picked != null) onChanged(picked);
      },
      style: TextButton.styleFrom(textStyle: context.text.labelLarge),
      child: Text(used == 0 ? label : '$label ($used)'),
    );
  }
}

/// Order of the restaurant list and which ones to show.
Future<RestaurantFilter?> showRestaurantFilterSheet(
        BuildContext context, RestaurantFilter filter) =>
    showModalBottomSheet<RestaurantFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _FilterSheet(initial: filter),
    );

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});

  final RestaurantFilter initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late RestaurantFilter _filter = widget.initial;

  @override
  Widget build(BuildContext context) {
    final s = context.s.customer;
    final text = context.text;
    const side = EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal);

    Widget only(String label, bool value, RestaurantFilter changed) =>
        CheckboxListTile(
          value: value,
          onChanged: (_) => setState(() => _filter = changed),
          title: Text(label, style: text.bodyLarge),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        );

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: side,
                  child: Row(
                    children: [
                      Expanded(child: Text(s.sortBy, style: text.h2)),
                      if (!_filter.isDefault)
                        TextButton(
                          onPressed: () => setState(
                              () => _filter = const RestaurantFilter()),
                          child: Text(s.clearFilters),
                        ),
                    ],
                  ),
                ),
                RadioGroup<RestaurantSort>(
                  groupValue: _filter.sort,
                  onChanged: (v) =>
                      setState(() => _filter = _filter.copyWith(sort: v)),
                  child: Column(
                    children: [
                      for (final (value, label) in [
                        (RestaurantSort.recommended, s.sortRecommended),
                        (RestaurantSort.rating, s.sortRating),
                        (RestaurantSort.fastest, s.sortFastest),
                      ])
                        RadioListTile<RestaurantSort>(
                          value: value,
                          title: Text(label, style: text.bodyLarge),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Padding(padding: side, child: Text(s.showOnly, style: text.h2)),
                only(s.filterOpenNow, _filter.openNow,
                    _filter.copyWith(openNow: !_filter.openNow)),
                only(s.filterOffers, _filter.offersOnly,
                    _filter.copyWith(offersOnly: !_filter.offersOnly)),
                only(s.filterFast, _filter.fastDelivery,
                    _filter.copyWith(fastDelivery: !_filter.fastDelivery)),
                only(s.filterRating4, _filter.minRating4,
                    _filter.copyWith(minRating4: !_filter.minRating4)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
                AppSpacing.md, AppSpacing.screenHorizontal, AppSpacing.lg),
            child: AppButton(
              label: s.showRestaurants,
              onPressed: () => Navigator.of(context).pop(_filter),
            ),
          ),
        ],
      ),
    );
  }
}
