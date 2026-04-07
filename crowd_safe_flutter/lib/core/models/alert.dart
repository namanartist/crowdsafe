import 'package:flutter/foundation.dart';

@immutable
class Alert {
  final int id;
  final int locationId;
  final String locationName;
  final String alertType;
  final String message;
  final String severity; // warning | danger | critical
  final bool acknowledged;
  final DateTime timestamp;

  const Alert({
    required this.id,
    required this.locationId,
    required this.locationName,
    required this.alertType,
    required this.message,
    required this.severity,
    required this.acknowledged,
    required this.timestamp,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'],
      locationId: json['location_id'],
      locationName: json['location_name'] ?? 'Unknown',
      alertType: json['alert_type'] ?? 'general',
      message: json['message'] ?? '',
      severity: json['severity'] ?? 'warning',
      acknowledged: json['acknowledged'] ?? false,
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'location_id': locationId,
      'location_name': locationName,
      'alert_type': alertType,
      'message': message,
      'severity': severity,
      'acknowledged': acknowledged,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  bool get isCritical => severity == 'critical';
  bool get isDanger => severity == 'danger';
}
