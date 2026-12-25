import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// One jump target in the sticky bar (a menu section, Reviews or Info).
class MenuJumpTarget {
  const MenuJumpTarget({required this.id, required this.label});
  final String id;
  final String label;
}

class MenuSectionBar extends StatefulWidget {
  const MenuSectionBar({
    super.key,
    required this.targets,
    required this.activeId,
    required this.vegOnly,
    required this.onVegOnlyChanged,
    required this.onJump,
  });

  final List<MenuJumpTarget> targets;
  final String? activeId;
  final bool vegOnly;
  final ValueChanged<bool> onVegOnlyChanged;
  final ValueChanged<String> onJump;

  @override
  State<MenuSectionBar> createState() => _MenuSectionBarState();
}

class _MenuSectionBarState extends State<MenuSectionBar> {
  final _keys = <String, GlobalKey>{};

  @override
  void didUpdateWidget(covariant MenuSectionBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeId != widget.activeId && widget.activeId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final ctx = _keys[widget.activeId]?.currentContext;
        if (ctx == null || !mounted) return;
        await Scrollable.ensureVisible(ctx,
            duration: AppMotion.normal,
            curve: AppMotion.curve,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
        if (!ctx.mounted) return;
        await Scrollable.ensureVisible(ctx,
            duration: AppMotion.normal,
            curve: AppMotion.curve,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.customer;
    final text = context.text;

    Widget tab(MenuJumpTarget target) {
      final active = target.id == widget.activeId;
      return Semantics(
        key: _keys.putIfAbsent(target.id, () => GlobalKey()),
        button: true,
        selected: active,
        child: InkWell(
          onTap: () => widget.onJump(target.id),
          child: Container(
            constraints:
                const BoxConstraints(minWidth: AppSpacing.minTouchTarget),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                      width: 3, color: active ? p.brand : Colors.transparent),
                ),
              ),
              child: Align(
                widthFactor: 1,
                child: Text(target.label,
                    style: text.h3
                        .copyWith(color: active ? null : p.textSecondary)),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: Semantics(
            container: true,
            label: s.jumpToSection,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final t in widget.targets) tab(t)],
              ),
            ),
          ),
        ),
        _VegSwitch(value: widget.vegOnly, onChanged: widget.onVegOnlyChanged),
      ],
    );
  }
}

/// "Veg": green text that turns into a soft green pill while it is on.
class _VegSwitch extends StatelessWidget {
  const _VegSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.customer;
    return Semantics(
      toggled: value,
      label: s.vegOnly,
      excludeSemantics: true,
      child: Tooltip(
        message: s.vegOnly,
        child: TextButton(
          onPressed: () => onChanged(!value),
          style: TextButton.styleFrom(
            foregroundColor: p.brand,
            backgroundColor: value ? p.brandSoft : null,
            textStyle: context.text.labelLarge,
            minimumSize: const Size(AppSpacing.minTouchTarget, 40),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value) ...[
                const Icon(Icons.check_rounded, size: 18),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(s.vegShort),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pins [MenuSectionBar] below the collapsed hero bar.
class MenuSectionBarDelegate extends SliverPersistentHeaderDelegate {
  MenuSectionBarDelegate(
      {required this.child,
      required this.extent,
      required this.background,
      required this.border});

  final Widget child;
  final double extent;
  final Color background;
  final Color border;

  @override
  double get minExtent => extent;
  @override
  double get maxExtent => extent;

  @override
  Widget build(
          BuildContext context, double shrinkOffset, bool overlapsContent) =>
      DecoratedBox(
        decoration: BoxDecoration(
            color: background,
            border: Border(bottom: BorderSide(color: border))),
        child: child,
      );

  @override
  bool shouldRebuild(MenuSectionBarDelegate old) =>
      old.child != child ||
      old.extent != extent ||
      old.background != background ||
      old.border != border;
}
