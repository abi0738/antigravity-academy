// models/class_model.dart
class ClassModel {
  final String id;
  final String idCurso;
  final String titulo;
  final String descripcion;
  final String imagenClase;
  final int orden;
  final bool esGratuita;
  final String videoUrl;
  final String miniaturaVideo;

  ClassModel({
    required this.id,
    required this.idCurso,
    required this.titulo,
    required this.descripcion,
    required this.imagenClase,
    required this.orden,
    required this.esGratuita,
    this.videoUrl = '',
    this.miniaturaVideo = '',
  });

  // ✅ AGREGAR ESTE MÉTODO
  ClassModel copyWith({
    String? id,
    String? idCurso,
    String? titulo,
    String? descripcion,
    String? imagenClase,
    int? orden,
    bool? esGratuita,
    String? videoUrl,
    String? miniaturaVideo,
  }) {
    return ClassModel(
      id: id ?? this.id,
      idCurso: idCurso ?? this.idCurso,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      imagenClase: imagenClase ?? this.imagenClase,
      orden: orden ?? this.orden,
      esGratuita: esGratuita ?? this.esGratuita,
      videoUrl: videoUrl ?? this.videoUrl,
      miniaturaVideo: miniaturaVideo ?? this.miniaturaVideo,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_curso': idCurso,
      'titulo': titulo,
      'descripcion': descripcion,
      'imagen_clase': imagenClase,
      'orden': orden,
      'es_gratuita': esGratuita,
      'video_url': videoUrl,
      'miniatura_video': miniaturaVideo,
    };
  }

  factory ClassModel.fromMap(String id, Map<String, dynamic> map) {
    return ClassModel(
      id: id,
      idCurso: map['id_curso'] ?? '',
      titulo: map['titulo'] ?? '',
      descripcion: map['descripcion'] ?? '',
      imagenClase: map['imagen_clase'] ?? '',
      orden: map['orden'] ?? 0,
      esGratuita: map['es_gratuita'] ?? false,
      videoUrl: map['video_url'] ?? '',
      miniaturaVideo: map['miniatura_video'] ?? '',
    );
  }
}