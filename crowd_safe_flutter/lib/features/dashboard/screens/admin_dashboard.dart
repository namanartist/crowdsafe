import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/alert_provider.dart';
import '../../../core/providers/emergency_provider.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(locationsProvider);
    final alertsAsync = ref.watch(alertsProvider);
    final emergenciesAsync = ref.watch(emergenciesProvider);

    // Responsive helper
    final isDesktop = MediaQuery.of(context).size.width > 1200;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // 1. Sidebar (Web Only)
          if (isDesktop) _buildSidebar(),

          // 2. Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  
                  // Stats Grid
                  _buildStatsGrid(),
                  
                  const SizedBox(height: 32),
                  
                  // Main Body Layout
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: _buildMainControlArea(locationsAsync)),
                        const SizedBox(width: 32),
                        Expanded(flex: 2, child: _buildSidePanel(alertsAsync, emergenciesAsync)),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildMainControlArea(locationsAsync),
                        const SizedBox(height: 32),
                        _buildSidePanel(alertsAsync, emergenciesAsync),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: Colors.white10)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 48),
          Icon(Icons.security, color: AppColors.accentNeon, size: 48),
          const SizedBox(height: 16),
          Text(
            'COMMAND CENTER',
            style: GoogleFonts.orbitron(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const SizedBox(height: 48),
          _buildSidebarItem(Icons.dashboard, 'OVERVIEW', true),
          _buildSidebarItem(Icons.map, 'LIVE MAP', false),
          _buildSidebarItem(Icons.people, 'STAFF TRACKER', false),
          _buildSidebarItem(Icons.analytics, 'ANALYTICS', false),
          const Spacer(),
          _buildSidebarItem(Icons.settings, 'SETTINGS', false),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String label, bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? AppColors.accentNeon.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: isActive ? AppColors.accentNeon : Colors.white38),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white38,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Operational Overview', style: TextStyle(color: Colors.white60)),
            Text(
              'SMART GATEWAY DASHBOARD',
              style: GoogleFonts.orbitron(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Row(
          children: [
            const StatusBadge(status: 'System Healthy', animate: true),
            const SizedBox(width: 16),
            CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.person, color: Colors.white70)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 24,
      mainAxisSpacing: 24,
      childAspectRatio: 2.2,
      children: [
        _buildStatCard('TOTAL PEOPLE', '12,482', Icons.people, AppColors.accentNeon),
        _buildStatCard('CRITICAL ZONES', '2', Icons.warning, AppColors.error),
        _buildStatCard('ACTIVE SOS', '1', Icons.emergency, AppColors.warning),
        _buildStatCard('STAFF ACTIVE', '142', Icons.medical_services, AppColors.accentLime),
      ],
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 10, color: Colors.white54, fontWeight: FontWeight.bold)),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainControlArea(AsyncValue<List<dynamic>> locationsAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('ZONE MANAGEMENT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 16),
        locationsAsync.when(
          data: (locations) => ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: locations.length,
            itemBuilder: (context, index) {
              final loc = locations[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  child: ListTile(
                    leading: Icon(Icons.location_on, color: _getDensityColor(loc.status)),
                    title: Text(loc.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Current Count: ${loc.currentCount}', style: const TextStyle(fontSize: 12)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StatusBadge(status: loc.status),
                        const SizedBox(width: 16),
                        Switch(value: loc.status != 'critical', onChanged: (v) {}, activeColor: AppColors.accentNeon),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
        ),
      ],
    );
  }

  Widget _buildSidePanel(AsyncValue<List<dynamic>> alertsAsync, AsyncValue<List<dynamic>> emergenciesAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('REAL-TIME INCIDENTS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 16),
        
        // SOS Panel
        emergenciesAsync.when(
          data: (ems) => ems.isEmpty 
              ? const SizedBox.shrink() 
              : GlassCard(
                  border: Border.all(color: AppColors.error),
                  child: Column(
                    children: ems.map((e) => ListTile(
                      leading: Icon(Icons.emergency, color: AppColors.error),
                      title: Text('SOS: ${e.username}', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                      subtitle: Text(e.sosType, style: TextStyle(color: Colors.white70)),
                    )).toList(),
                  ),
                ),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
        
        const SizedBox(height: 16),

        // Notifications Feed
        alertsAsync.when(
          data: (alerts) => Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.02),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: alerts.take(10).map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    Container(width: 4, height: 24, decoration: BoxDecoration(color: _getDensityColor(a.severity), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.message, style: const TextStyle(fontSize: 13)),
                          Text('2 mins ago • ${a.locationName}', style: const TextStyle(fontSize: 10, color: Colors.white24)),
                        ],
                      ),
                    ),
                  ],
                ),
              )).toList(),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  Color _getDensityColor(String status) {
    switch (status.toLowerCase()) {
      case 'critical': return AppColors.densityCritical;
      case 'high': return AppColors.densityHigh;
      case 'moderate': return AppColors.densityModerate;
      default: return AppColors.densityLow;
    }
  }
}
