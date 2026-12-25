import 'package:flutter/material.dart';
import '../../../../shared/widgets/app_button.dart';

/// Main button of the rider pages, tall enough to hit with gloves on.
class TallButton extends StatelessWidget {
  const TallButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.soft = false,
    this.isLoading = false,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool soft;
  final bool isLoading;
  final double height;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: AppButton(
          label: label,
          leadingIcon: icon,
          variant: soft ? AppButtonVariant.tonal : AppButtonVariant.primary,
          isLoading: isLoading,
          onPressed: onPressed,
        ),
      );
}
