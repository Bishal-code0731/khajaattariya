import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';

enum CancelActor { customer, restaurant, admin }

class CancelReasonSheet extends StatefulWidget {
  const CancelReasonSheet(
      {super.key, required this.actor, this.decline = false});

  final CancelActor actor;

  final bool decline;

  static Future<String?> show(BuildContext context,
      {required CancelActor actor, bool decline = false}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (_) => CancelReasonSheet(actor: actor, decline: decline),
    );
  }

  @override
  State<CancelReasonSheet> createState() => _CancelReasonSheetState();
}

class _CancelReasonSheetState extends State<CancelReasonSheet> {
  static const _otherKey = "__other__";
  final _other = TextEditingController();
  String? _selected;
  bool _useOther = false;
  String? _error;

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  void _submit() {
    final s = context.s.ops;
    final reason = _useOther ? _other.text.trim() : _selected;
    if (reason == null || reason.isEmpty) {
      setState(() => _error = s.reasonRequired);
      return;
    }
    if (reason.length < 3) {
      setState(() => _error = s.reasonTooShort);
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final p = context.palette;
    final text = context.text;
    final reasons = switch (widget.actor) {
      CancelActor.customer => s.customerReasons,
      CancelActor.restaurant => s.restaurantReasons,
      CancelActor.admin => s.adminReasons,
    };

    Widget option(String label, {bool other = false}) => RadioListTile<String>(
          value: other ? _otherKey : label,
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: text.body),
        );

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.md,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(widget.decline ? s.rejectReasonTitle : s.cancelReasonTitle,
                style: text.h2),
            if (widget.actor != CancelActor.customer) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(s.cancelReasonHint, style: text.secondary),
            ],
            const SizedBox(height: AppSpacing.md),
            RadioGroup<String>(
              groupValue: _useOther ? _otherKey : _selected,
              onChanged: (v) => setState(() {
                _error = null;
                _useOther = v == _otherKey;
                if (!_useOther) _selected = v;
              }),
              child: Column(children: [
                for (final r in reasons) option(r),
                option(s.otherReason, other: true),
              ]),
            ),
            if (_useOther) ...[
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: s.otherReasonLabel,
                controller: _other,
                autofocus: true,
                maxLength: 200,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                liveRegion: true,
                child:
                    Text(_error!, style: text.caption.copyWith(color: p.error)),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label:
                  widget.decline ? s.declineOrderAction : s.cancelOrderAction,
              variant: AppButtonVariant.danger,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
