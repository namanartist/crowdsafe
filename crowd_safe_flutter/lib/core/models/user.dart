import 'package:flutter/foundation.dart';

@immutable
class User {
  final int id;
  final String username;
  final String email;
  final String role;
  final String? phone;
  final bool isActive;
  final double? lastLat;
  final double? lastLng;
  final String? createdAt;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    this.phone,
    this.isActive = true,
    this.lastLat,
    this.lastLng,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      role: json['role'],
      phone: json['phone'],
      isActive: json['is_active'] ?? true,
      lastLat: json['last_lat'] != null ? (json['last_lat'] as num).toDouble() : null,
      lastLng: json['last_lng'] != null ? (json['last_lng'] as num).toDouble() : null,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'role': role,
      'phone': phone,
      'is_active': isActive,
      'last_lat': lastLat,
      'last_lng': lastLng,
      'created_at': createdAt,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isVolunteer => role == 'volunteer';
  bool get isPolice => role == 'police';
  bool get isMedical => role == 'medical';
  bool get isCitizen => role == 'citizen';
}
