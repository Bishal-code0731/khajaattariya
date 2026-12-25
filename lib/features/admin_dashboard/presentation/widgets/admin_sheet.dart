import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/phone_call.dart';

/// Details of one restaurant or person: from the bottom on a phone, in the
/// middle of a bigger screen.
Future<void> showAdminSheet(BuildContext context, Widget child) {
  final body = SingleChildScrollView(child: child);
  if (!Responsive.isPhone(context)) {
    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: body,
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => SafeArea(top: false, child: body),
  );
}

class AdminSheetBody extends StatelessWidget {
  const AdminSheetBody({
    super.key,
    this.picture,
    required this.name,
    this.lines = const [],
    this.phone,
    this.children = const [],
  });

  final Widget? picture;
  final String name;
  final List<String> lines;
  final String? phone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final number = phone?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
          AppSpacing.sm, AppSpacing.screenHorizontal, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (picture != null) ...[
                picture!,
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: Text(name, style: text.h2)),
                    for (final line in lines)
                      if (line.trim().isNotEmpty)
                        Text(line, style: text.secondary),
                  ],
                ),
              ),
            ],
          ),
          if (number.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: '${context.s.common.call} ${AppFormat.phone(number)}',
              variant: AppButtonVariant.tonal,
              size: AppButtonSize.medium,
              leadingIcon: Icons.call_outlined,
              onPressed: () => callPhoneNumber(context, number),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          ...children,
        ],
      ),
    );
  }
}

/// "Cash in hand … Rs 1,250" in a sheet.
class AdminFact extends StatelessWidget {
  const AdminFact(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.md,
          children: [
            Text(label, style: context.text.secondary),
            Text(value, style: context.text.label),
          ],
        ),
      );
}

/// A yes or no setting in a sheet.
class AdminSwitch extends StatelessWidget {
  const AdminSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label, style: context.text.bodyLarge),
        value: value,
        onChanged: onChanged,
      );
}
