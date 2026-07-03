import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/screens/splash_screen.dart';
import '../../presentation/screens/login_screen.dart';
import '../../presentation/screens/register_screen.dart';
import '../../presentation/screens/main_shell.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/history_screen.dart';
import '../../presentation/screens/run_screen.dart';
import '../../presentation/screens/profile_screen.dart';
import '../../presentation/screens/active_run_screen.dart';
import '../../presentation/screens/run_summary_screen.dart';
import '../../presentation/screens/activity_detail_screen.dart';
import '../../presentation/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainShellScreen(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryScreen(),
            routes: [
              GoRoute(
                path: 'detail/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return ActivityDetailScreen(activityId: id);
                },
              ),
            ]
          ),
          GoRoute(
            path: '/run',
            builder: (context, state) => const RunScreen(),
            routes: [
              GoRoute(
                path: 'active',
                builder: (context, state) => const ActiveRunScreen(),
              ),
              GoRoute(
                path: 'summary',
                builder: (context, state) {
                  final runId = state.extra as String?;
                  return RunSummaryScreen(runId: runId);
                },
              ),
            ]
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final isSplash = state.uri.toString() == '/splash';
      final isLoggingIn = state.uri.toString() == '/login' || state.uri.toString() == '/register';

      if (authState.isLoading) return isSplash ? null : '/splash';

      if (!authState.isAuthenticated) {
        return isLoggingIn ? null : '/login';
      }

      if (isLoggingIn || isSplash) {
        return '/home';
      }

      return null;
    },
  );
});
