import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart'; // Will add later when router is ready
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    const ProviderScope(
      child: CrowdSafeApp(),
    ),
  );
}

class CrowdSafeApp extends StatelessWidget {
  const CrowdSafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppRoot();
  }
}
