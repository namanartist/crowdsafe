import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/neon_button.dart';
import '../../../core/widgets/status_badge.dart';

class IncidentsScreen extends ConsumerStatefulWidget {
  const IncidentsScreen({super.key});

  @override
  ConsumerState<IncidentsScreen> createState() => _IncidentsScreenState();
}

class _IncidentsScreenState extends ConsumerState<IncidentsScreen> {
  final _descriptionController = TextEditingController();
  String _selectedType = 'Crowd Surge';
  String _selectedSeverity = 'Medium';

  final List<String> _types = ['Crowd Surge', 'Accident', 'Medical', 'Fire', 'Other'];
  final List<String> _severities = ['Low', 'Medium', 'High', 'Critical'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('REPORT INCIDENT', style: GoogleFonts.orbitron(fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail the situation for immediate command center response.',
              style: TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 32),
            
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('INCIDENT TYPE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white70)),
                  const SizedBox(height: 12),
                  _buildChipSelector(_types, _selectedType, (val) => setState(() => _selectedType = val)),
                  
                  const SizedBox(height: 24),
                  
                  const Text('SEVERITY LEVEL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white70)),
                  const SizedBox(height: 12),
                  _buildChipSelector(_severities, _selectedSeverity, (val) => setState(() => _selectedSeverity = val)),
                  
                  const SizedBox(height: 24),
                  
                  const Text('DESCRIPTION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white70)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descriptionController,
                    maxLines: 4,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Describe the situation...',
                      hintStyle: const TextStyle(color: Colors.white24),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  SizedBox(
                    width: double.infinity,
                    child: NeonButton(
                      label: 'Submit Report',
                      icon: Icons.send,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Incident reported successfully.'), backgroundColor: AppColors.success),
                        );
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildChipSelector(List<String> items, String selected, Function(String) onSelect) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) => ChoiceChip(
        label: Text(item.toUpperCase(), style: TextStyle(fontSize: 10, color: selected == item ? Colors.black : Colors.white70)),
        selected: selected == item,
        selectedColor: AppColors.accentNeon,
        backgroundColor: Colors.white10,
        onSelected: (val) => onSelect(item),
      )).toList(),
    );
  }
}
