import 'package:flutter/foundation.dart';

@immutable
class Location {
  final int id;
  final String name;
  final String description;
  final double lat;
  final double lng;
  final int capacity;
  final int currentCount;
  final double densityPct;
  final String status;
  final String icon;
  final double zoneRadius;

  const Location({
    required this.id,
    required this.name,
    required this.description,
    required this.lat,
    required this.lng,
    required this.capacity,
    required this.currentCount,
    required this.densityPct,
    required this.status,
    required this.icon,
    required this.zoneRadius,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      capacity: json['capacity'],
      currentCount: json['current_count'] ?? 0,
      densityPct: (json['density_pct'] as num).toDouble(),
      status: json['status'] ?? 'low',
      icon: json['icon'] ?? 'building',
      zoneRadius: (json['zone_radius'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'lat': lat,
      'lng': lng,
      'capacity': capacity,
      'current_count': currentCount,
      'density_pct': densityPct,
      'status': status,
      'icon': icon,
      'zone_radius': zoneRadius,
    };
  }

  bool get isCritical => status == 'critical';
  bool get isHigh => status == 'high';
}
