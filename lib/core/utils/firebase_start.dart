import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Done when Firebase has started or has given up. The website starts it after
/// its first page, so whoever needs Firebase waits for this.
final firebaseReadyProvider = Provider<Future<void>>((_) => Future.value());
