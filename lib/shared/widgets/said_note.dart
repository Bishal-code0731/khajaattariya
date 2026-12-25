import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// What the customer wrote, in quotation marks on a warm band.
class SaidNote extends StatelessWidget {
  const SaidNote(this.note, {super.key});

  final String note;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: context.palette.accentSoft,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Text('“$note”', style: context.text.bodyLarge),
      );
}
