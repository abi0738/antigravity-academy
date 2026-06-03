import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../../core/constants.dart';
import '../../../models/class_model.dart';
import '../../../models/material_model.dart';
import '../../../providers/course_provider.dart';
import '../../../providers/progress_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/glass_card.dart';
import '../../../widgets/neon_button.dart';

class ClassViewerScreen extends StatefulWidget {
  final ClassModel lesson;
  final String enrollmentId;
  final bool isGuest;

  const ClassViewerScreen({
    Key? key,
    required this.lesson,
    required this.enrollmentId,
    this.isGuest = false,
  }) : super(key: key);

  @override
  State<ClassViewerScreen> createState() => _ClassViewerScreenState();
}

class _ClassViewerScreenState extends State<ClassViewerScreen> {
  List<MaterialModel> _materials = [];
  bool _completedLocally = false;
  YoutubePlayerController? _youtubeController;
  bool _isVideoLoading = true;
  String? _videoError;

  @override
  void initState() {
    super.initState();
    _loadMaterials();
    _initializeYoutubePlayer();
  }

  @override
  void dispose() {
    _youtubeController?.dispose();
    super.dispose();
  }

  void _initializeYoutubePlayer() {
    // Verifica si hay video URL
    if (widget.lesson.videoUrl == null || widget.lesson.videoUrl!.isEmpty) {
      setState(() {
        _isVideoLoading = false;
        _videoError = 'No hay video disponible';
      });
      return;
    }

    final videoUrl = widget.lesson.videoUrl!;
    debugPrint('Intentando cargar video: $videoUrl');

    // Verifica si es URL de YouTube
    if (videoUrl.contains('youtube.com') || videoUrl.contains('youtu.be')) {
      try {
        // Intenta extraer el video ID de diferentes formas
        String? videoId;
        
        if (videoUrl.contains('youtu.be/')) {
          // Formato: https://youtu.be/VIDEO_ID
          videoId = videoUrl.split('youtu.be/')[1].split('?')[0];
        } else if (videoUrl.contains('v=')) {
          // Formato: https://www.youtube.com/watch?v=VIDEO_ID
          videoId = videoUrl.split('v=')[1].split('&')[0];
        } else {
          // Usa el método estándar
          videoId = YoutubePlayer.convertUrlToId(videoUrl);
        }
        
        debugPrint('Video ID extraído: $videoId');
        
        if (videoId != null && videoId.isNotEmpty) {
          _youtubeController = YoutubePlayerController(
            initialVideoId: videoId,
            flags: const YoutubePlayerFlags(
              autoPlay: false,
              mute: false,
              enableCaption: true,
              loop: false,
            ),
          );
          setState(() {
            _isVideoLoading = false;
          });
        } else {
          debugPrint('No se pudo extraer el video ID');
          setState(() {
            _isVideoLoading = false;
            _videoError = 'No se pudo cargar el video de YouTube';
          });
          _showErrorSnackBar('No se pudo cargar el video de YouTube');
        }
      } catch (e) {
        debugPrint('Error al inicializar YouTube Player: $e');
        setState(() {
          _isVideoLoading = false;
          _videoError = 'Error al cargar el reproductor de video';
        });
        _showErrorSnackBar('Error al cargar el reproductor de video');
      }
    } else {
      debugPrint('URL no es de YouTube: $videoUrl');
      setState(() {
        _isVideoLoading = false;
        _videoError = 'Formato de video no soportado';
      });
    }
  }

