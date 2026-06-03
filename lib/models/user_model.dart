import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String nombre;
  final String apellido;
  final String email;
  final String telefono;
  final String fotoPerfil;
  final String fechaNacimiento;
  final DateTime fechaRegistro;
  final String rol; // 'Administrador', 'Instructor', 'Estudiante'
  final bool activo;

  UserModel({
    required this.uid,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.telefono,
    required this.fotoPerfil,
    required this.fechaNacimiento,
    required this.fechaRegistro,
    required this.rol,
    required this.activo,
  });

  // Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'foto_perfil': fotoPerfil,
      'fecha_nacimiento': fechaNacimiento,
      'fecha_registro': fechaRegistro,
      'rol': rol,
      'activo': activo,
    };
  }

  // Crear desde Map/Firestore
  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      uid: id,
      nombre: map['nombre'] ?? '',
      apellido: map['apellido'] ?? '',
      email: map['email'] ?? '',
      telefono: map['telefono'] ?? '',
      fotoPerfil: map['foto_perfil'] ?? '',
      fechaNacimiento: map['fecha_nacimiento'] ?? '',
      fechaRegistro: map['fecha_registro'] is Timestamp 
          ? (map['fecha_registro'] as Timestamp).toDate()
          : map['fecha_registro'] is String
              ? DateTime.parse(map['fecha_registro'])
              : DateTime.now(),
      rol: map['rol'] ?? 'Estudiante',
      activo: map['activo'] ?? true,
    );
  }

  UserModel copyWith({
    String? uid,
    String? nombre,
    String? apellido,
    String? email,
    String? telefono,
    String? fotoPerfil,
    String? fechaNacimiento,
    DateTime? fechaRegistro,
    String? rol,
    bool? activo,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      fotoPerfil: fotoPerfil ?? this.fotoPerfil,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      rol: rol ?? this.rol,
      activo: activo ?? this.activo,
    );
  }
}
