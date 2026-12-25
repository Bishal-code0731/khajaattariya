import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import '../../../../core/motion/reduced_motion.dart';
import '../../../../core/motion/snap_physics.dart';

/// Row of cards that slides sideways, by finger or mouse. The cards glide in
/// the first time the row is on the screen.
class SlideRow extends StatefulWidget {
  const SlideRow({
    super.key,
    required this.children,
    required this.cardWidth,
    required this.side,
    this.gap = 14,
    this.sameHeight = false,
    this.controller,
  });

  final List<Widget> children;
  final double cardWidth;

  /// Space before the first and after the last card.
  final double side;
  final double gap;

  /// All cards as tall as the tallest.
  final bool sameHeight;
  final ScrollController? controller;

  @override
  State<SlideRow> createState() => _SlideRowState();
}

class _SlideRowState extends State<SlideRow>
    with SingleTickerProviderStateMixin {
  late final _enter = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));
  ScrollPosition? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page?.removeListener(_startWhenSeen);
    if (reducedMotion(context)) _enter.value = 1;
    if (_enter.value > 0) return;
    _page = Scrollable.maybeOf(context)?.position?..addListener(_startWhenSeen);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startWhenSeen());
  }

  void _startWhenSeen() {
    if (!mounted || _enter.value > 0 || _enter.isAnimating) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.sizeOf(context).height * .95) return;
    _page?.removeListener(_startWhenSeen);
    _enter.forward();
  }

  @override
  void dispose() {
    _page?.removeListener(_startWhenSeen);
    _enter.dispose();
    super.dispose();
  }

  Widget _gliding(int index, Widget child) {
    final start = math.min(index, 5) * .08;
    final curve = Interval(start, start + .6, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: _enter,
      child: child,
      builder: (_, child) {
        final t = curve.transform(_enter.value);
        return Opacity(
          opacity: t,
          alwaysIncludeSemantics: true,
          child: Transform.translate(
              offset: Offset(70 * (1 - t), 0), child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: widget.sameHeight
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      spacing: widget.gap,
      children: [
        for (final (i, card) in widget.children.indexed)
          _gliding(i, SizedBox(width: widget.cardWidth, child: card)),
      ],
    );
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: false, dragDevices: PointerDeviceKind.values.toSet()),
      child: SingleChildScrollView(
        controller: widget.controller,
        scrollDirection: Axis.horizontal,
        physics: SnapPhysics(step: widget.cardWidth + widget.gap),
        padding: EdgeInsets.symmetric(horizontal: widget.side),
        child: widget.sameHeight ? IntrinsicHeight(child: row) : row,
      ),
    );
  }
}
