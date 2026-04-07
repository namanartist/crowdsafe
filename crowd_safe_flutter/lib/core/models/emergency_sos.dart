import 'package:flutter/foundation.dart';

@immutable
class EmergencySOS {
  final int id;
  final int userId;
  final String username;
  final double lat;
  final double lng;
  final String sosType;
  final String message;
  final String status; // active | responding | resolved
  final int? responderId;
  final DateTime timestamp;
  final DateTime? resolvedAt;

  const EmergencySOS({
    required this.id,
    required this.userId,
    required this.username,
    required this.lat,
    required this.lng,
    required this.sosType,
    required this.message,
    required this.status,
    this.responderId,
    required this.timestamp,
    this.resolvedAt,
  });

  factory EmergencySOS.fromJson(Map<String, dynamic> json) {
    return EmergencySOS(
      id: json['id'],
      userId: json['user_id'],
      username: json['username'] ?? 'Unknown',
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      sosType: json['sos_type'] ?? 'general',
      message: json['message'] ?? '',
      status: json['status'] ?? 'active',
      responderId: json['responder_id'],
      timestamp: DateTime.parse(json['timestamp']),
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'username': username,
      'lat': lat,
      'lng': lng,
      'sos_type': sosType,
      'message': message,
      'status': status,
      'responder_id': responderId,
      'timestamp': timestamp.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }

  bool get isActive => status == 'active';
  bool get isResponding => status == 'responding';
  bool get isResolved => status == 'resolved';
}
