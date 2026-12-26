import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/cache/keep_stream.dart';

void main() {
  late int loads;
  late StreamController<int> server;
  late ProviderContainer container;

  final orders = StreamProvider.autoDispose<int>((ref) {
    loads++;
    server = StreamController<int>();
    return ref.keepStream(server.stream);
  });

  setUp(() {
    loads = 0;
    container = ProviderContainer();
  });
  tearDown(() => container.dispose());

  Future<void> visit(WidgetTester tester, void Function() whileOpen) async {
    final screen = container.listen(orders, (_, __) {});
    whileOpen();
    await tester.pump();
    screen.close();
    await tester.pump();
  }

  testWidgets('going back to a screen shows its data at once', (tester) async {
    await visit(tester, () => server.add(1));
    await tester.pump(const Duration(minutes: 4));
    server.add(2);
    await tester.pump();
    await visit(tester, () {
      expect(container.read(orders).valueOrNull, 2);
    });
    expect(loads, 1);
    await tester.pump(const Duration(minutes: 6));
  });

  testWidgets('nothing is kept for long after the last visit', (tester) async {
    await visit(tester, () => server.add(1));
    await tester.pump(const Duration(minutes: 6));
    expect(server.hasListener, isFalse);
    await visit(tester, () {});
    expect(loads, 2);
    await tester.pump(const Duration(minutes: 6));
  });

  testWidgets('an error is not kept', (tester) async {
    await visit(tester, () => server.addError('offline'));
    await tester.pump(const Duration(seconds: 1));
    await visit(tester, () {});
    expect(loads, 2);
    await tester.pump(const Duration(minutes: 6));
  });
}
