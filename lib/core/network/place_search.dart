import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class PlaceResult {
  const PlaceResult({required this.name, required this.point});

  final String name;
  final LatLng point;
}

abstract class PlaceSearch {
  Future<List<PlaceResult>> search(String query, {String language = 'en'});
}

// OpenStreetMap Nominatim: at most one request per second, searched only on
// submit (no type-ahead), per https://operations.osmfoundation.org/policies/nominatim/
class NominatimPlaceSearch implements PlaceSearch {
  NominatimPlaceSearch({http.Client? client, DateTime Function()? clock})
      : _client = client ?? http.Client(),
        _clock = clock ?? DateTime.now;

  final http.Client _client;
  final DateTime Function() _clock;
  DateTime? _last;

  static const minGap = Duration(seconds: 1);
  static const _viewbox = '80.30,29.10,81.20,28.40';

  @override
  Future<List<PlaceResult>> search(String query,
      {String language = 'en'}) async {
    final q = query.trim();
    if (q.length < 2) return const [];

    final last = _last;
    if (last != null) {
      final wait = minGap - _clock().difference(last);
      if (wait > Duration.zero) await Future.delayed(wait);
    }
    _last = _clock();

    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': q,
      'format': 'jsonv2',
      'limit': '6',
      'countrycodes': 'np',
      'viewbox': _viewbox,
      'accept-language': language,
    });
    final response = await _client.get(uri, headers: {
      if (!kIsWeb) 'User-Agent': 'KhajaAttariya/1.0 (com.khajaattariya)',
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw http.ClientException('place search ${response.statusCode}', uri);
    }
    return parsePlaces(response.body);
  }
}

List<PlaceResult> parsePlaces(String body) {
  final data = jsonDecode(body);
  if (data is! List) return const [];
  final results = <PlaceResult>[];
  for (final item in data) {
    if (item is! Map) continue;
    final lat = double.tryParse('${item['lat']}');
    final lon = double.tryParse('${item['lon']}');
    final name = item['display_name'];
    if (lat == null || lon == null || name is! String || name.isEmpty) {
      continue;
    }
    results.add(PlaceResult(name: name, point: LatLng(lat, lon)));
  }
  return results;
}
