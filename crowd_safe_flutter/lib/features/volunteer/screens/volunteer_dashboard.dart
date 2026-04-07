import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/neon_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/providers/alert_provider.dart';
import '../../../core/providers/location_provider.dart';

class VolunteerDashboard extends ConsumerWidget {
  const VolunteerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertsProvider);
    final locationsAsync = ref.watch(locationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('VOLUNTEER HUB', style: GoogleFonts.orbitron(fontSize: 18, color: AppColors.accentNeon)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.qr_code_scanner, color: AppColors.accentNeon),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(alertsProvider);
          ref.invalidate(locationsProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Welcome Card
              const GlassCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.accentNeon,
                      child: Icon(Icons.person, color: AppColors.background),
                    ),
                    SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome, Volunteer 01', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('Zone Assigned: Central Market', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.1, end: 0),
              
              const SizedBox(height: 24),
              
              // 2. Zone Quick Report
              const Text('QUICK ACTIONS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: NeonButton(
                      label: 'Report Crowd',
                      icon: Icons.people,
                      onPressed: () {},
                      color: AppColors.accentNeon,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NeonButton(
                      label: 'Hazard Alert',
                      icon: Icons.warning_amber,
                      onPressed: () {},
                      color: AppColors.error,
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 32),

              // 3. Active Alerts
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('RECENT ALERTS in your area', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  TextButton(onPressed: () {}, child: Text('See All', style: TextStyle(color: AppColors.accentNeon, fontSize: 12))),
                ],
              ),
              const SizedBox(height: 12),
              alertsAsync.when(
                data: (alerts) => Column(
                  children: alerts.take(3).map((alert) => _buildAlertCard(alert)).toList(),
                ).animate().fadeIn(delay: 400.ms),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error loading alerts: $e'),
              ),

              const SizedBox(height: 32),

              // 4. Assigned Tasks
              const Text('MY TASKS (Checkpoint 50m)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              _buildTaskCard(
                'Monitor Gate A',
                'Ensure orderly entry and check density every 15 mins.',
                'URGENT',
              ),
              _buildTaskCard(
                'Reroute Exit Flow',
                'Direct crowd towards City Park exit due to congestion.',
                'NORMAL',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlertCard(dynamic alert) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              alert.severity == 'critical' ? Icons.error : Icons.warning,
              color: alert.severity == 'critical' ? AppColors.error : AppColors.warning,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(alert.message, style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('10 minutes ago', style: TextStyle(color: Colors.white38, fontSize: 10)),
                ],
              ),
            ),
            StatusBadge(status: alert.severity),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(String title, String desc, String priority) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: priority == 'URGENT' ? AppColors.error.withOpacity(0.2) : Colors.white10,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    priority,
                    style: TextStyle(
                      color: priority == 'URGENT' ? AppColors.error : Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(desc, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () {}, child: const Text('Update Status'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
