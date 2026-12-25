import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/l10n/strings/admin_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../application/admin_actions.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_busy.dart';
import '../widgets/admin_note_dialog.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';
import '../widgets/admin_sheet.dart';

/// Restaurants that want to join, then those on the app. A tap opens one.
class RestaurantsSection extends ConsumerWidget {
  const RestaurantsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    return AdminPageList<List<AdminRestaurant>>(
      value: ref.watch(adminRestaurantsProvider),
      onRefresh: () => ref.refresh(adminRestaurantsProvider.future),
      rows: (all) {
        final joining = all
            .where((r) => r.queue == RestaurantQueue.pending)
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        final onApp = [
          ...all.where((r) => r.queue == RestaurantQueue.active),
          ...all.where((r) => r.isApproved && !r.isActive),
        ];
        final refused = all.where((r) => r.isRejected).toList();
        if (all.isEmpty) {
          return [
            AppEmptyState(
                icon: Icons.storefront_outlined,
                title: s.restaurantsEmpty,
                subtitle: s.restaurantsPendingEmptyHint,
                compact: true),
          ];
        }
        return [
          if (joining.isNotEmpty) ...[
            AdminHeading(s.wantToJoin, first: true),
            ...withLines([
              for (final r in joining) _Joining(key: ValueKey(r.id), r),
            ]),
          ],
          AdminHeading(s.onTheApp, first: joining.isEmpty),
          if (onApp.isEmpty) AdminLine(s.restaurantsEmpty),
          ...withLines([for (final r in onApp) _row(context, r)]),
          if (refused.isNotEmpty) AdminHeading(s.turnedDown),
          ...withLines([for (final r in refused) _row(context, r)]),
        ];
      },
    );
  }

  Widget _row(BuildContext context, AdminRestaurant r) => AdminRow(
        key: ValueKey(r.id),
        title: _name(context.s.admin, r),
        picture: _picture(r, 48),
        lines: [_state(context.s.admin, r)],
        opens: true,
        onTap: () => showAdminSheet(context, _RestaurantSheet(r)),
      );
}

String _name(AdminStrings s, AdminRestaurant r) =>
    r.name.trim().isEmpty ? s.unknown : r.name;

Widget _picture(AdminRestaurant r, double size) => DishPicture(
      url: r.imageUrl,
      dish: DishKind.forRestaurant(name: r.name, cuisine: r.cuisine),
      size: size,
    );

String _state(AdminStrings s, AdminRestaurant r) {
  if (r.isRejected) return s.rejectedNote(r.approvalNote!.trim());
  if (!r.isActive) return s.hidden;
  return [
    r.isOpen ? s.open : s.closedNow,
    if (r.isFeatured) s.shownFirst,
  ].join('. ');
}

/// "Momo. Ward 3, Attariya"
String _place(AdminRestaurant r) => [
      if (r.cuisine.trim().isNotEmpty) r.cuisine.trim(),
      if (r.address?.trim().isNotEmpty == true) r.address!.trim(),
    ].join('. ');

mixin _Approving<T extends ConsumerStatefulWidget> on AdminBusy<T> {
  Future<bool> approve(AdminRestaurant r) async {
    final s = context.s.admin;
    final ok = await AppDialog.confirm(context,
        title: s.approveRestaurantTitle(_name(s, r)),
        message: s.approveRestaurantMessage,
        confirmLabel: s.approve,
        icon: Icons.verified_rounded);
    if (!ok || !mounted) return false;
    return runAction(
        'approve', () => ref.read(adminActionsProvider).approveRestaurant(r.id),
        success: s.restaurantApproved);
  }
}

class _Joining extends ConsumerStatefulWidget {
  const _Joining(this.restaurant, {super.key});
  final AdminRestaurant restaurant;

  @override
  ConsumerState<_Joining> createState() => _JoiningState();
}

class _JoiningState extends ConsumerState<_Joining> with AdminBusy, _Approving {
  Future<void> _reject() async {
    final s = context.s.admin;
    final r = widget.restaurant;
    final note = await showAdminNoteDialog(context,
        title: s.rejectRestaurantTitle(_name(s, r)));
    if (note == null || !mounted) return;
    await runAction('reject',
        () => ref.read(adminActionsProvider).rejectRestaurant(r.id, note),
        success: s.restaurantRejected);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final r = widget.restaurant;
    final owner = r.ownerName?.trim() ?? '';
    return AdminRow(
      title: _name(s, r),
      picture: _picture(r, 60),
      lines: [
        [
          owner.isEmpty ? s.unknown : owner,
          if (r.ownerPhone?.isNotEmpty == true) AppFormat.phone(r.ownerPhone!),
        ].join(' · '),
        _place(r),
        AppFormat.timeAgo(context, r.createdAt),
      ],
      actions: AdminDecision(
        no: AppButton(
          label: s.reject,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.medium,
          isLoading: busy == 'reject',
          onPressed: isBusy ? null : _reject,
        ),
        yes: AppButton(
          label: s.approve,
          size: AppButtonSize.medium,
          isLoading: busy == 'approve',
          onPressed: isBusy ? null : () => approve(r),
        ),
      ),
    );
  }
}

class _RestaurantSheet extends ConsumerStatefulWidget {
  const _RestaurantSheet(this.restaurant);
  final AdminRestaurant restaurant;

  @override
  ConsumerState<_RestaurantSheet> createState() => _RestaurantSheetState();
}

class _RestaurantSheetState extends ConsumerState<_RestaurantSheet>
    with AdminBusy, _Approving {
  Future<void> _setVisible(AdminRestaurant r, bool visible) async {
    final s = context.s.admin;
    if (!visible) {
      final ok = await AppDialog.confirm(context,
          title: s.deactivateTitle(_name(s, r)),
          message: s.deactivateMessage,
          confirmLabel: s.hide,
          destructive: true,
          icon: Icons.visibility_off_rounded);
      if (!ok || !mounted) return;
    }
    await runAction('active',
        () => ref.read(adminActionsProvider).setRestaurantActive(r.id, visible),
        success: visible ? s.restaurantReactivated : s.restaurantDeactivated);
  }

  Future<void> _setFeatured(AdminRestaurant r, bool featured) => runAction(
      'featured',
      () =>
          ref.read(adminActionsProvider).setRestaurantFeatured(r.id, featured),
      success:
          featured ? context.s.admin.featuredOn : context.s.admin.featuredOff);

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final r = ref
            .watch(adminRestaurantsProvider)
            .valueOrNull
            ?.where((r) => r.id == widget.restaurant.id)
            .firstOrNull ??
        widget.restaurant;
    final owner = r.ownerName?.trim() ?? '';
    return AdminSheetBody(
      picture: _picture(r, 60),
      name: _name(s, r),
      lines: [
        _place(r),
        s.owner(owner.isEmpty ? s.unknown : owner),
        s.joined(AppFormat.date(context, r.createdAt)),
        _state(s, r),
      ],
      phone: r.ownerPhone,
      children: [
        if (r.isRejected)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: AppButton(
              label: s.approve,
              isLoading: busy == 'approve',
              onPressed: isBusy
                  ? null
                  : () async {
                      if (await approve(r) && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
            ),
          ),
        if (r.isApproved) ...[
          if (r.isActive)
            AdminSwitch(
              label: s.showFirst,
              value: r.isFeatured,
              onChanged: isBusy ? null : (v) => _setFeatured(r, v),
            ),
          AdminSwitch(
            label: s.customersSeeIt,
            value: r.isActive,
            onChanged: isBusy ? null : (v) => _setVisible(r, v),
          ),
        ],
      ],
    );
  }
}
