import 'package:flutter/foundation.dart';

@immutable
class PageEntry {
  const PageEntry(this.serial, this.pages);

  /// Null for an entry the app's router didn't write.
  static PageEntry? from(Object? raw) {
    if (raw is! Map || raw['serialCount'] is! num) return null;
    final state = raw['state'];
    if (state is! Map || state['location'] is! String) return null;
    return PageEntry((raw['serialCount'] as num).toInt(), [
      state['location'] as String,
      for (final page in (state['imperativeMatches'] as List?) ?? const [])
        if (page is Map) '${page['location']} ${page['pageKey']}',
    ]);
  }

  final int serial;

  /// The open pages, from the bottom one to the one on top.
  final List<String> pages;

  String get location => pages.last.split(' ').first;

  bool get isStart => pages.length == 1 && pages.first == '/';

  List<String> get _below => pages.sublist(0, pages.length - 1);
}

/// The browser's history as far as the app made it.
///
/// Going back in the app closes the top page. For the browser that is one more
/// page, so its Back would open the closed page again. This finds out when a
/// "new" page is really an earlier one.
class PageHistory {
  final List<PageEntry> _entries = [];
  int _at = -1;

  PageEntry? get current => _at < 0 ? null : _entries[_at];

  /// Steps to the earlier entry that shows [next], when the top page closed.
  int? stepsBackTo(PageEntry next) {
    final page = current;
    if (page == null || !listEquals(next.pages, page._below)) return null;
    for (var i = _at - 1; i >= 0; i--) {
      if (listEquals(_entries[i].pages, next.pages)) return i - _at;
    }
    return null;
  }

  /// Whether [next] took the place of the top page, over the same pages.
  bool isSwap(PageEntry next) {
    final page = current;
    return page != null &&
        next.pages.length > 1 &&
        next.pages.length == page.pages.length &&
        listEquals(next._below, page._below);
  }

  /// Whether the top page made way for another one, with [next] opened on it.
  bool isSwappedBelow(PageEntry next) {
    final page = current;
    if (page == null || next.pages.length != page.pages.length + 1) {
      return false;
    }
    final below = next._below;
    return !listEquals(below, page.pages) &&
        listEquals(below.sublist(0, below.length - 1), page._below);
  }

  void push(PageEntry entry) {
    _entries
      ..removeRange(_at + 1, _entries.length)
      ..add(entry);
    _at++;
  }

  void replace(PageEntry entry) {
    if (_at < 0) return push(entry);
    _entries[_at] = entry;
  }

  void move(int steps) => _at += steps;

  int stepsTo(PageEntry entry) {
    final known = _entries.indexWhere((e) => e.serial == entry.serial);
    if (known >= 0) return known - _at;
    // From before the page was reloaded.
    final later = _entries.indexWhere((e) => e.serial > entry.serial);
    final i = later < 0 ? _entries.length : later;
    _entries.insert(i, entry);
    if (i <= _at) _at++;
    return i - _at;
  }
}
