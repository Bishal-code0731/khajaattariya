import 'package:flutter/material.dart';
import '../../core/l10n/s.dart';
import 'app_dialog.dart';

/// Asks before leaving a screen that has unsaved changes.
class UnsavedChangesGuard extends StatelessWidget {
  const UnsavedChangesGuard(
      {super.key, required this.dirty, required this.child});

  final bool dirty;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final c = context.s.common;
        final leave = await AppDialog.confirm(
          context,
          title: c.discardChangesTitle,
          message: c.discardChangesBody,
          confirmLabel: c.discard,
          cancelLabel: c.keepEditing,
          destructive: true,
          icon: Icons.edit_off_outlined,
        );
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: child,
    );
  }
}
