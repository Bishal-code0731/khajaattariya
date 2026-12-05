import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SecureScreen {
  SecureScreen._();

  static const _channel = MethodChannel('khaja/secure_screen');

  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> enable() => _call('enable');

  static Future<void> disable() => _call('disable');

  static Future<void> _call(String method) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>(method);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}
