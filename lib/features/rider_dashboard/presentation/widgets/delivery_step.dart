import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/phone_call.dart';
import 'road_strip.dart';
import 'tall_button.dart';

/// One step of a delivery: where to go, how to reach them, and one button that
/// stays at the bottom.
class DeliveryStep extends StatelessWidget {
  const DeliveryStep({
    super.key,
    required this.stop,
    required this.name,
    required this.address,
    required this.children,
    required this.actions,
    required this.onRefresh,
    this.onMap,
    this.phone,
    this.note = '',
  });

  final RoadStop stop;
  final String name;
  final String address;

  /// Null when there is nothing to show on a map.
  final VoidCallback? onMap;
  final String? phone;

  /// What the customer wrote, when it belongs to the address.
  final String note;
  final List<Widget> children;
  final List<Widget> actions;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final r = context.s.rider;
    final number = phone?.trim() ?? '';
    final reach = [
      if (onMap != null)
        TallButton(
            label: r.map,
            icon: Icons.location_on_outlined,
            soft: true,
            onPressed: onMap),
      if (number.isNotEmpty)
        TallButton(
            label: r.call,
            icon: Icons.call_outlined,
            soft: true,
            onPressed: () => callPhoneNumber(context, number)),
    ];
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
                  AppSpacing.screenHorizontal, AppSpacing.xl),
              children: [
                RoadStrip(
                    stop: stop,
                    label: switch (stop) {
                      RoadStop.shop => r.roadToShop,
                      RoadStop.onTheWay => r.roadToCustomer,
                      RoadStop.door => r.roadAtDoor,
                    }),
                const SizedBox(height: AppSpacing.lg),
                Text(name, style: text.h1),
                if (address.isNotEmpty)
                  Text(address,
                      style: text.bodyLarge.copyWith(color: p.textSecondary)),
                if (note.isNotEmpty) Text('“$note”', style: text.bodyLarge),
                if (reach.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Row(children: [
                    for (final (i, button) in reach.indexed) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.md),
                      Expanded(child: button),
                    ],
                  ]),
                ],
                ...children,
              ],
            ),
          ),
        ),
        if (actions.isNotEmpty)
          Container(
            width: double.infinity,
            decoration:
                BoxDecoration(border: Border(top: BorderSide(color: p.border))),
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.md),
            child: Column(
              children: [
                for (final (i, action) in actions.indexed) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  action,
                ],
              ],
            ),
          ),
      ],
    );
  }
}
