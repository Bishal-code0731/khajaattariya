import 'package:flutter/material.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';

/// The one amount a page is about.
class BigAmount extends StatelessWidget {
  const BigAmount(this.amount, {super.key});

  final double amount;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(AppFormat.money(context, amount),
            style: context.text.h1.copyWith(
                fontSize: 34,
                height: 1.25,
                fontFeatures: const [FontFeature.tabularFigures()])),
      );
}
