import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

extension KeepStream on Ref {
  /// Keeps live data for a while after its last screen closed, so that going
  /// back to the screen shows it at once instead of loading it again.
  Stream<T> keepStream<T>(Stream<T> data,
      {Duration time = const Duration(minutes: 5)}) {
    final link = keepAlive();
    Timer? timer;
    onCancel(() {
      // Comes more than once when several listeners stop.
      timer?.cancel();
      timer = Timer(time, link.close);
    });
    onResume(() => timer?.cancel());
    onDispose(() => timer?.cancel());
    return data.handleError((Object error, StackTrace stack) {
      link.close();
      Error.throwWithStackTrace(error, stack);
    });
  }
}
