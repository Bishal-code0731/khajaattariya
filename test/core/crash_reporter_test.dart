import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/utils/crash_reporter.dart';

void main() {
  test('crashes are collected only in release builds on phones', () {
    expect(CrashReporter.shouldCollect(isWeb: false, isDebug: false), isTrue);
    expect(CrashReporter.shouldCollect(isWeb: false, isDebug: true), isFalse);
    expect(CrashReporter.shouldCollect(isWeb: true, isDebug: false), isFalse);
  });

  test('reporting before start-up is a safe no-op', () {
    expect(CrashReporter.enabled, isFalse);
    CrashReporter.record(StateError('x'), StackTrace.current);
    CrashReporter.recordFlutterError(
        FlutterErrorDetails(exception: StateError('y')));
    CrashReporter.setUser('u1');
  });
}
