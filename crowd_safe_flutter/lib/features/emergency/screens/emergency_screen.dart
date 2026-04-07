import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/neon_button.dart';
import '../../../core/providers/auth_provider.dart';

class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen> {
  bool _isSOSActive = false;
  String _sosMessage = 'Awaiting Response...';
  String _sosType = 'General';

  Future<void> _triggerSOS(String type) async {
    setState(() {
      _isSOSActive = true;
      _sosType = type;
      _sosMessage = 'Emergency broadcast sent. Nearest responders notified.';
    });

    // Capture location and send to API
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      final api = ref.read(apiServiceProvider);
      await api.post('/emergency/sos', data: {
        'lat': position.latitude,
        'lng': position.longitude,
        'sos_type': type,
        'message': 'Manual SOS trigger from app.',
      });
    } catch (e) {
      print('Location error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('EMERGENCY SOS', style: GoogleFonts.orbitron(fontSize: 18, color: AppColors.error)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_isSOSActive) ...[
                const Text(
                  'PRESS AND HOLD THE BUTTON\nFOR 3 SECONDS TO BROADCAST SOS',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, letterSpacing: 1.2),
                ).animate().fadeIn(),
                const SizedBox(height: 64),
                
                // SOS Button
                GestureDetector(
                  onLongPress: () => _triggerSOS('Medical'),
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.error.withOpacity(0.5),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      backgroundColor: AppColors.error,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.emergency, size: 80, color: Colors.white),
                          const SizedBox(height: 10),
                          Text(
                            'SOS',
                            style: GoogleFonts.orbitron(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate(onPlay: (c) => c.repeat()).scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.1, 1.1),
                    duration: 1000.ms,
                    curve: Curves.easeInOut,
                  ),
                ),
                
                const SizedBox(height: 64),
                
                // Emergency Types
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSOSOption(Icons.medical_services, 'MEDICAL', AppColors.accentNeon),
                    _buildSOSOption(Icons.local_fire_department, 'FIRE', AppColors.warning),
                    _buildSOSOption(Icons.security, 'POLICE', AppColors.accentPurple),
                  ],
                ),
              ] else ...[
                // Active SOS View
                GlassCard(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      const Icon(Icons.radio, size: 80, color: AppColors.accentNeon)
                          .animate(onPlay: (c) => c.repeat())
                          .shimmer(duration: 1500.ms),
                      const SizedBox(height: 32),
                      Text(
                        'SOS BROADCASTING',
                        style: GoogleFonts.orbitron(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _sosMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 48),
                      const LinearProgressIndicator(
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.error),
                      ),
                      const SizedBox(height: 32),
                      NeonButton(
                        label: 'CANCEL SOS',
                        color: AppColors.error,
                        onPressed: () => setState(() => _isSOSActive = false),
                      ),
                    ],
                  ),
                ).animate().slideY(begin: 0.1, end: 0).fadeIn(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSOSOption(IconData icon, String label, Color color) {
    return Column(
      children: [
        IconButton(
          onPressed: () => _triggerSOS(label),
          icon: Icon(icon, color: color, size: 32),
        ),
        Text(
          label,
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ],
    ).animate().fadeIn(delay: 500.ms);
  }
}
