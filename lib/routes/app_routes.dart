// lib/routes/app_routes.dart
import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/dashboard/dashboard_main_screen.dart';
import '../screens/dashboard/student/student_dashboard.dart';
import '../screens/dashboard/instructor/instructor_dashboard.dart';
import '../screens/dashboard/admin/admin_dashboard.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/dashboard';
  static const String studentDashboard = '/student-dashboard';
  static const String instructorDashboard = '/instructor-dashboard';
  static const String adminDashboard = '/admin-dashboard';

  static final Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    dashboard: (context) => const DashboardMainScreen(),
    studentDashboard: (context) => const StudentDashboard(),
    instructorDashboard: (context) => const InstructorDashboard(),
    adminDashboard: (context) => const AdminDashboard(),
  };
}