import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/account_row.dart';
import '../../../../shared/widgets/phone_call.dart';

/// Rows that reach the office. [phone] is null when no number is set.
List<Widget> officeRows(BuildContext context, String? phone) => [
      if (phone != null)
        AccountRow(
            title: context.s.rider.callOffice,
            onTap: () => callPhoneNumber(context, phone)),
      AccountRow(
          title: context.s.rider.sendMessage,
          onTap: () {
            Navigator.of(context).pop();
            context.pushOnce(RouteNames.support);
          }),
    ];

Future<void> showOfficeHelp(BuildContext context, String phone) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
                  AppSpacing.screenHorizontal, AppSpacing.md),
              child: Text(context.s.account.help, style: context.text.h1),
            ),
            ...officeRows(context, phone),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
