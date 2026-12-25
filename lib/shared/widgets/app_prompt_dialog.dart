import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/l10n/s.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import 'app_button.dart';
import 'app_text_field.dart';

/// Asks for one value in a dialog; returns the text (trimmed unless [password]), or null if cancelled.
Future<String?> showAppPromptDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String confirmLabel,
  String? message,
  String? hint,
  String? helper,
  String? initialValue,
  FieldValidator? validator,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
  int maxLines = 1,
  int? maxLength,
  int? maxWords,
  bool destructive = false,
  bool password = false,
  IconData? icon,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _PromptDialog(
      title: title,
      label: label,
      confirmLabel: confirmLabel,
      message: message,
      hint: hint,
      helper: helper,
      initialValue: initialValue,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      maxLength: maxLength,
      maxWords: maxWords,
      destructive: destructive,
      password: password,
      icon: icon,
    ),
  );
}

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({
    required this.title,
    required this.label,
    required this.confirmLabel,
    this.message,
    this.hint,
    this.helper,
    this.initialValue,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    required this.maxLines,
    this.maxLength,
    this.maxWords,
    required this.destructive,
    required this.password,
    this.icon,
  });

  final String title;
  final String label;
  final String confirmLabel;
  final String? message;
  final String? hint;
  final String? helper;
  final String? initialValue;
  final FieldValidator? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int? maxLength;
  final int? maxWords;
  final bool destructive;
  final bool password;
  final IconData? icon;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context)
        .pop(widget.password ? _controller.text : _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final icon = widget.icon;
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxFormWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: widget.destructive ? p.errorSoft : p.brandSoft,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd)),
                    child: Icon(icon,
                        color: widget.destructive ? p.error : p.brand),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text(widget.title, style: context.text.h2),
                if (widget.message != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(widget.message!, style: context.text.secondary),
                ],
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: widget.label,
                  hint: widget.hint,
                  helper: widget.helper,
                  controller: _controller,
                  autofocus: true,
                  isPassword: widget.password,
                  onSubmitted: (_) => _submit(),
                  maxLines: widget.maxLines,
                  maxLength: widget.maxLength,
                  maxWords: widget.maxWords,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  textCapitalization: widget.maxLines > 1
                      ? TextCapitalization.sentences
                      : TextCapitalization.none,
                  validator: widget.validator,
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.end,
                  children: [
                    AppButton(
                      label: context.s.common.cancel,
                      variant: AppButtonVariant.outline,
                      size: AppButtonSize.medium,
                      expand: false,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    AppButton(
                      label: widget.confirmLabel,
                      variant: widget.destructive
                          ? AppButtonVariant.danger
                          : AppButtonVariant.primary,
                      size: AppButtonSize.medium,
                      expand: false,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
