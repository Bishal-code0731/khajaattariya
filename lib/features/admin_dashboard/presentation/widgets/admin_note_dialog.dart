import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_prompt_dialog.dart';
import '../../../../core/utils/word_limit.dart';

/// Asks for a rejection reason (5 letters to 200 words).
Future<String?> showAdminNoteDialog(
  BuildContext context, {
  required String title,
  String? confirmLabel,
}) {
  final s = context.s.admin;
  return showAppPromptDialog(
    context,
    title: title,
    label: s.notePrompt,
    hint: s.noteHint,
    helper: s.noteHelper,
    confirmLabel: confirmLabel ?? s.reject,
    maxLines: 3,
    maxLength: shortNoteLetters,
    maxWords: noteWords,
    destructive: true,
    icon: Icons.block_rounded,
    validator:
        context.validators.note(s.notePrompt, min: 5, max: shortNoteLetters),
  );
}
