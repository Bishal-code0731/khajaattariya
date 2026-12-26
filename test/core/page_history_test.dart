import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaja_attariya/core/router/app_router.dart';
import 'package:khaja_attariya/core/router/page_history.dart';

/// The browser entry the app writes for these open pages, bottom one first.
PageEntry _entry(int serial, List<String> pages) => PageEntry.from({
      'serialCount': serial.toDouble(),
      'state': {
        'location': pages.first,
        'imperativeMatches': [
          for (final page in pages.skip(1)) {'location': page, 'pageKey': page},
        ],
      },
    })!;

PageHistory _visited(List<List<String>> all) {
  final history = PageHistory();
  for (final (i, pages) in all.indexed) {
    history.push(_entry(i, pages));
  }
  return history;
}

void main() {
  group('the browser history', () {
    test('a page closed with the arrow is one step back, not a new page', () {
      final history = _visited([
        ['/'],
        ['/home'],
        ['/home', '/restaurant/1'],
      ]);
      expect(history.stepsBackTo(_entry(3, ['/home'])), -1);
      expect(
          history.stepsBackTo(_entry(3, ['/home', '/restaurant/1', '/cart'])),
          isNull);
      expect(history.stepsBackTo(_entry(3, ['/offers'])), isNull);
    });

    test('after a step back, the arrow and a new page still work', () {
      final history = _visited([
        ['/home'],
        ['/home', '/orders'],
        ['/home', '/orders', '/order-detail/1'],
      ])
        ..move(-1);
      expect(history.stepsBackTo(_entry(3, ['/home'])), -1);
      history.push(_entry(3, ['/home', '/orders', '/order-detail/2']));
      expect(history.stepsBackTo(_entry(4, ['/home', '/orders'])), -1);
      expect(history.stepsTo(_entry(0, ['/home'])), -2);
    });

    test('a page that takes the place of another isn\'t a new step', () {
      final history = _visited([
        ['/home'],
        ['/home', '/orders'],
      ]);
      expect(history.isSwap(_entry(2, ['/home', '/profile'])), isTrue);
      expect(history.isSwap(_entry(2, ['/home', '/orders', '/x'])), isFalse);
      expect(history.isSwap(_entry(2, ['/offers', '/profile'])), isFalse);
      history.move(-1);
      expect(history.isSwap(_entry(2, ['/offers'])), isFalse);
    });

    test('the order that takes the place of the cart is noticed', () {
      final history = _visited([
        ['/home'],
        ['/home', '/cart'],
      ]);
      expect(
          history.isSwappedBelow(
              _entry(2, ['/home', '/order-detail/1', '/payment'])),
          isTrue);
      expect(history.isSwappedBelow(_entry(2, ['/home', '/cart', '/login'])),
          isFalse);
      expect(history.isSwappedBelow(_entry(2, ['/home', '/orders'])), isFalse);
    });

    test('entries from before a reload are found by their number', () {
      final history = PageHistory()..push(_entry(5, ['/home', '/cart']));
      expect(history.stepsTo(_entry(3, ['/home'])), -1);
      expect(history.stepsTo(_entry(7, ['/offers'])), 1);
      expect(history.stepsTo(_entry(5, ['/home', '/cart'])), 0);
    });

    test('what others wrote is left alone', () {
      expect(PageEntry.from(null), isNull);
      expect(PageEntry.from({'flutter': true}), isNull);
      expect(PageEntry.from({'serialCount': 1, 'state': null}), isNull);
      expect(_entry(0, ['/']).isStart, isTrue);
      expect(_entry(0, ['/home']).isStart, isFalse);
      expect(_entry(0, ['/home', '/restaurant/1']).location, '/restaurant/1');
    });
  });

  group('the browser Back', () {
    late GoRouter router;
    var asked = 0;

    Future<void> open(WidgetTester tester) async {
      asked = 0;
      router = GoRouter(routes: [
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('home'))),
        GoRoute(
            path: '/menu',
            builder: (_, __) => const Scaffold(body: Text('menu'))),
        GoRoute(
            path: '/form',
            builder: (_, __) => PopScope(
                canPop: false,
                onPopInvokedWithResult: (_, __) => asked++,
                child: const Scaffold(body: Text('form')))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    }

    testWidgets('leaves a plain page', (tester) async {
      await open(tester);
      expect(closeTopOf(router), isFalse);
      router.push('/menu');
      await tester.pumpAndSettle();
      expect(closeTopOf(router), isFalse);
      expect(find.text('menu'), findsOneWidget);
    });

    testWidgets('closes an open sheet and keeps the page', (tester) async {
      await open(tester);
      router.push('/menu');
      await tester.pumpAndSettle();
      showModalBottomSheet<void>(
          context: tester.element(find.text('menu')),
          builder: (_) => const Text('options'));
      await tester.pumpAndSettle();
      expect(closeTopOf(router), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('options'), findsNothing);
      expect(find.text('menu'), findsOneWidget);
    });

    testWidgets('lets a page with unsaved changes ask', (tester) async {
      await open(tester);
      router.push('/form');
      await tester.pumpAndSettle();
      expect(closeTopOf(router), isTrue);
      await tester.pumpAndSettle();
      expect(asked, 1);
      expect(find.text('form'), findsOneWidget);
    });
  });
}
