import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/location.dart';
import '../constants/api_constants.dart';
import 'auth_provider.dart';

final locationsProvider = StateNotifierProvider<LocationNotifier, AsyncValue<List<Location>>>((ref) {
  final api = ref.watch(apiServiceProvider);
  return LocationNotifier(api);
});

class LocationNotifier extends StateNotifier<AsyncValue<List<Location>>> {
  final api;

  LocationNotifier(this.api) : super(const AsyncValue.loading()) {
    fetchLocations();
  }

  Future<void> fetchLocations() async {
    try {
      final response = await api.get(ApiConstants.locations);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final locations = data.map((l) => Location.fromJson(l)).toList();
        state = AsyncValue.data(locations);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void updateLocations(List<dynamic> data) {
    try {
      final locations = data.map((l) => Location.fromJson(l)).toList();
      state = AsyncValue.data(locations);
    } catch (e) {
      print('Update locations error: $e');
    }
  }
}
