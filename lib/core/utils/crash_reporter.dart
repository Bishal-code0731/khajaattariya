import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashReporter {
  CrashReporter._();

  static bool _enabled = false;

  static bool get enabled => _enabled;

  static bool shouldCollect({required bool isWeb, required bool isDebug}) =>
      !isWeb && !isDebug;

  static Future<void> init() async {
    if (kIsWeb) return;
    final collect = shouldCollect(isWeb: kIsWeb, isDebug: kDebugMode);
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(collect);
    _enabled = collect;
  }

  static void recordFlutterError(FlutterErrorDetails details) {
    if (!_enabled) return;
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  }

  static void record(Object error, StackTrace? stack, {bool fatal = false}) {
    if (!_enabled) return;
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);
  }

  static void setUser(String? userId) {
    if (!_enabled) return;
    FirebaseCrashlytics.instance.setUserIdentifier(userId ?? '');
  }
}
