class InstructorModel {
  final String id; // ID de documento Firestore
  final String uidUsuario; // UID en la colección 'users'
  final String biografia;
  final String especialidad;
  final int anosExperiencia;
  final List<String> certificaciones;
  final double calificacionPromedio;

  InstructorModel({
    required this.id,
    required this.uidUsuario,
    required this.biografia,
    required this.especialidad,
    required this.anosExperiencia,
    required this.certificaciones,
    required this.calificacionPromedio,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid_usuario': uidUsuario,
      'biografia': biografia,
      'especialidad': especialidad,
      'anos_experiencia': anosExperiencia,
      'certificaciones': certificaciones,
      'calificacion_promedio': calificacionPromedio,
    };
  }

  factory InstructorModel.fromMap(String id, Map<String, dynamic> map) {
    return InstructorModel(
      id: id,
      uidUsuario: map['uid_usuario'] ?? '',
      biografia: map['biografia'] ?? '',
      especialidad: map['especialidad'] ?? '',
      anosExperiencia: map['anos_experiencia'] is int 
          ? map['anos_experiencia'] 
          : int.tryParse(map['anos_experiencia']?.toString() ?? '0') ?? 0,
      certificaciones: List<String>.from(map['certificaciones'] ?? []),
      calificacionPromedio: map['calificacion_promedio'] is num 
          ? (map['calificacion_promedio'] as num).toDouble() 
          : double.tryParse(map['calificacion_promedio']?.toString() ?? '0.0') ?? 0.0,
    );
  }
}
