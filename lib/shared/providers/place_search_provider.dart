import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/place_search.dart';

final placeSearchProvider =
    Provider<PlaceSearch>((ref) => NominatimPlaceSearch());
