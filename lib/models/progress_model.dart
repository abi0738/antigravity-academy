import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressModel {
  final String id;
  final String idInscripcion;
  final String idClase;
  final bool completada;
  final double porcentajeVisto;
  final DateTime fechaCompletado;

  ProgressModel({
    required this.id,
    required this.idInscripcion,
    required this.idClase,
    required this.completada,
    required this.porcentajeVisto,
    required this.fechaCompletado,
  });

  Map<String, dynamic> toMap() {
    return {
      'id_inscripcion': idInscripcion,
      'id_clase': idClase,
      'completada': completada,
      'porcentaje_visto': porcentajeVisto,
      'fecha_completado': fechaCompletado,
    };
  }

  factory ProgressModel.fromMap(String id, Map<String, dynamic> map) {
    return ProgressModel(
      id: id,
      idInscripcion: map['id_inscripcion'] ?? '',
      idClase: map['id_clase'] ?? '',
      completada: map['completada'] ?? false,
      porcentajeVisto: map['porcentaje_visto'] is num 
          ? (map['porcentaje_visto'] as num).toDouble() 
          : double.tryParse(map['porcentaje_visto']?.toString() ?? '0.0') ?? 0.0,
      fechaCompletado: map['fecha_completado'] is Timestamp 
          ? (map['fecha_completado'] as Timestamp).toDate()
          : map['fecha_completado'] is String
              ? DateTime.parse(map['fecha_completado'])
              : DateTime.now(),
    );
  }
}
