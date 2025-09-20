import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/login_screen.dart';
import 'features/teacher/teacher_home.dart';
import 'features/teacher/live_roster_screen.dart';
import 'features/teacher/history_screen.dart';
import 'features/student/student_home.dart';
import 'features/student/student_dashboard.dart';
import 'features/admin/admin_dashboard.dart';
import 'features/common/theme.dart';

class AttendAIApp extends ConsumerWidget {
  const AttendAIApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'E-ttendance',
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/teacher',
      builder: (context, state) => const TeacherHome(),
      routes: [
        GoRoute(
          path: 'roster/:sessionId',
          builder: (context, state) =>
              LiveRosterScreen(sessionId: state.pathParameters['sessionId']!),
        ),
        GoRoute(
          path: 'history',
          builder: (context, state) => const HistoryScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/student',
      builder: (context, state) => const StudentHome(),
      routes: [
        GoRoute(
          path: 'dashboard',
          builder: (context, state) => const StudentDashboard(),
        ),
      ],
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminDashboard(),
    ),
  ],
);
