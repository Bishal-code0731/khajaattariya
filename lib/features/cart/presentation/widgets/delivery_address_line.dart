import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../address/application/address_provider.dart';
import '../../../address/domain/models/address_model.dart';
import '../../../address/presentation/widgets/address_card.dart';
import '../../../address/presentation/widgets/address_form_sheet.dart';
import '../../../address/presentation/widgets/address_picker_sheet.dart';
import 'cart_line.dart';

/// Where the order goes: a saved address with "Change", or a field to type one.
class DeliveryAddressLine extends ConsumerWidget {
  const DeliveryAddressLine({
    super.key,
    required this.userId,
    required this.controller,
    required this.selectedId,
    required this.onChoice,
  });

  final String? userId;
  final TextEditingController controller;

  /// Null while the customer types an address.
  final String? selectedId;
  final ValueChanged<AddressChoice> onChoice;

  /// Text sent as the delivery address for a saved address.
  static String addressText(BuildContext context, AddressModel a) {
    final landmark = a.landmark?.trim() ?? '';
    return landmark.isEmpty
        ? a.fullAddress.trim()
        : '${a.fullAddress.trim()} (${context.s.customer.nearLandmark(landmark)})';
  }

  Future<void> _change(BuildContext context, String userId) async {
    final choice = await showAddressPicker(context,
        userId: userId, selectedId: selectedId, allowTyping: true);
    if (choice != null) onChoice(choice);
  }

  Future<void> _addFirst(BuildContext context, String userId) async {
    final saved =
        await showAddressFormSheet(context, userId: userId, forceDefault: true);
    if (saved == true) onChoice(const AddressChoice());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.customer;
    final uid = userId;
    final saved = uid == null
        ? const <AddressModel>[]
        : (ref.watch(addressListProvider(uid)).valueOrNull ??
            const <AddressModel>[]);
    final selected = saved.where((a) => a.id == selectedId).firstOrNull;

    final change = uid == null
        ? null
        : TextButton(
            style: TextButton.styleFrom(textStyle: context.text.labelLarge),
            onPressed: () =>
                saved.isEmpty ? _addFirst(context, uid) : _change(context, uid),
            child:
                Text(saved.isEmpty ? context.s.account.addAddress : s.change),
          );

    if (selected != null) {
      return CartLine(
        icon: Icons.place_outlined,
        title: addressLabelText(context, selected.label),
        subtitle: addressText(context, selected),
        action: change,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CartLine(
            icon: Icons.place_outlined, title: s.deliverTo, action: change),
        AppTextField(
          label: s.addressFieldLabel,
          hint: s.addressHint,
          helper: s.addressHelper,
          controller: controller,
          keyboardType: TextInputType.streetAddress,
          textCapitalization: TextCapitalization.words,
          maxLines: 2,
          maxLength: 250,
          autofillHints: const [AutofillHints.fullStreetAddress],
          validator: context.validators.address,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
