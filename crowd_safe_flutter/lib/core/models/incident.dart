import 'package:flutter/foundation.dart';

@immutable
class Incident {
  final int id;
  final int reportedBy;
  final String reporterName;
  final double lat;
  final double lng;
  final String incidentType; // crowd_surge | accident | medical | fire | other
  final String severity; // low | medium | high | critical
  final String description;
  final String status; // reported | investigating | resolved
  final int? assignedTo;
  final int? locationId;
  final DateTime timestamp;
  final DateTime? resolvedAt;

  const Incident({
    required this.id,
    required this.reportedBy,
    required this.reporterName,
    required this.lat,
    required this.lng,
    required this.incidentType,
    required this.severity,
    required this.description,
    required this.status,
    this.assignedTo,
    this.locationId,
    required this.timestamp,
    this.resolvedAt,
  });

  factory Incident.fromJson(Map<String, dynamic> json) {
    return Incident(
      id: json['id'],
      reportedBy: json['reported_by'],
      reporterName: json['reporter_name'] ?? 'Unknown',
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      incidentType: json['incident_type'],
      severity: json['severity'] ?? 'medium',
      description: json['description'] ?? '',
      status: json['status'] ?? 'reported',
      assignedTo: json['assigned_to'],
      locationId: json['location_id'],
      timestamp: DateTime.parse(json['timestamp']),
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reported_by': reportedBy,
      'reporter_name': reporterName,
      'lat': lat,
      'lng': lng,
      'incident_type': incidentType,
      'severity': severity,
      'description': description,
      'status': status,
      'assigned_to': assignedTo,
      'location_id': locationId,
      'timestamp': timestamp.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }
}
