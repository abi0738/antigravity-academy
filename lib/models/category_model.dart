// models/category_model.dart
class CategoryModel {
  final String id;
  final String nombre;
  final String descripcion;
  final String imagen;
  final String color;

  CategoryModel({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.imagen,
    required this.color,
  });

  // Agrega este método
  CategoryModel copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? imagen,
    String? color,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      imagen: imagen ?? this.imagen,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'imagen': imagen,
      'color': color,
    };
  }

  factory CategoryModel.fromMap(String id, Map<String, dynamic> map) {
    return CategoryModel(
      id: id,
      nombre: map['nombre'] ?? '',
      descripcion: map['descripcion'] ?? '',
      imagen: map['imagen'] ?? '',
      color: map['color'] ?? '#FFFFFF',
    );
  }
}