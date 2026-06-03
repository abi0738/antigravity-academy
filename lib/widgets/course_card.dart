import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/course_model.dart';
import '../core/constants.dart';
import '../providers/progress_provider.dart';
import '../providers/auth_provider.dart';
import 'glass_card.dart';

class CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;

  const CourseCard({
    Key? key,
    required this.course,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progressProvider = Provider.of<ProgressProvider>(context);
    
    // Verificar si el usuario está inscrito
    final bool enrolled = progressProvider.isEnrolled(course.id);
    
    // Color según el nivel
    Color levelColor;
    switch (course.nivel) {
      case 'Principiante':
        levelColor = AppColors.electricBlue;
        break;
      case 'Intermedio':
        levelColor = Colors.orangeAccent;
        break;
      case 'Avanzado':
        levelColor = AppColors.vibrantPink;
        break;
      default:
        levelColor = AppColors.neonPurple;
    }

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Portada con tags
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: course.imagenPortada,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 160,
                      color: Colors.white12,
                      child: const Center(
                        child: CircularProgressIndicator(color: AppColors.neonPurple),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 160,
                      color: Colors.white10,
                      child: const Icon(Icons.broken_image, size: 50, color: AppColors.neonPurple),
                    ),
                  ),
                ),
                // Badge de nivel
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: levelColor, width: 1),
                    ),
                    child: Text(
                      course.nivel.toUpperCase(),
                      style: TextStyle(
                        color: levelColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
                // Badge de Inscrito
                if (enrolled)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_outline, size: 12, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'INSCRITO',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            
            // 2. Información del curso
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.softWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    course.descripcion,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.grayText,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Fila inferior: Clases, Calificación y Precio
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Clases
                      Row(
                        children: [
                          const Icon(Icons.play_circle_outline, size: 16, color: AppColors.electricBlue),
                          const SizedBox(width: 4),
                          Text(
                            '${course.totalClases} clases',
                            style: const TextStyle(
                              color: AppColors.softWhite,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      // Estrellas
                      const Row(
                        children: [
                          Icon(Icons.star, size: 16, color: Colors.amber),
                          SizedBox(width: 2),
                          Text(
                            '4.9',
                            style: TextStyle(
                              color: AppColors.softWhite,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      // Precio o "Gratis"
                      Text(
                        enrolled
                            ? 'DISPONIBLE'
                            : course.precio == 0.0
                                ? 'GRATIS'
                                : '\$${course.precio.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: enrolled ? AppColors.electricBlue : AppColors.vibrantPink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
