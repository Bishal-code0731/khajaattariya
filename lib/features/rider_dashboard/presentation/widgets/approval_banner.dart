import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../rider/domain/models/rider_model.dart';

enum RiderApprovalState { notRegistered, pending, rejected, approved }

RiderApprovalState approvalStateOf(RiderModel? rider) {
  if (rider == null) return RiderApprovalState.notRegistered;
  if (rider.isApproved) return RiderApprovalState.approved;
  final note = rider.approvalNote?.trim() ?? '';
  return note.isEmpty
      ? RiderApprovalState.pending
      : RiderApprovalState.rejected;
}

/// Where the rider's registration stands and what to do about it.
class ApprovalBanner extends StatelessWidget {
  const ApprovalBanner({super.key, required this.rider, this.onOpenVehicle});

  final RiderModel? rider;

  /// Opens the vehicle page; left out when the banner is already on it.
  final VoidCallback? onOpenVehicle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final r = context.s.rider;
    final state = approvalStateOf(rider);
    final note = rider?.approvalNote?.trim() ?? '';
    final rejected = state == RiderApprovalState.rejected;
    final waiting = rejected || state == RiderApprovalState.pending;

    final (color, icon, title, body) = switch (state) {
      RiderApprovalState.notRegistered => (
          p.brandSoft,
          Icons.two_wheeler_rounded,
          r.notRegisteredTitle,
          r.notRegisteredBody
        ),
      RiderApprovalState.pending => (
          p.accentSoft,
          Icons.hourglass_top_rounded,
          r.approvalPendingTitle,
          r.approvalPendingBody
        ),
      RiderApprovalState.rejected => (
          p.errorSoft,
          Icons.error_outline_rounded,
          r.approvalRejectedTitle,
          r.approvalRejectedBody
        ),
      RiderApprovalState.approved => (
          p.brandSoft,
          Icons.check_rounded,
          r.approvedTitle,
          r.approvedBody
        ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: p.textPrimary),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(title, style: text.h2)),
          ]),
          const SizedBox(height: AppSpacing.xs),
          Text(body, style: text.bodyLarge),
          if (rejected) ...[
            const SizedBox(height: AppSpacing.md),
            Text(r.adminNote, style: text.label),
            Text('“$note”', style: text.bodyLarge),
          ],
          if (onOpenVehicle != null || waiting) ...[
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (onOpenVehicle != null)
                  AppButton(
                    label: state == RiderApprovalState.notRegistered
                        ? r.registerNow
                        : r.viewDetails,
                    onPressed: onOpenVehicle,
                    size: AppButtonSize.medium,
                    expand: false,
                  ),
                if (waiting)
                  AppButton(
                    label: context.s.ops.contactSupport,
                    onPressed: () => context.pushOnce(RouteNames.support),
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.medium,
                    expand: false,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
