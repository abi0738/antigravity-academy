import 'package:cloud_firestore/cloud_firestore.dart';

class MaterialModel {
  final String id;
  final String idClase;
  final String nombre;
  final String tipo; // 'pdf', 'enlace', 'imagen'
  final String imagen;
  final String urlArchivo;
  final DateTime fechaSubida;

  MaterialModel({
    required this.id,
    required this.idClase,
    required this.nombre,
    required this.tipo,
    required this.imagen,
    required this.urlArchivo,
    required this.fechaSubida,
  });

  Map<String, dynamic> toMap() {
    return {
      'id_clase': idClase,
      'nombre': nombre,
      'tipo': tipo,
      'imagen': imagen,
      'url_archivo': urlArchivo,
      'fecha_subida': fechaSubida,
    };
  }

  factory MaterialModel.fromMap(String id, Map<String, dynamic> map) {
    return MaterialModel(
      id: id,
      idClase: map['id_clase'] ?? '',
      nombre: map['nombre'] ?? '',
      tipo: map['tipo'] ?? 'pdf',
      imagen: map['imagen'] ?? '',
      urlArchivo: map['url_archivo'] ?? '',
      fechaSubida: map['fecha_subida'] is Timestamp 
          ? (map['fecha_subida'] as Timestamp).toDate()
          : map['fecha_subida'] is String
              ? DateTime.parse(map['fecha_subida'])
              : DateTime.now(),
    );
  }
}
