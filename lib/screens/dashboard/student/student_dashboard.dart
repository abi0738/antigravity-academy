import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/course_provider.dart';
import '../../../providers/progress_provider.dart';
import '../../../widgets/course_card.dart';
import '../../../widgets/glass_card.dart';
import '../../../routes/app_routes.dart';
import 'course_detail_screen.dart';
import '../../../models/category_model.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({Key? key}) : super(key: key);

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  String _selectedCategory = 'Todos';
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Cargar datos de progreso del estudiante al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        Provider.of<ProgressProvider>(context, listen: false)
            .loadStudentData(authProvider.currentUser!.uid);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);
    final user = authProvider.currentUser;

    // Filtrar cursos por categoría y búsqueda
    final filteredCourses = courseProvider.courses.where((course) {
      final category = courseProvider.categories.firstWhere(
        (c) => c.id == course.idCategoria,
        orElse: () => CategoryModel(id: '', nombre: '', descripcion: '', imagen: '', color: ''),
      );
      final matchesCategory = _selectedCategory == 'Todos' || category.nombre == _selectedCategory;
      final matchesSearch = course.titulo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          course.descripcion.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch && course.publicado;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await courseProvider.refreshAll();
            if (user != null) {
              await Provider.of<ProgressProvider>(context, listen: false).loadStudentData(user.uid);
            }
          },
          color: AppColors.neonPurple,
          backgroundColor: AppColors.darkBg,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Cabecera con Nombre y Foto de Perfil
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FadeInLeft(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¡Hola, ${user?.nombre ?? "Dancer"}! 👋',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '¿Qué ritmo bailaremos hoy?',
                            style: TextStyle(
                              color: AppColors.grayText,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FadeInRight(
                      child: CircleAvatar(
                        radius: 24,
                        backgroundImage: getProfileImageProvider(user?.fotoPerfil),
                        backgroundColor: AppColors.neonPurple.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 2. Banner Promocional con Glassmorphism
                FadeInDown(
                  child: GlassCard(
                    padding: const EdgeInsets.all(20),
                    borderColor: AppColors.neonPurple.withOpacity(0.3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'PREMIUM CLUB',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Aprende de los Campeones',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Accede a clases exclusivas en video y descarga materiales visuales únicos.',
                                style: TextStyle(
                                  color: AppColors.grayText,
                                  fontSize: 11,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.workspace_premium_rounded,
                          size: 60,
                          color: AppColors.vibrantPink,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Barra de Búsqueda
                FadeInUp(
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF1E1E22),
                        hintText: 'Buscar Salsa, Bachata, giros...',
                        hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                        prefixIcon: const Icon(Icons.search, color: AppColors.neonPurple),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: Colors.white54),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 4. Filtro de Categorías Horizontal
                const Text(
                  'Categorías de Baile',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 45,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: courseProvider.categories.length + 1,
                    itemBuilder: (context, index) {
                      final name = index == 0 ? 'Todos' : courseProvider.categories[index - 1].nombre;
                      final isSelected = _selectedCategory == name;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10.0),
                        child: ChoiceChip(
                          label: Text(
                            name,
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppColors.grayText,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = name;
                            });
                          },
                          selectedColor: AppColors.neonPurple,
                          backgroundColor: const Color(0xFF1E1E22),
                          elevation: 2,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // 5. Grid/Lista de Cursos
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedCategory == 'Todos'
                          ? 'Cursos Disponibles (${filteredCourses.length})'
                          : 'Cursos de $_selectedCategory (${filteredCourses.length})',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                filteredCourses.isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        width: double.infinity,
                        alignment: Alignment.center,
                        child: const Column(
                          children: [
                            Icon(Icons.sentiment_dissatisfied_rounded, size: 48, color: AppColors.grayText),
                            SizedBox(height: 10),
                            Text(
                              'No se encontraron cursos.',
                              style: TextStyle(color: AppColors.grayText, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredCourses.length,
                        itemBuilder: (context, index) {
                          final c = filteredCourses[index];
                          return CourseCard(
                            course: c,
                            onTap: () {
                              courseProvider.selectCourse(c);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CourseDetailScreen(),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
