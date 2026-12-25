import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/fitted_text.dart';
import '../../../address/application/address_provider.dart';
import '../../../address/presentation/widgets/address_picker_sheet.dart';

/// "Deliver to: Home, Ward 2 ▾". Picking another address makes it the default,
/// which is the one the cart starts with.
class DeliverToButton extends ConsumerWidget {
  const DeliverToButton({super.key, required this.userId, this.wide = false});

  /// Null for guests, who only see where the app delivers.
  final String? userId;

  /// One line with a pin, for the top bar on a laptop.
  final bool wide;

  Future<void> _pick(
      BuildContext context, WidgetRef ref, String userId, String? id) async {
    final choice =
        await showAddressPicker(context, userId: userId, selectedId: id);
    final address = choice?.address;
    if (address == null || address.id == id) return;
    try {
      await ref
          .read(addressNotifierProvider.notifier)
          .setDefault(addressId: address.id, userId: userId);
    } catch (e) {
      if (context.mounted) AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.customer;
    final p = context.palette;
    final text = context.text;
    final uid = userId;
    if (uid == null) {
      return FittedText(s.deliveringIn, maxLines: 2, style: text.h3);
    }
    final addresses = ref.watch(addressListProvider(uid)).valueOrNull;
    final current = addresses?.firstOrNull;
    final place = current != null
        ? shortAddress(context, current)
        : (addresses == null ? s.deliveringIn : s.addYourAddress);

    final line = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (wide) ...[
          Icon(Icons.place_outlined, color: p.textPrimary),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: FittedText(place, style: text.h3),
        ),
        Icon(Icons.keyboard_arrow_down_rounded, color: p.textPrimary),
      ],
    );
    return Semantics(
      button: true,
      label: '${s.deliverTo}: $place',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _pick(context, ref, uid, current?.id),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!wide) Text(s.deliverTo, style: text.caption),
              line,
            ],
          ),
        ),
      ),
    );
  }
}
