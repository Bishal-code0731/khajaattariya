import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../auth/presentation/biometric_actions.dart';
import '../../../rider/application/rider_cash_providers.dart';
import '../../../rider/domain/entities/cash_entry.dart';
import '../../../../core/utils/word_limit.dart';

/// Cash already handed in that the office has not confirmed yet.
double waitingToBeConfirmed(List<CashEntry> ledger) => ledger
    .where((e) => !e.isCollected && e.status == CashEntryStatus.pending)
    .fold(0, (sum, e) => sum + e.amount);

/// "Hand over cash": the rider says how much went to the office.
Future<void> showSettlementSheet(BuildContext context, String riderId) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _SettlementForm(riderId: riderId),
  );
  if ((sent ?? false) && context.mounted) {
    AppSnackbar.success(context, context.s.rider.settleSuccess);
  }
}

class _SettlementForm extends ConsumerStatefulWidget {
  const _SettlementForm({required this.riderId});

  final String riderId;

  @override
  ConsumerState<_SettlementForm> createState() => _SettlementFormState();
}

class _SettlementFormState extends ConsumerState<_SettlementForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value, double max) {
    final r = context.s.rider;
    final base = context.validators.nonNegative(r.settleAmount)(value);
    if (base != null) return base;
    final n = double.parse(value!.trim());
    if (n <= 0) return r.amountMustBePositive;
    if (n > max) return r.settleAmountHelper(AppFormat.money(context, max));
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!await confirmIdentity(context, ref) || !mounted) return;
    final ok = await ref.read(settlementRequestProvider.notifier).submit(
          riderId: widget.riderId,
          amount: double.parse(_amountCtrl.text.trim()),
          note: _noteCtrl.text,
        );
    if (!mounted) return;
    ok
        ? Navigator.of(context).pop(true)
        : AppSnackbar.error(context, ref.read(settlementRequestProvider).error);
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final r = context.s.rider;
    final isLoading = ref.watch(settlementRequestProvider).isLoading;
    final held =
        ref.watch(riderCashBalanceProvider(widget.riderId)).valueOrNull ?? 0;
    final waiting = waitingToBeConfirmed(
        ref.watch(riderCashLedgerProvider(widget.riderId)).valueOrNull ??
            const []);
    final max = held > waiting ? held - waiting : 0.0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            0,
            AppSpacing.screenHorizontal,
            AppSpacing.xl + MediaQuery.viewInsetsOf(context).bottom),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(r.settleTitle, style: text.h1),
              const SizedBox(height: AppSpacing.xs),
              Text(max > 0 ? r.settleBody : r.nothingToSettle,
                  style: text.secondary),
              if (max == 0 && waiting > 0)
                Text(r.pendingSettlement(AppFormat.money(context, waiting)),
                    style: text.secondary),
              if (max > 0) ...[
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: r.settleAmount,
                  controller: _amountCtrl,
                  helper: r.settleAmountHelper(AppFormat.money(context, max)),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))
                  ],
                  validator: (v) => _validateAmount(v, max),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: r.settleNote,
                  hint: r.settleNoteHint,
                  controller: _noteCtrl,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: noteLetters,
                  maxWords: noteWords,
                  textInputAction: TextInputAction.done,
                  validator: context.validators
                      .note(r.settleNoteField, optional: true),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: r.settleSubmit,
                  isLoading: isLoading,
                  onPressed: isLoading ? null : _submit,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
