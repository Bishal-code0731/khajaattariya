import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../application/address_provider.dart';
import '../../domain/models/address_model.dart';
import 'address_card.dart';
import 'address_form_sheet.dart';

/// "Home, Ward 2"
String shortAddress(BuildContext context, AddressModel address) {
  final place = address.fullAddress.split(',').first.trim();
  return '${addressLabelText(context, address.label)}, $place';
}

/// What the customer chose in [showAddressPicker]: a saved address, a freshly
/// added one ([address] is null and [typeAnother] false), or typing one.
class AddressChoice {
  const AddressChoice({this.address, this.typeAnother = false});

  final AddressModel? address;
  final bool typeAnother;
}

enum _Row { add, type, manage }

/// Lists the saved addresses. [allowTyping] offers an address for one order only.
Future<AddressChoice?> showAddressPicker(
  BuildContext context, {
  required String userId,
  String? selectedId,
  bool allowTyping = false,
}) async {
  final picked = await showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _AddressPickerSheet(
        userId: userId, selectedId: selectedId, allowTyping: allowTyping),
  );
  if (!context.mounted) return null;
  switch (picked) {
    case final AddressModel address:
      return AddressChoice(address: address);
    case _Row.type:
      return const AddressChoice(typeAnother: true);
    case _Row.add:
      final saved = await showAddressFormSheet(context,
          userId: userId, forceDefault: true);
      return saved == true ? const AddressChoice() : null;
    case _Row.manage:
      context.pushOnce(RouteNames.addressBook);
  }
  return null;
}

class _AddressPickerSheet extends ConsumerWidget {
  const _AddressPickerSheet({
    required this.userId,
    required this.selectedId,
    required this.allowTyping,
  });

  final String userId;
  final String? selectedId;
  final bool allowTyping;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final s = context.s.customer;
    final text = context.text;
    final saved = ref.watch(addressListProvider(userId)).valueOrNull ??
        const <AddressModel>[];

    Widget row(IconData icon, String title, Object result,
            {String? subtitle, bool selected = false, Color? color}) =>
        Semantics(
          button: true,
          selected: selected,
          child: InkWell(
            onTap: () => Navigator.of(context).pop(result),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                  vertical: AppSpacing.md),
              child: Row(
                children: [
                  Icon(icon, color: color ?? p.textSecondary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.h3.copyWith(color: color)),
                        if (subtitle != null)
                          Text(subtitle, style: text.secondary),
                      ],
                    ),
                  ),
                  if (selected) Icon(Icons.check_rounded, color: p.brand),
                ],
              ),
            ),
          ),
        );

    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal),
            child: Text(s.deliverTo, style: text.h2),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final a in saved)
            row(addressLabelIcon(a.label), addressLabelText(context, a.label),
                a,
                subtitle: a.fullAddress, selected: a.id == selectedId),
          row(Icons.add_rounded, s.addNewAddress, _Row.add, color: p.brand),
          if (allowTyping)
            row(Icons.edit_outlined, s.typeAnotherAddress, _Row.type),
          if (saved.isNotEmpty)
            row(Icons.tune_rounded, s.manageAddresses, _Row.manage),
        ],
      ),
    );
  }
}
