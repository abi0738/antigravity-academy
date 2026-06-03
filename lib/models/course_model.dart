// models/course_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
class CourseModel {
  final String id;
  final String idInstructor;
  final String idCategoria;
  final String titulo;
  final String descripcion;
  final String nivel;
  final double precio;
  final String imagenPortada;
  final String banner;
  final int totalClases;
  final DateTime fechaCreacion;
  final bool publicado;

  CourseModel({
    required this.id,
    required this.idInstructor,
    required this.idCategoria,
    required this.titulo,
    required this.descripcion,
    required this.nivel,
    required this.precio,
    required this.imagenPortada,
    required this.banner,
    required this.totalClases,
    required this.fechaCreacion,
    required this.publicado,
  });

  // ✅ AGREGAR ESTE MÉTODO
  CourseModel copyWith({
    String? id,
    String? idInstructor,
    String? idCategoria,
    String? titulo,
    String? descripcion,
    String? nivel,
    double? precio,
    String? imagenPortada,
    String? banner,
    int? totalClases,
    DateTime? fechaCreacion,
    bool? publicado,
  }) {
    return CourseModel(
      id: id ?? this.id,
      idInstructor: idInstructor ?? this.idInstructor,
      idCategoria: idCategoria ?? this.idCategoria,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      nivel: nivel ?? this.nivel,
      precio: precio ?? this.precio,
      imagenPortada: imagenPortada ?? this.imagenPortada,
      banner: banner ?? this.banner,
      totalClases: totalClases ?? this.totalClases,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      publicado: publicado ?? this.publicado,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_instructor': idInstructor,
      'id_categoria': idCategoria,
      'titulo': titulo,
      'descripcion': descripcion,
      'nivel': nivel,
      'precio': precio,
      'imagen_portada': imagenPortada,
      'banner': banner,
      'total_clases': totalClases,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'publicado': publicado,
    };
  }

  factory CourseModel.fromMap(String id, Map<String, dynamic> map) {
    return CourseModel(
      id: id,
      idInstructor: map['id_instructor'] ?? '',
      idCategoria: map['id_categoria'] ?? '',
      titulo: map['titulo'] ?? '',
      descripcion: map['descripcion'] ?? '',
      nivel: map['nivel'] ?? '',
      precio: (map['precio'] ?? 0).toDouble(),
      imagenPortada: map['imagen_portada'] ?? '',
      banner: map['banner'] ?? '',
      totalClases: map['total_clases'] ?? 0,
      fechaCreacion: map['fecha_creacion'] is Timestamp 
          ? (map['fecha_creacion'] as Timestamp).toDate()
          : map['fecha_creacion'] is String
              ? DateTime.tryParse(map['fecha_creacion']) ?? DateTime.now()
              : DateTime.now(),
      publicado: map['publicado'] ?? false,
    );
  }
}