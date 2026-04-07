import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/providers/location_provider.dart';

class QRScannerScreen extends ConsumerStatefulWidget {
  const QRScannerScreen({super.key});

  @override
  ConsumerState<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends ConsumerState<QRScannerScreen> {
  bool _isScanning = true;
  String? _scanResult;
  bool? _isAllowed;
  String? _statusReason;

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning) return;
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String code = barcodes.first.rawValue ?? "";
    if (code.isEmpty) return;

    setState(() {
      _isScanning = false;
      _scanResult = code;
    });

    _processEntry(code);
  }

  void _processEntry(String code) {
    // Logic: Simulate location lookup and density check
    // In a real app, this would be an API call
    final locations = ref.read(locationsProvider).asData?.value ?? [];
    
    // For demo: Assume the QR contains a location name or ID
    // We check if the general density or a specific zone is full
    final isFull = locations.any((loc) => loc.status == 'critical' || loc.status == 'high');

    setState(() {
      _isAllowed = !isFull;
      _statusReason = isFull ? "Area Full 🚫 - Threshold Exceeded" : "Entry Allowed ✅";
    });
  }

  void _reset() {
    setState(() {
      _isScanning = true;
      _scanResult = null;
      _isAllowed = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('ZONE ACCESS SCANNER'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // 1. Scanner Layer
          if (_isScanning)
            MobileScanner(
              onDetect: _onDetect,
              fit: BoxFit.cover,
            )
          else
            Container(color: AppColors.background),

          // 2. Overlay UI
          if (_isScanning)
            Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.accentNeon, width: 2),
                  borderRadius: BorderRadius.circular(24),
                ),
              ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1500.ms, color: AppColors.accentNeon.withOpacity(0.4)),
            ),

          // 3. Result Banner
          if (!_isScanning && _isAllowed != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: GlassCard(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isAllowed! ? Icons.check_circle_outline : Icons.error_outline,
                        size: 80,
                        color: _isAllowed! ? AppColors.success : AppColors.error,
                      ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                      const SizedBox(height: 24),
                      Text(
                        _isAllowed! ? "ACCESS GRANTED" : "ACCESS DENIED",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _isAllowed! ? AppColors.success : AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _statusReason!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _reset,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white10,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('SCAN NEXT'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ).animate().fadeIn().slideY(begin: 0.1, end: 0),

          // 4. Instructions
          if (_isScanning)
            Positioned(
              bottom: 100,
              left: 40,
              right: 40,
              child: const GlassCard(
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                child: Text(
                  'Scan QR code at the entry gate',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
