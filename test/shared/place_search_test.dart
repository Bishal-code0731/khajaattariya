import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/network/place_search.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/shared/providers/place_search_provider.dart';
import 'package:khaja_attariya/shared/widgets/location_pin_picker.dart';
import 'package:latlong2/latlong.dart';

const _body =
    '[{"lat":"28.7512","lon":"80.5931","display_name":"Attariya Chowk, Kailali"},'
    '{"lat":"bad","lon":"80.1","display_name":"Broken"},'
    '{"lat":"28.70","lon":"80.60","display_name":""}]';

class _FakeSearch implements PlaceSearch {
  _FakeSearch(this.results);
  final List<PlaceResult> results;
  final queries = <String>[];

  @override
  Future<List<PlaceResult>> search(String query,
      {String language = 'en'}) async {
    queries.add(query);
    return results;
  }
}

Future<void> _openPicker(WidgetTester tester, PlaceSearch search) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [placeSearchProvider.overrideWithValue(search)],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const LocationPinPickerScreen(),
    ),
  ));
  await tester.pump();
}

void main() {
  group('parsePlaces', () {
    test('keeps only results with a name and valid coordinates', () {
      final places = parsePlaces(_body);
      expect(places, hasLength(1));
      expect(places.single.name, 'Attariya Chowk, Kailali');
      expect(places.single.point, const LatLng(28.7512, 80.5931));
    });

    test('anything that is not a list gives no results', () {
      expect(parsePlaces('{"error":"x"}'), isEmpty);
    });
  });

  group('NominatimPlaceSearch', () {
    test('asks for places in Nepal near Attariya', () async {
      late Uri asked;
      final search = NominatimPlaceSearch(
        client: MockClient((request) async {
          asked = request.url;
          return http.Response(_body, 200);
        }),
      );
      final places = await search.search('  chowk ', language: 'ne');
      expect(places, hasLength(1));
      expect(asked.host, 'nominatim.openstreetmap.org');
      expect(asked.queryParameters['q'], 'chowk');
      expect(asked.queryParameters['countrycodes'], 'np');
      expect(asked.queryParameters['accept-language'], 'ne');
    });

    test('one-letter searches never reach the server', () async {
      var calls = 0;
      final search = NominatimPlaceSearch(
        client: MockClient((_) async {
          calls++;
          return http.Response('[]', 200);
        }),
      );
      expect(await search.search('a'), isEmpty);
      expect(calls, 0);
    });

    test('a server error is reported, not hidden as "no places"', () async {
      final search = NominatimPlaceSearch(
        client: MockClient((_) async => http.Response('busy', 429)),
      );
      expect(search.search('chowk'), throwsA(isA<http.ClientException>()));
    });
  });

  group('pin screen search', () {
    testWidgets('shows results and clears them after picking one',
        (tester) async {
      final fake = _FakeSearch(const [
        PlaceResult(name: 'Attariya Chowk', point: LatLng(28.75, 80.59)),
      ]);
      await _openPicker(tester, fake);

      await tester.enterText(find.byType(TextFormField), 'chowk');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(fake.queries, ['chowk']);
      expect(find.text('Attariya Chowk'), findsOneWidget);

      await tester.tap(find.text('Attariya Chowk'));
      await tester.pump();
      expect(find.text('Attariya Chowk'), findsNothing);
    });

    testWidgets('says so when nothing is found', (tester) async {
      await _openPicker(tester, _FakeSearch(const []));

      await tester.enterText(find.byType(TextFormField), 'nowhere');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(find.text(S.en.common.noPlacesFound), findsOneWidget);
    });
  });
}
