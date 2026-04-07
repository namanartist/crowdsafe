import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/socket_service.dart';
import 'location_provider.dart';
import 'alert_provider.dart';
import 'emergency_provider.dart';

final socketProvider = Provider<SocketService>((ref) {
  final socketService = SocketService(
    onCrowdUpdate: (data) {
      ref.read(locationsProvider.notifier).updateLocations(data);
    },
    onNewAlert: (data) {
      ref.read(alertsProvider.notifier).addAlert(data);
    },
    onEmergencySOS: (data) {
      ref.read(emergenciesProvider.notifier).addEmergency(data);
    },
  );
  
  // Connect on start
  socketService.connect();
  
  // Dispose on ref destruction
  ref.onDispose(() {
    socketService.disconnect();
  });
  
  return socketService;
});