  void _showErrorSnackBar(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    });
  }

  Future<void> _loadMaterials() async {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    final materials = await courseProvider.getMaterialsForClass(widget.lesson.id);
    
    // Si la clase no tiene materiales precargados, agregar uno por defecto para demostración
    if (materials.isEmpty) {
      final defaultMat = MaterialModel(
        id: 'mock_mat_${widget.lesson.id}',
        idClase: widget.lesson.id,
        nombre: 'Guía de Pasos en PDF (${widget.lesson.titulo})',
        tipo: 'pdf',
        imagen: '',
        urlArchivo: 'https://www.google.com/search?q=dance+steps+pdf',
        fechaSubida: DateTime.now(),
      );
      setState(() {
        _materials = [defaultMat];
      });
    } else {
      setState(() {
        _materials = materials;
      });
    }
  }

  void _openFile(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el enlace.')),
      );
    }
  }

  void _completeLesson() async {
    if (widget.isGuest) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Los invitados no guardan progreso. ¡Inscríbete!')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);

    await progressProvider.completeClass(
      uidUsuario: authProvider.currentUser!.uid,
      idInscripcion: widget.enrollmentId,
      idClase: widget.lesson.id,
      idCurso: widget.lesson.idCurso,
    );

    setState(() {
      _completedLocally = true;
    });

    _showCelebrationDialog();
  }

  void _showCelebrationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            borderColor: AppColors.electricBlue,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 80,
                  color: Colors.amber,
                ),
                const SizedBox(height: 16),
                const Text(
                  '¡Excelente Ritmo! 💃🎉',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Has completado esta lección de baile con éxito. Sigue practicando para perfeccionar el estilo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.grayText, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Cerrar diálogo
                    Navigator.pop(context); // Volver al curso
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonPurple,
                  ),
                  child: const Text('CONTINUAR ENTRENANDO'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final progressProvider = Provider.of<ProgressProvider>(context);
    final bool isCompleted = progressProvider.getCompletedClassesIds(widget.enrollmentId).contains(widget.lesson.id) || _completedLocally;

    return Scaffold(
      appBar: AppBar(
        title: Text('Clase ${widget.lesson.orden}'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Imagen Educativa de la Clase
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: widget.lesson.imagenClase.isNotEmpty 
                            ? widget.lesson.imagenClase 
                            : AppAssets.placeholderUser,
                        fit: BoxFit.cover,
                        errorWidget: (c, u, e) => Container(color: Colors.white10),
                      ),
                      Container(
                        color: Colors.black38,
                      ),
                      Positioned(
                        bottom: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.electricBlue, width: 1),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.image_outlined, color: AppColors.electricBlue, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'MATERIAL GRÁFICO',
                                style: TextStyle(color: AppColors.electricBlue, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 2. Título de la Clase
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.lesson.titulo,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.electricBlue.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check, color: AppColors.electricBlue, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'COMPLETO',
                            style: TextStyle(color: AppColors.electricBlue, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // 3. Guía de Pasos / Coreografía Escrita
              const Text(
                'Guía de Entrenamiento Técnico',
                style: TextStyle(color: AppColors.electricBlue, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                widget.lesson.descripcion,
                style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 16),
              
              const Text(
                'Ejercicios Recomendados:\n'
                '1. Calentamiento articular durante 5 minutos centrado en tobillos y caderas.\n'
                '2. Practica el marcaje del paso básico sin música prestando atención a la flexión de rodillas.\n'
                '3. Incorpora el tiempo musical e intenta realizar la secuencia en parejas o solitario 10 veces seguidas.',
                style: TextStyle(color: AppColors.grayText, fontSize: 12, height: 1.5),
              ),
              const SizedBox(height: 32),

              // 4. Video Tutorial (if available)
              if (widget.lesson.videoUrl != null && widget.lesson.videoUrl!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Video Tutorial',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    
                    // Estado de carga
                    if (_isVideoLoading)
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black26,
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(color: AppColors.electricBlue),
                              SizedBox(height: 12),
                              Text(
                                'Cargando video...',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      )
                    // Reproductor de YouTube
                    else if (_youtubeController != null)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: YoutubePlayer(
                            controller: _youtubeController!,
                            showVideoProgressIndicator: true,
                            progressIndicatorColor: AppColors.neonPurple,
                            onReady: () {
                              debugPrint('YouTube Player está listo');
                            },
                            onEnded: (data) {
                              debugPrint('Video terminado');
                            },
                          ),
                        ),
                      )
                    // Error o fallback - Abrir externamente
                    else
                      GestureDetector(
                        onTap: () {
                          debugPrint('Abriendo URL externa: ${widget.lesson.videoUrl}');
                          _openFile(widget.lesson.videoUrl!);
                        },
                        child: Container(
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white24),
                            color: Colors.black26,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Miniature
                              if (widget.lesson.miniaturaVideo != null && widget.lesson.miniaturaVideo!.isNotEmpty)
                                CachedNetworkImage(
                                  imageUrl: widget.lesson.miniaturaVideo!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorWidget: (context, url, error) => Container(
                                    color: Colors.black38,
                                    child: const Icon(Icons.video_library, size: 48, color: Colors.grey),
                                  ),
                                )
                              else
                                Container(
                                  color: Colors.black38,
                                  child: const Icon(Icons.play_circle_outline, size: 64, color: Colors.white70),
                                ),
                              
                              // Botón de play
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                              
                              // Texto de ayuda
                              Positioned(
                                bottom: 16,
                                left: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  margin: const EdgeInsets.symmetric(horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _videoError ?? 'Toca para abrir en YouTube',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),

              const Text(
                'Recursos y Materiales de Apoyo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              
              _materials.isEmpty
                  ? const Text('Cargando recursos...', style: TextStyle(color: AppColors.grayText))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _materials.length,
                      itemBuilder: (context, index) {
                        final mat = _materials[index];
                        return Card(
                          color: const Color(0xFF1E1E22).withOpacity(0.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: ListTile(
                            leading: Icon(
                              mat.tipo == 'pdf' 
                                  ? Icons.picture_as_pdf_outlined 
                                  : Icons.link_rounded,
                              color: AppColors.vibrantPink,
                            ),
                            title: Text(
                              mat.nombre,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            subtitle: const Text(
                              'Presiona para descargar / abrir el recurso',
                              style: TextStyle(color: AppColors.grayText, fontSize: 11),
                            ),
                            trailing: const Icon(Icons.download_rounded, color: Colors.white38),
                            onTap: () => _openFile(mat.urlArchivo),
                          ),
                        );
                      },
                    ),
              
              // 5. Botón de Completar Clase
              const SizedBox(height: 48),
              if (!isCompleted)
                NeonButton(
                  text: 'MARCAR LECCIÓN COMO COMPLETADA',
                  onPressed: _completeLesson,
                ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}