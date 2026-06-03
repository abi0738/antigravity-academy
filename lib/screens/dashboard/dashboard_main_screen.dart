import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import '../../../core/constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/ui_provider.dart';
import '../../../widgets/bottom_nav_bar.dart';

// Import de Student Screens
import 'student/student_dashboard.dart';
import 'student/progress_tracking_screen.dart';

// Import de Instructor Screens
import 'instructor/instructor_dashboard.dart';

// Import de Admin Screens
import 'admin/admin_dashboard.dart';
import 'admin/manage_users_screen.dart';
import 'admin/manage_courses_screen.dart';

// Import de Perfil Común
import 'profile_screen.dart';

class DashboardMainScreen extends StatelessWidget {
  const DashboardMainScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final uiProvider = Provider.of<UIProvider>(context);

    final user = authProvider.currentUser;
    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.darkBg,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.neonPurple),
        ),
      );
    }

    // Segmentación por Roles
    if (user.rol == 'Estudiante') {
      return _buildStudentDashboard(context, uiProvider);
    } else if (user.rol == 'Instructor') {
      return _buildInstructorDashboard(context, uiProvider);
    } else if (user.rol == 'Administrador') {
      return _buildAdminDashboard(context, uiProvider);
    }

    // Fallback general
    return const Scaffold(
      body: Center(child: Text('Rol de usuario no configurado.')),
    );
  }

  // ==========================================
  // 💃 DASHBOARD ESTUDIANTE
  // ==========================================
  Widget _buildStudentDashboard(BuildContext context, UIProvider ui) {
    final List<Widget> screens = [
      const StudentDashboard(),
      const ProgressTrackingScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: screens[ui.studentSelectedIndex],
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: ui.studentSelectedIndex,
        onTap: ui.setStudentIndex,
        items: [
          SalomonBottomBarItem(
            icon: const Icon(Icons.home_outlined),
            title: const Text('Inicio'),
            selectedColor: AppColors.neonPurple,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.trending_up),
            title: const Text('Mi Ritmo'),
            selectedColor: AppColors.electricBlue,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.person_outline),
            title: const Text('Perfil'),
            selectedColor: AppColors.vibrantPink,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 🎓 DASHBOARD INSTRUCTOR
  // ==========================================
  Widget _buildInstructorDashboard(BuildContext context, UIProvider ui) {
    final List<Widget> screens = [
      const InstructorDashboard(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: screens[ui.instructorSelectedIndex],
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: ui.instructorSelectedIndex,
        onTap: ui.setInstructorIndex,
        items: [
          SalomonBottomBarItem(
            icon: const Icon(Icons.library_music_outlined),
            title: const Text('Mis Cursos'),
            selectedColor: AppColors.neonPurple,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.person_outline),
            title: const Text('Perfil'),
            selectedColor: AppColors.vibrantPink,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ⚙️ DASHBOARD ADMINISTRADOR
  // ==========================================
  Widget _buildAdminDashboard(BuildContext context, UIProvider ui) {
    final List<Widget> screens = [
      const AdminDashboard(),
      const ManageUsersScreen(),
      const ManageCoursesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: screens[ui.adminSelectedIndex],
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: ui.adminSelectedIndex,
        onTap: ui.setAdminIndex,
        items: [
          SalomonBottomBarItem(
            icon: const Icon(Icons.analytics_outlined),
            title: const Text('Resumen'),
            selectedColor: AppColors.neonPurple,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.people_alt_outlined),
            title: const Text('Usuarios'),
            selectedColor: AppColors.electricBlue,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.school_outlined),
            title: const Text('Cursos'),
            selectedColor: AppColors.vibrantPink,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.person_outline),
            title: const Text('Perfil'),
            selectedColor: AppColors.neonPurple,
          ),
        ],
      ),
    );
  }
}
