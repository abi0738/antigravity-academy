import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'db_service.dart';
import '../core/config.dart';
import '../models/user_model.dart';
import '../models/instructor_model.dart';

class AuthService {
  static final AuthService instance = AuthService._init();
  AuthService._init();

  FirebaseAuth? _auth;

  void initialize() {
    try {
      if (AppConfig.firebaseInitialized) {
        _auth = FirebaseAuth.instance;
      }
    } catch (e) {
      debugPrint('AuthService: Error al inicializar FirebaseAuth: $e');
    }
  }

  /// Registro de usuario
  Future<UserModel> registerWithEmail({
    required String nombre,
    required String apellido,
    required String email,
    required String password,
    required String telefono,
    required String fechaNacimiento,
    required String rol,
  }) async {
    if (AppConfig.useMockMode) {
      // Modo mock
      final allUsers = await DBService.instance.getAllUsers();
      final exists = allUsers.any((u) => u.email.toLowerCase() == email.toLowerCase());
      if (exists) {
        throw FirebaseAuthException(
          code: 'email-already-in-use',
          message: 'El correo electrónico ya se encuentra registrado.',
        );
      }

      final uid = 'mock_uid_${DateTime.now().millisecondsSinceEpoch}';
      final newUser = UserModel(
        uid: uid,
        nombre: nombre,
        apellido: apellido,
        email: email,
        telefono: telefono,
        fotoPerfil: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
        fechaNacimiento: fechaNacimiento,
        fechaRegistro: DateTime.now(),
        rol: rol,
        activo: true,
      );

      await DBService.instance.saveUser(newUser);

      if (rol == 'Instructor') {
        final inst = InstructorModel(
          id: 'inst_details_$uid',
          uidUsuario: uid,
          biografia: 'Nuevo instructor listo para compartir la pasión del baile.',
          especialidad: 'Estilo Libre',
          anosExperiencia: 1,
          certificaciones: [],
          calificacionPromedio: 5.0,
        );
        await DBService.instance.saveInstructor(inst);
      }

      return newUser;
    }
    
    // Modo real Firebase
    try {
      if (_auth == null) {
        throw Exception('FirebaseAuth no está inicializado');
      }

      final credential = await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      debugPrint("FIREBASE USER CREADO: ${credential.user?.uid}");

      final uid = credential.user!.uid;

      final newUser = UserModel(
        uid: uid,
        nombre: nombre,
        apellido: apellido,
        email: email,
        telefono: telefono,
        fotoPerfil: '',
        fechaNacimiento: fechaNacimiento,
        fechaRegistro: DateTime.now(),
        rol: rol,
        activo: true,
      );

      await DBService.instance.saveUser(newUser);

      if (rol == 'Instructor') {
        final inst = InstructorModel(
          id: 'inst_details_$uid',
          uidUsuario: uid,
          biografia: 'Nuevo instructor listo para compartir la pasión del baile.',
          especialidad: 'Estilo Libre',
          anosExperiencia: 1,
          certificaciones: [],
          calificacionPromedio: 5.0,
        );
        await DBService.instance.saveInstructor(inst);
      }

      return newUser;
    } catch (e) {
      debugPrint("ERROR REGISTRO FIREBASE: $e");
      rethrow;
    }
  }

  /// Inicio de Sesión
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (AppConfig.useMockMode) {
      final allUsers = await DBService.instance.getAllUsers();
      final user = allUsers.firstWhere(
        (u) => u.email.toLowerCase() == email.toLowerCase(),
        orElse: () => throw FirebaseAuthException(
          code: 'user-not-found',
          message: 'No existe ningún usuario registrado con este correo.',
        ),
      );
      return user;
    }
    
    // Modo real
    if (_auth == null) {
      throw Exception('FirebaseAuth no está inicializado');
    }
    
    final credential = await _auth!.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = await DBService.instance.getUser(credential.user!.uid);
    if (user == null) {
      throw Exception('El registro del usuario no se encontró en la base de datos.');
    }
    return user;
  }

  /// Inicio de sesión con Google
  Future<UserModel> signInWithGoogle() async {
    if (AppConfig.useMockMode) {
      final googleUser = UserModel(
        uid: 'google_mock_user',
        nombre: 'Dancer',
        apellido: 'Estrella',
        email: 'dance.star@gmail.com',
        telefono: '+1234567890',
        fotoPerfil: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=150',
        fechaNacimiento: '1999-01-01',
        fechaRegistro: DateTime.now(),
        rol: 'Estudiante',
        activo: true,
      );
      await DBService.instance.saveUser(googleUser);
      return googleUser;
    }
    
    final googleUser = UserModel(
      uid: 'google_firebase_user',
      nombre: 'Invitado',
      apellido: 'Google',
      email: 'google.user@gmail.com',
      telefono: '',
      fotoPerfil: '',
      fechaNacimiento: '2000-01-01',
      fechaRegistro: DateTime.now(),
      rol: 'Estudiante',
      activo: true,
    );
    await DBService.instance.saveUser(googleUser);
    return googleUser;
  }

  /// Recuperar Contraseña
  Future<void> sendPasswordResetEmail(String email) async {
    if (AppConfig.useMockMode) {
      final allUsers = await DBService.instance.getAllUsers();
      final exists = allUsers.any((u) => u.email.toLowerCase() == email.toLowerCase());
      if (!exists) {
        throw FirebaseAuthException(
          code: 'user-not-found',
          message: 'No existe ningún usuario registrado con este correo.',
        );
      }
      return;
    }
    
    if (_auth == null) {
      throw Exception('FirebaseAuth no está inicializado');
    }
    await _auth!.sendPasswordResetEmail(email: email);
  }

  /// Cerrar Sesión
  Future<void> signOut() async {
    if (!AppConfig.useMockMode && _auth != null) {
      await _auth!.signOut();
    }
  }
}