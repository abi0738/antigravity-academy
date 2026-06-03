import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/course_provider.dart';
import '../../../providers/progress_provider.dart';
import '../../../providers/admin_provider.dart';
import '../../../widgets/glass_card.dart';
import '../../../models/user_model.dart';
import '../../../models/course_model.dart';
import '../../../models/category_model.dart';
import '../../../models/instructor_model.dart';
import '../../../models/payment_model.dart';
import '../../../models/enrollment_model.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);
    
    await Future.wait([
      adminProvider.loadAllUsers(),
      adminProvider.loadAllInstructors(),
      adminProvider.loadAllCategories(),
      adminProvider.loadAllEnrollments(),
      adminProvider.loadAllClasses(),
      courseProvider.loadCourses(),
      progressProvider.loadAllPayments(),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final adminProvider = Provider.of<AdminProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);
    final progressProvider = Provider.of<ProgressProvider>(context);

    final totalUsers = adminProvider.allUsers.length;
    final totalCourses = courseProvider.courses.length;
    final totalInstructors = adminProvider.allInstructors.length;
    final payments = progressProvider.allPayments;
    
    double totalRevenue = 0.0;
    for (var p in payments) {
      if (p.estado == 'Aprobado') {
        totalRevenue += p.monto;
      }
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              FadeInDown(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Panel de Administración 🎯',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${authProvider.currentUser?.nombre ?? 'Administrador'}, gestiona toda la plataforma',
                            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                          ),
                        ],
                      ),
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: getProfileImageProvider(authProvider.currentUser?.fotoPerfil),
                      ),
                    ],
                  ),
                ),
              ),

              // KPIs
              FadeInUp(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _buildKPICard('Usuarios', '$totalUsers', Icons.people_outline, AppColors.neonPurple),
                      _buildKPICard('Cursos', '$totalCourses', Icons.music_video_outlined, AppColors.electricBlue),
                      _buildKPICard('Instructores', '$totalInstructors', Icons.portrait_outlined, Colors.orangeAccent),
                      _buildKPICard('Ingresos', '\$${totalRevenue.toStringAsFixed(2)}', Icons.monetization_on_outlined, AppColors.vibrantPink),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Tabs
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  onTap: (index) {
                    setState(() {
                      _selectedTab = index;
                    });
                  },
                  labelColor: AppColors.electricBlue,
                  unselectedLabelColor: Colors.white54,
                  indicator: BoxDecoration(
                    color: AppColors.electricBlue.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tabs: const [
                    Tab(text: '📊 Dashboard', icon: Icon(Icons.dashboard)),
                    Tab(text: '👥 Usuarios', icon: Icon(Icons.people)),
                    Tab(text: '👨‍🏫 Instructores', icon: Icon(Icons.school)),
                    Tab(text: '🎓 Cursos', icon: Icon(Icons.music_video)),
                    Tab(text: '📚 Categorías', icon: Icon(Icons.category)),
                    Tab(text: '💰 Pagos', icon: Icon(Icons.payment)),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Dashboard
                    _buildDashboardTab(adminProvider, courseProvider, progressProvider),
                    
                    // Usuarios
                    _buildUsersTab(adminProvider),
                    
                    // Instructores
                    _buildInstructorsTab(adminProvider),
                    
                    // Cursos
                    _buildCoursesTab(courseProvider),
                    
                    // Categorías
                    _buildCategoriesTab(adminProvider),
                    
                    // Pagos
                    _buildPaymentsTab(progressProvider),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardTab(AdminProvider adminProvider, CourseProvider courseProvider, ProgressProvider progressProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Estadísticas rápidas
          FadeInUp(
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Estadísticas de la Plataforma 📊',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      _buildStatItem('Total Usuarios', adminProvider.allUsers.length.toString(), Icons.people_outline),
                      _buildStatItem('Instructores', adminProvider.allInstructors.length.toString(), Icons.portrait_outlined),
                      _buildStatItem('Cursos', courseProvider.courses.length.toString(), Icons.music_video_outlined),
                      _buildStatItem('Clases', adminProvider.allClasses.length.toString(), Icons.class_outlined),
                      _buildStatItem('Categorías', adminProvider.allCategories.length.toString(), Icons.category_outlined),
                      _buildStatItem('Videos', adminProvider.getTotalVideos().toString(), Icons.video_library_outlined),
                      _buildStatItem('Inscripciones', adminProvider.allEnrollments.length.toString(), Icons.assignment_outlined),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Últimos usuarios registrados
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📝 Últimos Usuarios Registrados',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...adminProvider.allUsers.take(5).map((user) => ListTile(
                    leading: CircleAvatar(
                      backgroundImage: getProfileImageProvider(user.fotoPerfil),
                    ),
                    title: Text('${user.nombre} ${user.apellido}', style: const TextStyle(color: Colors.white)),
                    subtitle: Text(user.email, style: const TextStyle(color: AppColors.grayText, fontSize: 12)),
                    trailing: Chip(
                      label: Text(user.rol, style: const TextStyle(fontSize: 10)),
                      backgroundColor: user.rol == 'Administrador' ? Colors.red : (user.rol == 'Instructor' ? Colors.orange : Colors.green),
                    ),
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab(AdminProvider adminProvider) {
    return RefreshIndicator(
      onRefresh: () => adminProvider.loadAllUsers(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: adminProvider.allUsers.length,
        itemBuilder: (context, index) {
          final user = adminProvider.allUsers[index];
          return FadeInUp(
            delay: Duration(milliseconds: index * 50),
            child: Card(
              color: const Color(0xFF1E1E22).withOpacity(0.5),
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: getProfileImageProvider(user.fotoPerfil),
                ),
                title: Text('${user.nombre} ${user.apellido}', style: const TextStyle(color: Colors.white)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.email, style: const TextStyle(color: AppColors.grayText, fontSize: 12)),
                    Text('Tel: ${user.telefono}', style: const TextStyle(color: AppColors.grayText, fontSize: 10)),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Chip(
                      label: Text(user.rol, style: const TextStyle(fontSize: 10)),
                      backgroundColor: user.rol == 'Administrador' ? Colors.red : (user.rol == 'Instructor' ? Colors.orange : Colors.green),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.electricBlue, size: 20),
                      onPressed: () => _showEditUserDialog(user),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: () => _confirmDeleteUser(user),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInstructorsTab(AdminProvider adminProvider) {
    return RefreshIndicator(
      onRefresh: () => adminProvider.loadAllInstructors(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: adminProvider.allInstructors.length,
        itemBuilder: (context, index) {
          final instructor = adminProvider.allInstructors[index];
          return FadeInUp(
            delay: Duration(milliseconds: index * 50),
            child: Card(
              color: const Color(0xFF1E1E22).withOpacity(0.5),
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.school, color: Colors.white),
                ),
                title: Text(instructor.especialidad, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(instructor.biografia, maxLines: 2, style: const TextStyle(color: AppColors.grayText, fontSize: 12)),
                    Text('⭐ ${instructor.calificacionPromedio} • ${instructor.anosExperiencia} años', style: const TextStyle(color: Colors.orange, fontSize: 11)),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.electricBlue),
                      onPressed: () => _showEditInstructorDialog(instructor),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCoursesTab(CourseProvider courseProvider) {
    return RefreshIndicator(
      onRefresh: () => courseProvider.loadCourses(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: courseProvider.courses.length,
        itemBuilder: (context, index) {
          final course = courseProvider.courses[index];
          return FadeInUp(
            delay: Duration(milliseconds: index * 50),
            child: Card(
              color: const Color(0xFF1E1E22).withOpacity(0.5),
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    course.imagenPortada,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                ),
                title: Text(course.titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text(
                  '${course.nivel} • \$${course.precio.toStringAsFixed(2)} • ${course.totalClases} clases',
                  style: const TextStyle(color: AppColors.grayText, fontSize: 12),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Chip(
                      label: Text(course.publicado ? 'Publicado' : 'Borrador'),
                      backgroundColor: course.publicado ? Colors.green : Colors.orange,
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.electricBlue),
                      onPressed: () => _showEditCourseDialog(course),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDeleteCourse(course),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoriesTab(AdminProvider adminProvider) {
    return RefreshIndicator(
      onRefresh: () => adminProvider.loadAllCategories(),
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
        ),
        itemCount: adminProvider.allCategories.length,
        itemBuilder: (context, index) {
          final category = adminProvider.allCategories[index];
          return FadeInUp(
            delay: Duration(milliseconds: index * 50),
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              borderColor: Color(int.parse(category.color)).withOpacity(0.3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(int.parse(category.color)), Color(int.parse(category.color)).withOpacity(0.7)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Icon(Icons.category, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    category.nombre,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    category.descripcion,
                    style: const TextStyle(color: AppColors.grayText, fontSize: 10),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppColors.electricBlue, size: 18),
                        onPressed: () => _showEditCategoryDialog(category),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                        onPressed: () => _confirmDeleteCategory(category),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentsTab(ProgressProvider progressProvider) {
    final payments = progressProvider.allPayments;
    return RefreshIndicator(
      onRefresh: () => progressProvider.loadAllPayments(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: payments.length,
        itemBuilder: (context, index) {
          final pay = payments[index];
          return FadeInUp(
            delay: Duration(milliseconds: index * 50),
            child: Card(
              color: const Color(0xFF1E1E22).withOpacity(0.5),
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: pay.estado == 'Aprobado' ? Colors.green : Colors.orange,
                  child: const Icon(Icons.payment, color: Colors.white, size: 20),
                ),
                title: Text(
                  'Referencia: ${pay.referenciaTransaccion}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Método: ${pay.metodoPago}', style: const TextStyle(color: AppColors.grayText, fontSize: 12)),
                    Text('Fecha: ${pay.fechaPago.day}/${pay.fechaPago.month}/${pay.fechaPago.year}', style: const TextStyle(color: AppColors.grayText, fontSize: 10)),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '\$${pay.monto.toStringAsFixed(2)}',
                      style: const TextStyle(color: AppColors.vibrantPink, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: pay.estado == 'Aprobado' ? Colors.green : Colors.orange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        pay.estado.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Diálogos de edición
  void _showEditUserDialog(UserModel user) {
    // Implementar diálogo de edición
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Editar Usuario'),
      content: Text('Editar usuario: ${user.nombre} ${user.apellido}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      ],
    ));
  }

  void _showEditInstructorDialog(InstructorModel instructor) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Editar Instructor'),
      content: Text('Editar instructor: ${instructor.especialidad}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      ],
    ));
  }

  void _showEditCourseDialog(CourseModel course) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Editar Curso'),
      content: Text('Editar curso: ${course.titulo}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      ],
    ));
  }

  void _showEditCategoryDialog(CategoryModel category) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Editar Categoría'),
      content: Text('Editar categoría: ${category.nombre}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      ],
    ));
  }

  void _confirmDeleteUser(UserModel user) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Eliminar Usuario'),
      content: Text('¿Eliminar a ${user.nombre} ${user.apellido}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        TextButton(onPressed: () async {
          await Provider.of<AdminProvider>(context, listen: false).deleteUser(user.uid);
          Navigator.pop(context);
        }, child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
      ],
    ));
  }

  void _confirmDeleteCourse(CourseModel course) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Eliminar Curso'),
      content: Text('¿Eliminar el curso ${course.titulo}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        TextButton(onPressed: () async {
          await Provider.of<CourseProvider>(context, listen: false).deleteCourse(course.id);
          Navigator.pop(context);
        }, child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
      ],
    ));
  }

  void _confirmDeleteCategory(CategoryModel category) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Eliminar Categoría'),
      content: Text('¿Eliminar la categoría ${category.nombre}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        TextButton(onPressed: () async {
          // Implementar eliminación
          Navigator.pop(context);
        }, child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
      ],
    ));
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.electricBlue, size: 24),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: AppColors.grayText, fontSize: 10)),
      ],
    );
  }

  Widget _buildKPICard(String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      borderColor: color.withOpacity(0.15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.grayText, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              Icon(icon, color: color, size: 16),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}