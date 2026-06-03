import 'package:cloud_firestore/cloud_firestore.dart';

class EnrollmentModel {
  final String id;
  final String uidUsuario;
  final String idCurso;
  final DateTime fechaInscripcion;
  final double progresoPorcentaje;
  final String estado; // 'Activo', 'Completado', 'Cancelado'

  EnrollmentModel({
    required this.id,
    required this.uidUsuario,
    required this.idCurso,
    required this.fechaInscripcion,
    required this.progresoPorcentaje,
    required this.estado,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid_usuario': uidUsuario,
      'id_curso': idCurso,
      'fecha_inscripcion': fechaInscripcion,
      'progreso_porcentaje': progresoPorcentaje,
      'estado': estado,
    };
  }

  factory EnrollmentModel.fromMap(String id, Map<String, dynamic> map) {
    return EnrollmentModel(
      id: id,
      uidUsuario: map['uid_usuario'] ?? '',
      idCurso: map['id_curso'] ?? '',
      fechaInscripcion: map['fecha_inscripcion'] is Timestamp 
          ? (map['fecha_inscripcion'] as Timestamp).toDate()
          : map['fecha_inscripcion'] is String
              ? DateTime.parse(map['fecha_inscripcion'])
              : DateTime.now(),
      progresoPorcentaje: map['progreso_porcentaje'] is num 
          ? (map['progreso_porcentaje'] as num).toDouble() 
          : double.tryParse(map['progreso_porcentaje']?.toString() ?? '0.0') ?? 0.0,
      estado: map['estado'] ?? 'Activo',
    );
  }
}
