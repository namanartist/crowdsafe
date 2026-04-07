import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/models/location.dart' as model;

class LiveMapScreen extends ConsumerStatefulWidget {
  const LiveMapScreen({super.key});

  @override
  ConsumerState<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends ConsumerState<LiveMapScreen> {
  final MapController _mapController = MapController();
  model.Location? _selectedLocation;

  @override
  Widget build(BuildContext context) {
    final locationsAsync = ref.watch(locationsProvider);

    return Scaffold(
      body: Stack(
        children: [
          // 1. The Map Layer
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(26.2183, 78.1828), // Gwalior Central
              initialZoom: 14.0,
              backgroundColor: AppColors.background,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
              ),
              // Density Radius Layer (Animated Circles)
              CircleLayer(
                circles: locationsAsync.maybeWhen(
                  data: (locations) => locations.map((loc) {
                    final color = _getDensityColor(loc.status);
                    return CircleMarker(
                      point: LatLng(loc.lat, loc.lng),
                      radius: loc.zoneRadius,
                      useRadiusInMeter: true,
                      color: color.withOpacity(0.15),
                      borderColor: color.withOpacity(0.4),
                      borderStrokeWidth: 2,
                    );
                  }).toList(),
                  orElse: () => [],
                ),
              ),
              // Marker Layer
              MarkerLayer(
                markers: locationsAsync.maybeWhen(
                  data: (locations) => locations.map((loc) {
                    return Marker(
                      point: LatLng(loc.lat, loc.lng),
                      width: 80,
                      height: 80,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedLocation = loc),
                        child: _buildMarker(loc),
                      ),
                    );
                  }).toList(),
                  orElse: () => [],
                ),
              ),
            ],
          ),

          // 2. Header Dashboard
          Positioned(
            top: 48,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.security, color: AppColors.accentNeon, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'LIVE CROWD SHIELD',
                        style: TextStyle(
                          color: AppColors.accentNeon,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                GlassCard(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.notifications_active, color: Colors.white, size: 20),
                ),
              ],
            ),
          ),

          // 3. Selection Details (Bottom Sheet Style)
          if (_selectedLocation != null)
            Positioned(
              bottom: 24,
              left: 20,
              right: 20,
              child: _buildLocationDetails(_selectedLocation!),
            ).animate().slideY(begin: 1, end: 0, duration: 400.ms, curve: Curves.easeOut),
        ],
      ),
    );
  }

  Widget _buildMarker(model.Location loc) {
    final color = _getDensityColor(loc.status);
    final isCritical = loc.status == 'critical';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            '${loc.densityPct.toInt()}%',
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ),
        Icon(
          Icons.location_on,
          color: color,
          size: isCritical ? 36 : 30,
        ).animate(onPlay: (c) => isCritical ? c.repeat() : c.stop()).scale(
          duration: 1000.ms,
          begin: const Offset(1, 1),
          end: const Offset(1.2, 1.2),
          curve: Curves.easeInOut,
        ),
      ],
    );
  }

  Widget _buildLocationDetails(model.Location loc) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () => setState(() => _selectedLocation = null),
                icon: const Icon(Icons.close, size: 20, color: Colors.white60),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            loc.description,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CURRENT COUNT', style: TextStyle(color: Colors.white54, fontSize: 10)),
                  Text('${loc.currentCount} / ${loc.capacity}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              StatusBadge(status: loc.status, animate: true),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: LinearProgressIndicator(
              value: loc.densityPct / 100,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(_getDensityColor(loc.status)),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Color _getDensityColor(String status) {
    switch (status.toLowerCase()) {
      case 'critical':
        return AppColors.densityCritical;
      case 'high':
        return AppColors.densityHigh;
      case 'moderate':
        return AppColors.densityModerate;
      default:
        return AppColors.densityLow;
    }
  }
}
