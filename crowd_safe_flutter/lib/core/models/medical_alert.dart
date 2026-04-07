import 'package:flutter/foundation.dart';

@immutable
class MedicalAlert {
  final int id;
  final int? sosId;
  final String patientDescription;
  final String medicalType; // injury | cardiac | breathing | unconscious | other
  final double lat;
  final double lng;
  final String status; // dispatched | en_route | on_scene | transported | resolved
  final int? responderId;
  final String responderName;
  final String notes;
  final DateTime timestamp;
  final DateTime? resolvedAt;

  const MedicalAlert({
    required this.id,
    this.sosId,
    required this.patientDescription,
    required this.medicalType,
    required this.lat,
    required this.lng,
    required this.status,
    this.responderId,
    required this.responderName,
    required this.notes,
    required this.timestamp,
    this.resolvedAt,
  });

  factory MedicalAlert.fromJson(Map<String, dynamic> json) {
    return MedicalAlert(
      id: json['id'],
      sosId: json['sos_id'],
      patientDescription: json['patient_description'] ?? '',
      medicalType: json['medical_type'],
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      status: json['status'] ?? 'dispatched',
      responderId: json['responder_id'],
      responderName: json['responder_name'] ?? 'Unassigned',
      notes: json['notes'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sos_id': sosId,
      'patient_description': patientDescription,
      'medical_type': medicalType,
      'lat': lat,
      'lng': lng,
      'status': status,
      'responder_id': responderId,
      'responder_name': responderName,
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }
}
