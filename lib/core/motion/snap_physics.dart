import 'dart:math' as math;
import 'package:flutter/widgets.dart';

/// Makes a sideways row stop with a card at its edge.
class SnapPhysics extends ScrollPhysics {
  const SnapPhysics({required this.step, super.parent});

  /// Width of one card with its gap.
  final double step;

  @override
  SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      SnapPhysics(step: step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
      ScrollMetrics position, double velocity) {
    final free = super.createBallisticSimulation(position, velocity);
    if (position.outOfRange ||
        (velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return free;
    }
    final tolerance = toleranceFor(position);
    final now = position.pixels / step;
    var card = (free?.x(10) ?? position.pixels) / step;
    // A light flick still moves one card.
    if (velocity < -tolerance.velocity) card = math.min(card, now - .5);
    if (velocity > tolerance.velocity) card = math.max(card, now + .5);
    final target = (card.roundToDouble() * step)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity,
        tolerance: tolerance);
  }

  @override
  bool get allowImplicitScrolling => false;
}
