import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/alert.dart';
import '../constants/api_constants.dart';
import 'auth_provider.dart';

final alertsProvider = StateNotifierProvider<AlertNotifier, AsyncValue<List<Alert>>>((ref) {
  final api = ref.watch(apiServiceProvider);
  return AlertNotifier(api);
});

class AlertNotifier extends StateNotifier<AsyncValue<List<Alert>>> {
  final api;

  AlertNotifier(this.api) : super(const AsyncValue.loading()) {
    fetchAlerts();
  }

  Future<void> fetchAlerts() async {
    try {
      final response = await api.get(ApiConstants.alerts);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final alerts = data.map((l) => Alert.fromJson(l)).toList();
        state = AsyncValue.data(alerts);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void addAlert(dynamic data) {
    try {
      final alert = Alert.fromJson(data);
      if (state.hasValue) {
        final currentAlerts = state.value!;
        state = AsyncValue.data([alert, ...currentAlerts.take(49)]); // Keep last 50
      } else {
        state = AsyncValue.data([alert]);
      }
    } catch (e) {
      print('Add alert error: $e');
    }
  }

  Future<void> acknowledge(int alertId) async {
    try {
      final response = await api.post('${ApiConstants.alerts}/$alertId/acknowledge');
      if (response.statusCode == 200) {
        // Optimistically update or re-fetch
        fetchAlerts();
      }
    } catch (e) {
      print('Acknowledge alert error: $e');
    }
  }
}
