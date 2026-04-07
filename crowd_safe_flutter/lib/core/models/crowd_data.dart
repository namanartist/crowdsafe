import 'package:flutter/foundation.dart';

@immutable
class CrowdData {
  final int id;
  final int locationId;
  final DateTime timestamp;
  final int count;
  final double densityPct;

  const CrowdData({
    required this.id,
    required this.locationId,
    required this.timestamp,
    required this.count,
    required this.densityPct,
  });

  factory CrowdData.fromJson(Map<String, dynamic> json) {
    return CrowdData(
      id: json['id'],
      locationId: json['location_id'],
      timestamp: DateTime.parse(json['timestamp']),
      count: json['count'],
      densityPct: (json['density_pct'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'location_id': locationId,
      'timestamp': timestamp.toIso8601String(),
      'count': count,
      'density_pct': densityPct,
    };
  }
}
