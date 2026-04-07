import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants/api_constants.dart';

class SocketService {
  io.Socket? _socket;
  final Function(dynamic) onCrowdUpdate;
  final Function(dynamic) onNewAlert;
  final Function(dynamic) onEmergencySOS;

  SocketService({
    required this.onCrowdUpdate,
    required this.onNewAlert,
    required this.onEmergencySOS,
  });

  void connect() {
    _socket = io.io(ApiConstants.socketUrl, 
      io.OptionBuilder()
        .setTransports(['websocket'])
        .enableAutoConnect()
        .build()
    );

    _socket!.onConnect((_) {
      print('[WS] Connected to Server');
    });

    _socket!.onDisconnect((_) {
      print('[WS] Disconnected from Server');
    });

    _socket!.on('crowd_update', onCrowdUpdate);
    _socket!.on('new_alert', onNewAlert);
    _socket!.on('emergency_sos', onEmergencySOS);
    
    // Additional events as needed
    _socket!.on('new_incident', (data) => print('New incident: $data'));
    _socket!.on('new_task', (data) => print('New task: $data'));
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  void emit(String event, dynamic data) {
    _socket?.emit(event, data);
  }

  bool get isConnected => _socket?.connected ?? false;
}
