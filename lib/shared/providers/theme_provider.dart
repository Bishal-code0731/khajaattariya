import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_provider.g.dart';

enum AppThemeMode { light, dark, system }

/// Light / dark / system appearance, remembered on the device.
@Riverpod(keepAlive: true)
class ThemeNotifier extends _$ThemeNotifier {
  ThemeNotifier([this._start = AppThemeMode.system]);

  /// What the user chose on this device, or the device's own setting.
  ThemeNotifier.saved(SharedPreferences prefs)
      : this(AppThemeMode.values.asNameMap()[prefs.getString(_prefsKey)] ??
            AppThemeMode.system);

  static const _prefsKey = 'app_theme_mode';
  final AppThemeMode _start;

  @override
  AppThemeMode build() => _start;

  Future<void> setTheme(AppThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, mode.name);
  }
}

extension AppThemeModeX on AppThemeMode {
  ThemeMode get flutterThemeMode {
    switch (this) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }
}
