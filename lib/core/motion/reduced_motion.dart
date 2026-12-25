import 'package:flutter/widgets.dart';

/// True when the phone asks for less motion (Android and iOS use different flags).
bool reducedMotion(BuildContext context) {
  final f = View.of(context).platformDispatcher.accessibilityFeatures;
  return (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
      f.disableAnimations ||
      f.reduceMotion;
}
