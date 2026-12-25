import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// A few short choices side by side, with the chosen one in green.
class SegmentedSwitch<T> extends StatelessWidget {
  const SegmentedSwitch({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Material(
        color: p.surfaceAlt,
        shape: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final MapEntry(key: option, value: label) in options.entries)
                Semantics(
                  button: true,
                  selected: option == value,
                  inMutuallyExclusiveGroup: true,
                  child: InkWell(
                    onTap: option == value ? null : () => onChanged(option),
                    customBorder: const StadiumBorder(),
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      constraints: const BoxConstraints(minHeight: 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: option == value ? p.brand : null,
                      ),
                      child: Text(label,
                          style: context.text.label.copyWith(
                              color: option == value ? p.onBrand : null)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
