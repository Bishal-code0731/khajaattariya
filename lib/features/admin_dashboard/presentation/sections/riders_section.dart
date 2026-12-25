import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../payments/application/payment_provider.dart';
import '../../../rider/application/rider_provider.dart';
import '../../../rider/domain/models/rider_model.dart';
import '../../application/admin_actions.dart';
import '../../application/admin_queries.dart';
import '../widgets/admin_busy.dart';
import '../widgets/admin_note_dialog.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';
import '../widgets/admin_sheet.dart';

bool _refused(RiderModel r) =>
    !r.isApproved && (r.approvalNote?.trim().isNotEmpty ?? false);

/// Riders who want to join, then those on the app with the cash they hold.
class RidersSection extends ConsumerWidget {
  const RidersSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    final cash = ref.watch(adminRiderCashProvider).valueOrNull;
    final limit = double.tryParse(
        ref.watch(platformSettingsProvider).valueOrNull?['cod_cash_limit'] ??
            '');
    return AdminPageList<List<RiderModel>>(
      value: ref.watch(allRidersProvider),
      onRefresh: () {
        ref.invalidate(adminRiderCashProvider);
        return ref.refresh(allRidersProvider.future);
      },
      rows: (all) {
        final joining = all.where((r) => !r.isApproved && !_refused(r)).toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        final onApp = [
          ...all.where((r) => r.isApproved && r.isOnline),
          ...all.where((r) => r.isApproved && !r.isOnline),
        ];
        final refused = all.where(_refused).toList();
        if (all.isEmpty) {
          return [
            AppEmptyState(
                icon: Icons.two_wheeler_outlined,
                title: s.ridersEmpty,
                subtitle: s.ridersPendingEmptyHint,
                compact: true),
          ];
        }
        return [
          if (joining.isNotEmpty) ...[
            AdminHeading(s.wantToJoin, first: true),
            ...withLines(
                [for (final r in joining) _Asking(r, key: ValueKey(r.id))]),
          ],
          AdminHeading(s.onTheApp, first: joining.isEmpty),
          if (onApp.isEmpty) AdminLine(s.ridersEmpty),
          ...withLines([
            for (final r in onApp)
              _OnApp(r,
                  key: ValueKey(r.id),
                  cash: cash == null ? null : cash[r.id] ?? 0,
                  limit: limit),
          ]),
          if (refused.isNotEmpty) AdminHeading(s.turnedDown),
          ...withLines(
              [for (final r in refused) _Asking(r, key: ValueKey(r.id))]),
        ];
      },
    );
  }
}

class _OnApp extends StatelessWidget {
  const _OnApp(this.rider,
      {super.key, required this.cash, required this.limit});

  final RiderModel rider;
  final double? cash;
  final double? limit;

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final r = rider;
    final held = cash;
    final over = held != null && limit != null && held > limit!;
    final name = r.fullName.isEmpty ? s.unknown : r.fullName;
    final state = r.isOnline ? s.online : s.offline;
    return AdminRow(
      title: name,
      lines: [
        [
          state,
          if (held != null) s.holds(AppFormat.money(context, held)),
        ].join('. '),
      ],
      warning: over ? s.overCashLimit : null,
      opens: true,
      onTap: () => showAdminSheet(
        context,
        AdminSheetBody(
          name: name,
          lines: [state, s.joined(AppFormat.date(context, r.createdAt))],
          phone: r.phone,
          children: [
            AdminFact(
                s.vehicleLabel,
                [
                  s.vehicle(r.vehicleType),
                  if (r.vehicleNumber?.isNotEmpty == true) r.vehicleNumber!,
                ].join(' · ')),
            AdminFact(s.deliveriesDone, '${r.totalDeliveries}'),
            if (held != null)
              AdminFact(s.cashHeld, AppFormat.money(context, held)),
            if (limit != null)
              AdminFact(s.setCodLimit, AppFormat.money(context, limit!)),
          ],
        ),
      ),
    );
  }
}

/// A rider who asked to join, or was told no before.
class _Asking extends ConsumerStatefulWidget {
  const _Asking(this.rider, {super.key});
  final RiderModel rider;

  @override
  ConsumerState<_Asking> createState() => _AskingState();
}

class _AskingState extends ConsumerState<_Asking> with AdminBusy {
  String get _name => widget.rider.fullName.isEmpty
      ? context.s.admin.unknown
      : widget.rider.fullName;

  Future<void> _approve() async {
    final s = context.s.admin;
    final ok = await AppDialog.confirm(context,
        title: s.approveRiderTitle(_name),
        message: s.approveRiderMessage,
        confirmLabel: s.approve,
        icon: Icons.verified_rounded);
    if (!ok || !mounted) return;
    await runAction('approve',
        () => ref.read(adminActionsProvider).approveRider(widget.rider.id),
        success: s.riderApproved);
  }

  Future<void> _reject() async {
    final s = context.s.admin;
    final note =
        await showAdminNoteDialog(context, title: s.rejectRiderTitle(_name));
    if (note == null || !mounted) return;
    await runAction('reject',
        () => ref.read(adminActionsProvider).rejectRider(widget.rider.id, note),
        success: s.riderRejected);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final r = widget.rider;
    final refused = _refused(r);
    return AdminRow(
      title: _name,
      lines: [
        [
          if (r.phone?.isNotEmpty == true) AppFormat.phone(r.phone!),
          s.vehicle(r.vehicleType),
          if (r.vehicleNumber?.isNotEmpty == true) r.vehicleNumber!,
        ].join(' · '),
        refused
            ? s.rejectedNote(r.approvalNote!.trim())
            : AppFormat.timeAgo(context, r.createdAt),
      ],
      actions: AdminDecision(
        no: refused
            ? null
            : AppButton(
                label: s.reject,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.medium,
                isLoading: busy == 'reject',
                onPressed: isBusy ? null : _reject,
              ),
        yes: AppButton(
          label: s.approve,
          variant: refused ? AppButtonVariant.tonal : AppButtonVariant.primary,
          size: AppButtonSize.medium,
          isLoading: busy == 'approve',
          onPressed: isBusy ? null : _approve,
        ),
      ),
    );
  }
}
