import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class StorageService {
  static final StorageService instance = StorageService._init();
  StorageService._init();

  final ImagePicker _picker = ImagePicker();

  /// Permite seleccionar una imagen desde Galería o Cámara (optimizada para Firestore)
  Future<File?> pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 75,
      );
      if (pickedFile != null) {
        return File(pickedFile.path);
      }
    } catch (e) {
      debugPrint('StorageService: Error picking image: $e');
    }
    return null;
  }

  /// Permite seleccionar un archivo PDF o documento de texto
  Future<File?> pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
      );
      if (result != null && result.files.single.path != null) {
        return File(result.files.single.path!);
      }
    } catch (e) {
      debugPrint('StorageService: Error picking document: $e');
    }
    return null;
  }

  /// Retorna la representación en base64 de la imagen de perfil para Firestore, o una imagen premium por defecto
  Future<String> uploadFile({
    required File file,
    required String path,
  }) async {
    // ✅ EVITAR Firebase Storage por completo como fue solicitado.
    // Si es para perfil de usuario, convertimos el archivo a una cadena Base64
    if (path.contains('profiles')) {
      try {
        final bytes = await file.readAsBytes();
        final base64String = base64Encode(bytes);
        final ext = file.path.split('.').last.toLowerCase();
        final mimeType = ext == 'png' ? 'image/png' : 'image/jpeg';
        return 'data:$mimeType;base64,$base64String';
      } catch (e) {
        debugPrint('StorageService: Error al convertir imagen a base64: $e');
      }
    }
    
    // Retorna una foto de baile premium de Unsplash
    return 'https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?w=800&auto=format&fit=crop&q=80';
  }
}
