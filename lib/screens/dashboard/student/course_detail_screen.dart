import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants.dart';
import '../../../models/class_model.dart';
import '../../../models/instructor_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/course_provider.dart';
import '../../../providers/progress_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/review_model.dart';
import '../../../services/db_service.dart';
import '../../../widgets/glass_card.dart';
import '../../../widgets/neon_button.dart';
import 'payment_screen.dart';
import 'class_viewer_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({Key? key}) : super(key: key);

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final _commentController = TextEditingController();
  double _userRating = 5.0;
  List<ClassModel> _classesList = [];
  UserModel? _instructorUser;
  InstructorModel? _instructorDetails;

  @override
  void initState() {
    super.initState();
    _loadCourseDetails();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadCourseDetails() async {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);

    if (courseProvider.selectedCourse == null) return;
    final course = courseProvider.selectedCourse!;

    // 1. Cargar clases del curso
    final classes = await courseProvider.getClassesForCourse(course.id);

    // 2. Cargar datos del instructor desde Firestore
    UserModel? instructorUser;
    InstructorModel? instructorDetails;
    try {
      instructorUser = await DBService.instance.getUser(course.idInstructor);
      instructorDetails = await DBService.instance.getInstructor(course.idInstructor);
    } catch (e) {
      debugPrint('CourseDetail: Error cargando instructor: $e');
    }

    // 3. Cargar reseñas
    await progressProvider.getReviewsForCourse(course.id);

    if (mounted) {
      setState(() {
        _classesList = classes;
        _instructorUser = instructorUser;
        _instructorDetails = instructorDetails;
      });
    }
  }

  void _submitReview() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);

    if (_commentController.text.trim().isEmpty) return;

    await progressProvider.addReview(
      uidUsuario: authProvider.currentUser!.uid,
      idCurso: courseProvider.selectedCourse!.id,
      calificacion: _userRating,
      comentario: _commentController.text.trim(),
    );

    _commentController.clear();
    setState(() {
      _userRating = 5.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);
    final progressProvider = Provider.of<ProgressProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    
    final course = courseProvider.selectedCourse;
    if (course == null) {
      return const Scaffold(body: Center(child: Text('Curso no seleccionado')));
    }

    final bool enrolled = progressProvider.isEnrolled(course.id);
    final enrollment = progressProvider.getEnrollmentForCourse(course.id);
    final reviews = progressProvider.courseReviews[course.id] ?? [];
    double avgRating = 0.0;
    if (reviews.isNotEmpty) {
      avgRating = reviews.map((r) => r.calificacion).reduce((a, b) => a + b) / reviews.length;
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: Stack(
          children: [
            // 1. Imagen de Fondo de Portada
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 280,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: course.banner.isNotEmpty ? course.banner : course.imagenPortada,
                    fit: BoxFit.cover,
                    errorWidget: (c, u, e) => Container(color: Colors.white10),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.8),
                          AppColors.darkBg,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // 2. Contenido Scrollable
            SafeArea(
              child: Column(
                children: [
                  // App Bar Personalizado
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          'Detalle del Curso',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        IconButton(
                          icon: const Icon(Icons.share_outlined, color: Colors.white),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  
                  // Cuerpo principal scrollable
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 120), // Espacio para el fondo
                          
                          // Título y categoría
                          Text(
                            course.titulo,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          // Chips de Metadata (Nivel, Clases, Calificación)
                          Row(
                            children: [
                              _buildMetaChip(course.nivel, AppColors.electricBlue),
                              const SizedBox(width: 8),
                              _buildMetaChip('${_classesList.length} Clases', AppColors.neonPurple),
                              const SizedBox(width: 8),
                              _buildMetaChip('⭐ ${avgRating > 0 ? avgRating.toStringAsFixed(1) : 'Nuevo'}', Colors.amber),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          // Descripción
                          const Text(
                            'Acerca de este curso',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            course.descripcion,
                            style: const TextStyle(color: AppColors.grayText, fontSize: 13, height: 1.4),
                          ),
                          const SizedBox(height: 24),
                          
                          // Instructor (Carlos Valdez)
                          const Text(
                            'Tu Instructor',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          GlassCard(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundImage: getProfileImageProvider(_instructorUser?.fotoPerfil),
                                  backgroundColor: Colors.white10,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _instructorUser != null
                                            ? '${_instructorUser!.nombre} ${_instructorUser!.apellido}'
                                            : 'Instructor',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _instructorDetails?.especialidad ?? 'Especialista en Baile',
                                        style: const TextStyle(color: AppColors.electricBlue, fontSize: 12, fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _instructorDetails?.biografia ?? 'Instructor apasionado con años de experiencia.',
                                        style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11, height: 1.2),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Temario / Clases
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Contenido del Curso',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              if (enrolled)
                                Text(
                                  'Progreso: ${enrollment?.progresoPorcentaje.toStringAsFixed(0)}%',
                                  style: const TextStyle(color: AppColors.electricBlue, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          
                          _classesList.isEmpty
                              ? const Text('Cargando temario...', style: TextStyle(color: AppColors.grayText))
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _classesList.length,
                                  itemBuilder: (context, index) {
                                    final cl = _classesList[index];
                                    final bool canAccess = enrolled || cl.esGratuita;
                                    
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10.0),
                                      child: ListTile(
                                        tileColor: const Color(0xFF1E1E22).withOpacity(0.5),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                        leading: Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: canAccess
                                                ? AppColors.neonPurple.withOpacity(0.2)
                                                : Colors.white10,
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${cl.orden}',
                                              style: TextStyle(
                                                color: canAccess ? AppColors.neonPurple : AppColors.grayText,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          cl.titulo,
                                          style: TextStyle(
                                            color: canAccess ? Colors.white : Colors.white38,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        subtitle: Text(
                                          cl.descripcion,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11, color: AppColors.grayText),
                                        ),
                                        trailing: Icon(
                                          canAccess
                                              ? Icons.play_arrow_rounded
                                              : Icons.lock_outline_rounded,
                                          color: canAccess ? AppColors.vibrantPink : Colors.white24,
                                        ),
                                        onTap: () {
                                          if (canAccess) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => ClassViewerScreen(
                                                  lesson: cl,
                                                  enrollmentId: enrollment?.id ?? 'guest_view',
                                                  isGuest: !enrolled,
                                                ),
                                              ),
                                            ).then((_) => _loadCourseDetails()); // Recargar al volver
                                          } else {
                                            _showLockedDialog();
                                          }
                                        },
                                      ),
                                    );
                                  },
                                ),
                          
                          // Reseñas del Curso
                          const SizedBox(height: 32),
                          const Text(
                            'Valoraciones de Alumnos',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          
                          // Formulario de reseña si está inscrito
                          if (enrolled) ...[
                            GlassCard(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Escribe tu opinión 🌟',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Text('Calificación: ', style: TextStyle(color: AppColors.grayText, fontSize: 12)),
                                      DropdownButton<double>(
                                        value: _userRating,
                                        dropdownColor: const Color(0xFF1E1E22),
                                        items: [5.0, 4.0, 3.0, 2.0, 1.0].map((double val) {
                                          return DropdownMenuItem<double>(
                                            value: val,
                                            child: Text('⭐ $val', style: const TextStyle(color: Colors.white)),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setState(() {
                                              _userRating = val;
                                            });
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                  TextField(
                                    controller: _commentController,
                                    style: const TextStyle(color: Colors.white, fontSize: 13),
                                    decoration: const InputDecoration(
                                      hintText: '¿Qué te pareció este curso?',
                                      hintStyle: TextStyle(color: Colors.white24),
                                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: _submitReview,
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      backgroundColor: AppColors.neonPurple,
                                    ),
                                    child: const Text('PUBLICAR RESEÑA', style: TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          
                          // Lista de opiniones
                          // Carga opiniones simuladas o Firestore
                          ...progressProvider.isLoading
                              ? [const CircularProgressIndicator()]
                              : (reviews.isNotEmpty
                                  ? reviews.map((r) => ReviewItem(review: r)).toList()
                                  : [
                                      const Center(child: Text('Aún no hay opiniones de este curso.', style: TextStyle(color: AppColors.grayText, fontSize: 12))),
                                    ]),
                          const SizedBox(height: 80), // Espacio inferior para botón flotante de inscripción
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // 3. Botón Flotante de Compra si no está inscrito
            if (!enrolled)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: NeonButton(
                  text: 'INSCRIBIRME POR \$${course.precio.toStringAsFixed(2)}',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentScreen(course: course),
                      ),
                    ).then((_) => _loadCourseDetails()); // Recargar
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showLockedDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E22),
          title: const Text('Clase Bloqueada 🔒', style: TextStyle(color: Colors.white)),
          content: const Text(
            'Esta lección es exclusiva para estudiantes inscritos en el curso. Inscríbete ahora para desbloquear todo el material.',
            style: TextStyle(color: AppColors.grayText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar', style: TextStyle(color: AppColors.vibrantPink)),
            ),
          ],
        );
      },
    );
  }
}

class ReviewItem extends StatelessWidget {
  final ReviewModel review;

  const ReviewItem({
    Key? key,
    required this.review,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: DBService.instance.getUser(review.uidUsuario),
      builder: (context, snapshot) {
        final user = snapshot.data;
        final name = user != null ? '${user.nombre} ${user.apellido}' : 'Usuario Anónimo';
        final photo = user != null && user.fotoPerfil.isNotEmpty ? user.fotoPerfil : AppAssets.placeholderUser;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundImage: getProfileImageProvider(photo),
                backgroundColor: Colors.white10,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 2),
                            Text('${review.calificacion}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${review.fechaResena.day}/${review.fechaResena.month}/${review.fechaResena.year}', 
                      style: const TextStyle(color: Colors.white30, fontSize: 10)
                    ),
                    const SizedBox(height: 6),
                    Text(review.comentario, style: const TextStyle(color: AppColors.grayText, fontSize: 12, height: 1.3)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
