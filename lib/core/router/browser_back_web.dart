import 'dart:async';
import 'dart:ui_web' as ui_web;

import 'page_history.dart';

/// Makes the browser's Back do what Back does on a phone. Call it before the
/// first `runApp`.
///
/// [closeTop] closes what lies over the page (a sheet, a question) or asks
/// before leaving it, and says whether there was anything of the kind.
void setUpBrowserBack(bool Function() closeTop) =>
    ui_web.urlStrategy = _AppHistory(closeTop);

class _AppHistory extends ui_web.HashUrlStrategy {
  _AppHistory(this._closeTop);

  final bool Function() _closeTop;
  final _history = PageHistory();

  Object? _state;

  /// Set while the browser carries out a step that this class asked for.
  Completer<void>? _stepping;
  Timer? _leaving;

  /// The browser steps a moment later, so what comes meanwhile has to wait.
  void _inTurn(void Function() action) {
    final stepping = _stepping;
    if (stepping == null) return action();
    stepping.future.then((_) => _inTurn(action));
  }

  void _step(int count) {
    final stepping = _stepping = Completer();
    super.go(count);
    Timer(const Duration(milliseconds: 500), () => _stepped(stepping));
  }

  void _stepped(Completer<void> stepping) {
    if (stepping.isCompleted) return;
    _stepping = null;
    stepping.complete();
  }

  @override
  void pushState(Object? state, String title, String url) => _inTurn(() {
        final next = PageEntry.from(state);
        if (next == null) return super.pushState(state, title, url);
        final back = _history.stepsBackTo(next);
        if (back != null) {
          _history.move(back);
          _state = state;
          return _step(back);
        }
        if (_history.isSwap(next)) return _replace(state, title, url);
        if (_history.isSwappedBelow(next)) {
          final below = _withoutTop(state! as Map);
          _replace(below, title, PageEntry.from(below)!.location);
        }
        super.pushState(state, title, url);
        _history.push(next);
        _state = state;
      });

  @override
  void replaceState(Object? state, String title, String url) =>
      _inTurn(() => _replace(state, title, url));

  void _replace(Object? state, String title, String url) {
    super.replaceState(state, title, url);
    final entry = PageEntry.from(state);
    if (entry == null) return;
    _history.replace(entry);
    _state = state;
  }

  Map<Object?, Object?> _withoutTop(Map<Object?, Object?> state) {
    final route = state['state']! as Map;
    final pages = route['imperativeMatches'] as List;
    return {
      'serialCount': _history.current!.serial,
      'state': {
        ...route,
        'imperativeMatches': pages.sublist(0, pages.length - 1),
      },
    };
  }

  @override
  void Function() addPopStateListener(ui_web.PopStateListener fn) =>
      super.addPopStateListener((state) => _onStep(state, fn));

  void _onStep(Object? state, ui_web.PopStateListener tellApp) {
    _leaving?.cancel();
    final entry = PageEntry.from(state);
    final stepping = _stepping;
    if (stepping != null) {
      _stepped(stepping);
      if (entry?.serial == _history.current?.serial) return;
    }
    if (entry == null || _history.current == null) return tellApp(state);

    final steps = _history.stepsTo(entry);
    if (steps < 0) {
      if (_closeTop()) return _step(-steps);
      if (entry.isStart) return _leave(steps);
    }
    _history.move(steps);
    _state = state;
    tellApp(state);
  }

  /// Only the start screen lies before the first page, so leave the website.
  /// With nothing to go back to, the page takes the place of the start screen.
  void _leave(int steps) {
    final page = _history.current!;
    final state = _state;
    _history.move(steps);
    super.go(-1);
    _leaving = Timer(const Duration(milliseconds: 400),
        () => _replace(state, 'flutter', page.location));
  }
}
