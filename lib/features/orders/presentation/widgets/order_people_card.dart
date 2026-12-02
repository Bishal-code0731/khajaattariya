import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/phone_call.dart';
import '../../application/order_operations_providers.dart';
import '../../domain/entities/order_contacts.dart';
import '../../domain/models/order_model.dart';

class OrderPeopleCard extends ConsumerWidget {
  const OrderPeopleCard({
    super.key,
    required this.order,
    required this.viewerId,
    this.showRestaurant = false,
  });

  final OrderModel order;
  final String? viewerId;
  final bool showRestaurant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.ops;
    final contacts =
        ref.watch(orderContactsProvider(order.id, order.riderId)).valueOrNull;
    if (contacts == null) return const SizedBox.shrink();

    final isCustomer = viewerId == order.customerId;
    final isRider = viewerId != null && viewerId == order.riderId;
    final rows = <Widget>[
      if (!isCustomer && contacts.customer != null)
        _PersonRow(
            icon: Icons.person_outline_rounded,
            role: s.roleCustomer,
            person: contacts.customer!),
      if (showRestaurant && contacts.restaurant != null)
        _PersonRow(
            icon: Icons.storefront_outlined,
            role: s.roleRestaurant,
            person: contacts.restaurant!),
      if (!isRider)
        contacts.rider == null
            ? (order.status.isActive
                ? _Pending(text: s.riderNotAssigned)
                : const SizedBox.shrink())
            : _PersonRow(
                icon: Icons.two_wheeler_rounded,
                role: s.roleRider,
                person: contacts.rider!,
                extra: contacts.rider!.vehicleType == null
                    ? null
                    : s.vehicleLine(s.vehicle(contacts.rider!.vehicleType!),
                        contacts.rider!.vehicleNumber),
                callable: order.status == OrderStatus.pickedUp || !isCustomer,
              ),
    ].where((w) => w is! SizedBox).toList();
    if (rows.isEmpty) return const SizedBox.shrink();

    final p = context.palette;
    return AppCard(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.peopleTitle, style: context.text.overline),
          const SizedBox(height: AppSpacing.xs),
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, color: p.border),
            row,
          ],
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.icon,
    required this.role,
    required this.person,
    this.extra,
    this.callable = true,
  });

  final IconData icon;
  final String role;
  final OrderContact person;
  final String? extra;
  final bool callable;

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final p = context.palette;
    final text = context.text;
    final name = person.name.isEmpty ? role : person.name;
    final details = [
      if (extra != null) extra!,
      if (person.address != null) person.address!,
      person.hasPhone ? person.phone! : s.noPhone,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, color: p.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$role · $name',
                    style: text.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(details.join(' · '),
                    style: text.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (callable && person.hasPhone)
            IconButton(
              tooltip: s.callPerson(name),
              icon: Icon(Icons.call_outlined, color: p.brand),
              onPressed: () => callPhoneNumber(context, person.phone!),
            ),
        ],
      ),
    );
  }
}

class _Pending extends StatelessWidget {
  const _Pending({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.two_wheeler_rounded, color: p.textHint),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: context.text.caption)),
        ],
      ),
    );
  }
}
