import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final String uidUsuario;
  final String idCurso;
  final double calificacion; // 1.0 a 5.0 estrellas
  final String comentario;
  final DateTime fechaResena;

  ReviewModel({
    required this.id,
    required this.uidUsuario,
    required this.idCurso,
    required this.calificacion,
    required this.comentario,
    required this.fechaResena,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid_usuario': uidUsuario,
      'id_curso': idCurso,
      'calificacion': calificacion,
      'comentario': comentario,
      'fecha_resena': fechaResena,
    };
  }

  factory ReviewModel.fromMap(String id, Map<String, dynamic> map) {
    return ReviewModel(
      id: id,
      uidUsuario: map['uid_usuario'] ?? '',
      idCurso: map['id_curso'] ?? '',
      calificacion: map['calificacion'] is num 
          ? (map['calificacion'] as num).toDouble() 
          : double.tryParse(map['calificacion']?.toString() ?? '5.0') ?? 5.0,
      comentario: map['comentario'] ?? '',
      fechaResena: map['fecha_resena'] is Timestamp 
          ? (map['fecha_resena'] as Timestamp).toDate()
          : map['fecha_resena'] is String
              ? DateTime.parse(map['fecha_resena'])
              : DateTime.now(),
    );
  }
}
