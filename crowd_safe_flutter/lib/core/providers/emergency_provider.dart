import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/emergency_sos.dart';
import '../constants/api_constants.dart';
import 'auth_provider.dart';

final emergenciesProvider = StateNotifierProvider<EmergencyNotifier, AsyncValue<List<EmergencySOS>>>((ref) {
  final api = ref.watch(apiServiceProvider);
  return EmergencyNotifier(api);
});

class EmergencyNotifier extends StateNotifier<AsyncValue<List<EmergencySOS>>> {
  final api;

  EmergencyNotifier(this.api) : super(const AsyncValue.loading()) {
    fetchActiveEmergencies();
  }

  Future<void> fetchActiveEmergencies() async {
    try {
      final response = await api.get(ApiConstants.activeEmergency);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final emergencies = data.map((e) => EmergencySOS.fromJson(e)).toList();
        state = AsyncValue.data(emergencies);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void addEmergency(dynamic data) {
    try {
      final sos = EmergencySOS.fromJson(data);
      if (state.hasValue) {
        final current = state.value!;
        state = AsyncValue.data([sos, ...current]);
      } else {
        state = AsyncValue.data([sos]);
      }
    } catch (e) {
      print('Add emergency error: $e');
    }
  }

  Future<void> resolve(int sosId) async {
    try {
      final response = await api.post('${ApiConstants.sos}/$sosId/resolve');
      if (response.statusCode == 200) {
        fetchActiveEmergencies();
      }
    } catch (e) {
      print('Resolve emergency error: $e');
    }
  }
}
