import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_language.g.dart';

enum AppLanguage {
  en('EN', 'English'),
  ne('ने', 'नेपाली');

  const AppLanguage(this.shortLabel, this.nativeName);
  final String shortLabel;
  final String nativeName;

  Locale get locale => Locale(name);
}

/// The app language (D-12).
@Riverpod(keepAlive: true)
class LanguageNotifier extends _$LanguageNotifier {
  LanguageNotifier([this._start = AppLanguage.en]);

  LanguageNotifier.saved(SharedPreferences prefs)
      : this(AppLanguage.values.asNameMap()[prefs.getString(_prefsKey)] ??
            AppLanguage.en);

  static const _prefsKey = 'app_language';
  final AppLanguage _start;

  @override
  AppLanguage build() => _start;

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, language.name);
  }

  Future<void> toggle() =>
      setLanguage(state == AppLanguage.en ? AppLanguage.ne : AppLanguage.en);
}
