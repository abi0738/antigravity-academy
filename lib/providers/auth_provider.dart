import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../core/constants.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _initialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get initialized => _initialized;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    checkPersistedSession();
  }

  /// Verifica si hay una sesión guardada localmente
  Future<void> checkPersistedSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUid = prefs.getString('current_user_uid');
      if (savedUid != null) {
        // Cargar datos frescos del usuario
        final user = await DBService.instance.getUser(savedUid);
        if (user != null && user.activo) {
          _currentUser = user;
        } else {
          await prefs.remove('current_user_uid');
        }
      }
    } catch (e) {
      debugPrint('AuthProvider: Error al recuperar sesión persistente: $e');
    } finally {
      _isLoading = false;
      _initialized = true;
      notifyListeners();
    }
  }

  /// Iniciar Sesión con Email y Contraseña
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await AuthService.instance.signInWithEmail(email: email, password: password);
      if (!user.activo) {
        Fluttertoast.showToast(
          msg: "Su cuenta se encuentra inactiva. Contacte al administrador.",
          backgroundColor: Colors.redAccent,
          textColor: Colors.white,
        );
        return false;
      }
      _currentUser = user;

      // Persistir UID
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user_uid', user.uid);
      
      Fluttertoast.showToast(
        msg: "¡Bienvenido, ${user.nombre}! 💃",
        backgroundColor: AppColors.neonPurple,
        textColor: Colors.white,
      );
      return true;
    } catch (e) {
      String errorMsg = "Error al iniciar sesión.";
      if (e.toString().contains('user-not-found')) {
        errorMsg = "El correo ingresado no está registrado.";
      } else if (e.toString().contains('wrong-password')) {
        errorMsg = "La contraseña ingresada es incorrecta.";
      } else if (e.toString().contains('invalid-email')) {
        errorMsg = "El correo electrónico no es válido.";
      }
      Fluttertoast.showToast(
        msg: errorMsg,
        backgroundColor: Colors.redAccent,
        textColor: Colors.white,
      );
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registro de Usuario
  Future<bool> register({
    required String nombre,
    required String apellido,
    required String email,
    required String password,
    required String telefono,
    required String fechaNacimiento,
    required String rol,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await AuthService.instance.registerWithEmail(
        nombre: nombre,
        apellido: apellido,
        email: email,
        password: password,
        telefono: telefono,
        fechaNacimiento: fechaNacimiento,
        rol: rol,
      );
      
      _currentUser = user;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user_uid', user.uid);

      Fluttertoast.showToast(
        msg: "¡Registro exitoso! Bienvenido a DanceAshley.",
        backgroundColor: AppColors.neonPurple,
        textColor: Colors.white,
      );
      return true;
    } catch (e) {
      String errorMsg = "Error en el registro.";
      if (e.toString().contains('email-already-in-use')) {
        errorMsg = "Este correo electrónico ya está registrado.";
      } else if (e.toString().contains('weak-password')) {
        errorMsg = "La contraseña debe tener al menos 6 caracteres.";
      }
      Fluttertoast.showToast(
        msg: errorMsg,
        backgroundColor: Colors.redAccent,
        textColor: Colors.white,
      );
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Iniciar Sesión con Google
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await AuthService.instance.signInWithGoogle();
      _currentUser = user;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user_uid', user.uid);

      Fluttertoast.showToast(
        msg: "Inicio con Google exitoso 💙",
        backgroundColor: AppColors.electricBlue,
        textColor: Colors.white,
      );
      return true;
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error al iniciar sesión con Google.",
        backgroundColor: Colors.redAccent,
        textColor: Colors.white,
      );
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Recuperar Contraseña
  Future<bool> sendPasswordReset(String email) async {
    _isLoading = true;
    notifyListeners();
    try {
      await AuthService.instance.sendPasswordResetEmail(email);
      Fluttertoast.showToast(
        msg: "Se ha enviado un correo para restablecer la contraseña.",
        backgroundColor: AppColors.neonPurple,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
      );
      return true;
    } catch (e) {
      String errorMsg = "Error al enviar el correo.";
      if (e.toString().contains('user-not-found')) {
        errorMsg = "El correo no está registrado.";
      }
      Fluttertoast.showToast(
        msg: errorMsg,
        backgroundColor: Colors.redAccent,
        textColor: Colors.white,
      );
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Actualizar Perfil del Usuario
  Future<void> updateProfile({
    required String nombre,
    required String apellido,
    required String telefono,
    required String fotoPerfil,
  }) async {
    if (_currentUser == null) return;
    
    _isLoading = true;
    notifyListeners();
    try {
      final updatedUser = _currentUser!.copyWith(
        nombre: nombre,
        apellido: apellido,
        telefono: telefono,
        fotoPerfil: fotoPerfil,
      );
      
      await DBService.instance.saveUser(updatedUser);
      _currentUser = updatedUser;

      Fluttertoast.showToast(
        msg: "Perfil actualizado con éxito.",
        backgroundColor: AppColors.neonPurple,
        textColor: Colors.white,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error al actualizar perfil.",
        backgroundColor: Colors.redAccent,
        textColor: Colors.white,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cerrar Sesión
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    try {
      await AuthService.instance.signOut();
      _currentUser = null;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('current_user_uid');
      
      Fluttertoast.showToast(
        msg: "Sesión cerrada correctamente.",
        backgroundColor: Colors.white24,
        textColor: Colors.white,
      );
    } catch (e) {
      debugPrint('AuthProvider: Error al cerrar sesión: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
