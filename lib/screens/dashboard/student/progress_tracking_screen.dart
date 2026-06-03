import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/progress_provider.dart';
import '../../../providers/course_provider.dart';
import '../../../widgets/glass_card.dart';
import 'course_detail_screen.dart';
import '../../../models/course_model.dart';

class ProgressTrackingScreen extends StatelessWidget {
  const ProgressTrackingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final progressProvider = Provider.of<ProgressProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);

    final enrollments = progressProvider.userEnrollments;
    
    // Contar total de clases completadas
    int totalCompletedClasses = 0;
    for (var en in enrollments) {
      totalCompletedClasses += progressProvider.getCompletedClassesIds(en.id).length;
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInDown(
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mi Progreso Académico 📈',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Sigue de cerca tu evolución dancística',
                        style: TextStyle(color: AppColors.grayText, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // KPIs Generales
                FadeInUp(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildKPICard(
                          'Cursos Activos',
                          '${enrollments.length}',
                          Icons.menu_book_outlined,
                          AppColors.neonPurple,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildKPICard(
                          'Pasos Domados',
                          '$totalCompletedClasses',
                          Icons.emoji_events_outlined,
                          AppColors.vibrantPink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Lista de cursos inscritos
                const Text(
                  'Mis Cursos Registrados',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                enrollments.isEmpty
                    ? FadeInUp(
                        child: GlassCard(
                          borderColor: Colors.white.withOpacity(0.05),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Column(
                              children: [
                                const Icon(Icons.class_outlined, size: 40, color: AppColors.grayText),
                                const SizedBox(height: 12),
                                const Text(
                                  'Aún no estás inscrito en ningún curso.',
                                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Ve al catálogo y comienza tu viaje hoy.',
                                  style: TextStyle(color: AppColors.grayText, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: enrollments.length,
                        itemBuilder: (context, index) {
                          final en = enrollments[index];
                          
                          // Buscar el curso correspondiente
                          final course = courseProvider.courses.firstWhere(
                            (c) => c.id == en.idCurso,
                            orElse: () => CourseModel(
                              id: '',
                              idInstructor: '',
                              idCategoria: '',
                              titulo: 'Curso Desconocido',
                              descripcion: '',
                              nivel: '',
                              precio: 0.0,
                              imagenPortada: AppAssets.salsaCover,
                              banner: '',
                              totalClases: 0,
                              fechaCreacion: DateTime.now(),
                              publicado: false,
                            ),
                          );

                          final completedCount = progressProvider.getCompletedClassesIds(en.id).length;

                          return FadeInUp(
                            delay: Duration(milliseconds: index * 100),
                            child: GestureDetector(
                              onTap: () {
                                courseProvider.selectCourse(course);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const CourseDetailScreen(),
                                  ),
                                );
                              },
                              child: GlassCard(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(14),
                                borderColor: AppColors.neonPurple.withOpacity(0.15),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: CachedNetworkImage(
                                        imageUrl: course.imagenPortada,
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                        errorWidget: (c, u, e) => Container(color: Colors.white.withOpacity(0.15)),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            course.titulo,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '$completedCount de ${course.totalClases} clases',
                                                style: const TextStyle(color: AppColors.grayText, fontSize: 11),
                                              ),
                                              Text(
                                                '${en.progresoPorcentaje.toStringAsFixed(0)}%',
                                                style: const TextStyle(color: AppColors.electricBlue, fontSize: 11, fontWeight: FontWeight.w800),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          
                                          // Barra de Progreso Neón
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(5),
                                            child: LinearProgressIndicator(
                                              value: en.progresoPorcentaje / 100.0,
                                              backgroundColor: Colors.white12,
                                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.neonPurple),
                                              minHeight: 6,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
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

  Widget _buildKPICard(String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: color.withOpacity(0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppColors.grayText, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
