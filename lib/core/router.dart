import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../screens/admin_setup_screen.dart';
import '../screens/change_password_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/login_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/stations_screen.dart';
import 'state.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ValueNotifier<AppState>(const AppState());

  ref.listen(appStateProvider, (_, next) => notifier.value = next);
  notifier.value = ref.read(appStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (ctx, state) {
      final app = notifier.value;
      final loc = state.matchedLocation;
      if (!app.adminInitialized) {
        return loc == '/admin-setup' ? null : '/admin-setup';
      }
      if (app.user == null) {
        return loc == '/login' ? null : '/login';
      }
      if (app.mustChangePassword) {
        return loc == '/change-password' ? null : '/change-password';
      }
      const homePaths = ['/dashboard', '/stations', '/settings'];
      if (loc == '/splash' ||
          loc == '/login' ||
          loc == '/admin-setup' ||
          loc == '/change-password') {
        return '/dashboard';
      }
      if (!homePaths.contains(loc)) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(
          path: '/admin-setup', builder: (_, __) => const AdminSetupScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
          path: '/change-password',
          builder: (_, __) => const ChangePasswordScreen()),
      GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
      GoRoute(path: '/stations', builder: (_, __) => const StationsScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  );
});