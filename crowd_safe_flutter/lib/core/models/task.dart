import 'package:flutter/foundation.dart';

@immutable
class Task {
  final int id;
  final String title;
  final String description;
  final String taskType; // patrol | crowd_control | medical_standby | traffic | evacuation
  final String priority; // low | normal | high | urgent
  final int? assignedTo;
  final String assigneeName;
  final int assignedBy;
  final int? locationId;
  final double? lat;
  final double? lng;
  final String status; // pending | in_progress | completed | cancelled
  final DateTime timestamp;
  final DateTime? completedAt;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.taskType,
    required this.priority,
    this.assignedTo,
    required this.assigneeName,
    required this.assignedBy,
    this.locationId,
    this.lat,
    this.lng,
    required this.status,
    required this.timestamp,
    this.completedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      taskType: json['task_type'],
      priority: json['priority'] ?? 'normal',
      assignedTo: json['assigned_to'],
      assigneeName: json['assignee_name'] ?? 'Unassigned',
      assignedBy: json['assigned_by'],
      locationId: json['location_id'],
      lat: json['lat'] != null ? (json['lat'] as num).toDouble() : null,
      lng: json['lng'] != null ? (json['lng'] as num).toDouble() : null,
      status: json['status'] ?? 'pending',
      timestamp: DateTime.parse(json['timestamp']),
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'task_type': taskType,
      'priority': priority,
      'assigned_to': assignedTo,
      'assignee_name': assigneeName,
      'assigned_by': assignedBy,
      'location_id': locationId,
      'lat': lat,
      'lng': lng,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  bool get isCompleted => status == 'completed';
  bool get isInProgress => status == 'in_progress';
  bool get isPending => status == 'pending';
  bool get isUrgent => priority == 'urgent' || priority == 'high';
}
