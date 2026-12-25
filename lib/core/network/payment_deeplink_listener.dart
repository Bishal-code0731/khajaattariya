import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/app_logger.dart';

typedef KhaltiReturnHandler = void Function(String pidx);

/// Receives the link Khalti opens after a payment. The payment screen handles
/// it while it is open; otherwise the app-wide handler does.
class PaymentDeepLinkListener {
  PaymentDeepLinkListener({Stream<Uri>? links})
      : _links = links ?? AppLinks().uriLinkStream;

  final Stream<Uri> _links;
  StreamSubscription<Uri>? _sub;
  KhaltiReturnHandler? _screen;
  Uri? _lastUri;
  DateTime? _lastAt;

  /// The stream also delivers the link that opened the app.
  void listen(KhaltiReturnHandler appHandler) {
    _sub ??= _links.listen((uri) {
      final pidx = khaltiPidx(uri);
      if (pidx == null) return;
      final now = DateTime.now();
      final repeated = uri == _lastUri &&
          now.difference(_lastAt!) < const Duration(seconds: 3);
      if (repeated) return;
      _lastUri = uri;
      _lastAt = now;
      AppLogger.info('paymentDeepLink', 'khalti return received');
      (_screen ?? appHandler)(pidx);
    }, onError: (Object e) {
      AppLogger.warning('paymentDeepLink', 'uriLinkStream error: $e');
    });
  }

  void attach(KhaltiReturnHandler screen) => _screen = screen;

  void detach(KhaltiReturnHandler screen) {
    if (_screen == screen) _screen = null;
  }

  void dispose() => _sub?.cancel();
}

String? khaltiPidx(Uri uri) {
  if (uri.scheme != 'khajaattariya' || uri.host != 'payment') return null;
  final pidx = uri.queryParameters['pidx'];
  return pidx == null || pidx.isEmpty ? null : pidx;
}

final paymentDeepLinkListenerProvider =
    Provider<PaymentDeepLinkListener>((ref) {
  final listener = PaymentDeepLinkListener();
  ref.onDispose(listener.dispose);
  return listener;
});
