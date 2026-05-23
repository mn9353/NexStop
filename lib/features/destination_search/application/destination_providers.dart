import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/destination.dart';

final selectedDestinationProvider = StateProvider<Destination?>((ref) => null);

final recentDestinationsProvider = StateProvider<List<Destination>>((ref) {
  // Mocked until SharedPreferences persistence is added.
  return const [];
});
