import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/map/screens/live_map_screen.dart';
import 'features/qr_entry/screens/qr_scanner_screen.dart';
import 'features/volunteer/screens/volunteer_dashboard.dart';
import 'features/emergency/screens/emergency_screen.dart';
import 'features/predictions/screens/predictions_screen.dart';
import 'features/dashboard/screens/admin_dashboard.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthRefreshListenable(ref),
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      if (isLoggedIn && isAuthRoute) {
        final user = authState.value!;
        if (user.isAdmin || user.isPolice || user.isMedical) return '/dashboard';
        if (user.isVolunteer) return '/volunteer';
        return '/map';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Placeholder(), // Redirects handled
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/map',
        builder: (context, state) => const LiveMapScreen(),
      ),
      GoRoute(
        path: '/scanner',
        builder: (context, state) => const QRScannerScreen(),
      ),
      GoRoute(
        path: '/volunteer',
        builder: (context, state) => const VolunteerDashboard(),
      ),
      GoRoute(
        path: '/emergency',
        builder: (context, state) => const EmergencyScreen(),
      ),
      GoRoute(
        path: '/incidents',
        builder: (context, state) => const IncidentsScreen(),
      ),
      GoRoute(
        path: '/predictions/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return PredictionsScreen(locationId: id);
        },
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const AdminDashboard(),
      ),
    ],
  );
});

class _AuthRefreshListenable extends ChangeNotifier {
  final Ref ref;
  _AuthRefreshListenable(this.ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
  }
}
