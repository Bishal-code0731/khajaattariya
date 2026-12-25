import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../rider/application/rider_provider.dart';
import '../../rider/domain/models/rider_model.dart';
import 'widgets/approval_banner.dart';
import 'widgets/vehicle_form.dart';
import 'widgets/waiting_tab.dart';

/// Register a vehicle, or see it and where its approval stands.
class VehiclePage extends ConsumerStatefulWidget {
  const VehiclePage({super.key, required this.riderId, this.phone});

  final String riderId;
  final String? phone;

  @override
  ConsumerState<VehiclePage> createState() => _VehiclePageState();
}

class _VehiclePageState extends ConsumerState<VehiclePage> {
  static const _width = 600.0;

  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final r = context.s.rider;
    final rider = ref.watch(riderProfileProvider(widget.riderId));
    return Scaffold(
      appBar:
          AppTopBar(title: r.vehicleTitle, large: true, contentWidth: _width),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _width),
          child: RefreshIndicator(
            onRefresh: () => ref
                .refresh(riderProfileProvider(widget.riderId).future)
                .then<void>((_) {}, onError: (_) {}),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
                  AppSpacing.sm, AppSpacing.screenHorizontal, AppSpacing.xxl),
              children: rider.when(
                skipLoadingOnReload: true,
                loading: () => const [
                  RiderSkeleton(heights: [120, 160])
                ],
                error: (e, _) => [
                  AppErrorState(
                    message: r.profileLoadError,
                    error: e,
                    onRetry: () =>
                        ref.invalidate(riderProfileProvider(widget.riderId)),
                  )
                ],
                data: (rider) =>
                    rider == null ? _register(context) : _vehicle(rider),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _register(BuildContext context) => [
        Text(context.s.rider.registerTitle, style: context.text.h2),
        const SizedBox(height: AppSpacing.xs),
        Text(context.s.rider.registerBody, style: context.text.bodyLarge),
        const SizedBox(height: AppSpacing.xl),
        VehicleForm(riderId: widget.riderId),
      ];

  List<Widget> _vehicle(RiderModel rider) {
    final canEdit = !rider.isApproved;
    return [
      ApprovalBanner(rider: rider),
      const SizedBox(height: AppSpacing.xl),
      if (_editing && canEdit)
        VehicleForm(
          riderId: widget.riderId,
          initialType: rider.vehicleType,
          initialNumber: rider.vehicleNumber,
          isUpdate: true,
          onDone: () => setState(() => _editing = false),
        )
      else ...[
        _Details(rider: rider, phone: widget.phone ?? rider.phone),
        if (canEdit) ...[
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: context.s.rider.editVehicle,
            variant: AppButtonVariant.tonal,
            onPressed: () => setState(() => _editing = true),
          ),
        ],
      ],
    ];
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.rider, required this.phone});

  final RiderModel rider;
  final String? phone;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final r = context.s.rider;
    final number = rider.vehicleNumber?.trim() ?? '';
    final tel = phone?.trim() ?? '';
    final rows = [
      (r.vehicleType, r.vehicleTypeLabel(rider.vehicleType)),
      (r.vehicleNumber, number.isEmpty ? r.notAdded : number),
      (
        context.s.common.fieldPhone,
        tel.isEmpty ? r.notAdded : AppFormat.phone(tel)
      ),
    ];
    return Column(
      children: [
        for (final (i, (label, value)) in rows.indexed)
          Container(
            decoration: BoxDecoration(
                border:
                    i == 0 ? null : Border(top: BorderSide(color: p.border))),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Row(children: [
              Expanded(child: Text(label, style: text.secondary)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                  child: Text(value, textAlign: TextAlign.end, style: text.h3)),
            ]),
          ),
      ],
    );
  }
}
