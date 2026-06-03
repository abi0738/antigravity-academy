// providers/admin_provider.dart
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/instructor_model.dart';
import '../models/category_model.dart';
import '../models/enrollment_model.dart';
import '../models/course_model.dart';
import '../models/class_model.dart';
import '../services/db_service.dart';

class AdminProvider extends ChangeNotifier {
  List<UserModel> _allUsers = [];
  List<InstructorModel> _allInstructors = [];
  List<CategoryModel> _allCategories = [];
  List<EnrollmentModel> _allEnrollments = [];
  List<CourseModel> _allCourses = [];
  List<ClassModel> _allClasses = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<UserModel> get allUsers => _allUsers;
  List<InstructorModel> get allInstructors => _allInstructors;
  List<CategoryModel> get allCategories => _allCategories;
  List<EnrollmentModel> get allEnrollments => _allEnrollments;
  List<CourseModel> get allCourses => _allCourses;
  List<ClassModel> get allClasses => _allClasses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ==========================================
  // 👥 USUARIOS
  // ==========================================

  Future<void> loadAllUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _allUsers = await DBService.instance.getAllUsers();
      debugPrint('✅ AdminProvider: Usuarios cargados: ${_allUsers.length}');
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ AdminProvider: Error cargando usuarios: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteUser(String uid) async {
    try {
      await DBService.instance.deleteUser(uid);
      await loadAllUsers();
      debugPrint('✅ AdminProvider: Usuario eliminado: $uid');
    } catch (e) {
      debugPrint('❌ AdminProvider: Error eliminando usuario: $e');
      rethrow;
    }
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    try {
      final user = _allUsers.firstWhere((u) => u.uid == uid);
      final updatedUser = user.copyWith(rol: newRole);
      await DBService.instance.saveUser(updatedUser);
      await loadAllUsers();
      debugPrint('✅ AdminProvider: Rol de usuario actualizado: $uid -> $newRole');
    } catch (e) {
      debugPrint('❌ AdminProvider: Error actualizando rol: $e');
      rethrow;
    }
  }

  // ==========================================
  // 👨‍🏫 INSTRUCTORES
  // ==========================================

  Future<void> loadAllInstructors() async {
    try {
      _allInstructors = await DBService.instance.getAllInstructors();
      debugPrint('✅ AdminProvider: Instructores cargados: ${_allInstructors.length}');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ AdminProvider: Error cargando instructores: $e');
    }
  }

  Future<void> updateInstructor(InstructorModel instructor) async {
    try {
      await DBService.instance.saveInstructor(instructor);
      await loadAllInstructors();
      debugPrint('✅ AdminProvider: Instructor actualizado');
    } catch (e) {
      debugPrint('❌ AdminProvider: Error actualizando instructor: $e');
      rethrow;
    }
  }

  // ==========================================
  // 📚 CATEGORÍAS
  // ==========================================

  Future<void> loadAllCategories() async {
    try {
      _allCategories = await DBService.instance.getCategories();
      debugPrint('✅ AdminProvider: Categorías cargadas: ${_allCategories.length}');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ AdminProvider: Error cargando categorías: $e');
    }
  }

  Future<void> addCategory(CategoryModel category) async {
    try {
      await DBService.instance.saveCategory(category);
      await loadAllCategories();
      debugPrint('✅ AdminProvider: Categoría agregada: ${category.nombre}');
    } catch (e) {
      debugPrint('❌ AdminProvider: Error agregando categoría: $e');
      rethrow;
    }
  }

  Future<void> updateCategory(CategoryModel category) async {
    try {
      await DBService.instance.saveCategory(category);
      await loadAllCategories();
      debugPrint('✅ AdminProvider: Categoría actualizada: ${category.nombre}');
    } catch (e) {
      debugPrint('❌ AdminProvider: Error actualizando categoría: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      // Implementar eliminación en DBService si es necesario
      _allCategories.removeWhere((c) => c.id == categoryId);
      notifyListeners();
      debugPrint('✅ AdminProvider: Categoría eliminada: $categoryId');
    } catch (e) {
      debugPrint('❌ AdminProvider: Error eliminando categoría: $e');
      rethrow;
    }
  }

  // ==========================================
  // 📝 INSCRIPCIONES
  // ==========================================

  Future<void> loadAllEnrollments() async {
    try {
      _allEnrollments = await DBService.instance.getAllEnrollments();
      debugPrint('✅ AdminProvider: Inscripciones cargadas: ${_allEnrollments.length}');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ AdminProvider: Error cargando inscripciones: $e');
    }
  }

  // ==========================================
  // 🎓 CURSOS
  // ==========================================

  Future<void> loadAllCourses() async {
    try {
      _allCourses = await DBService.instance.getCourses();
      debugPrint('✅ AdminProvider: Cursos cargados: ${_allCourses.length}');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ AdminProvider: Error cargando cursos: $e');
    }
  }

  // ==========================================
  // 📖 CLASES
  // ==========================================

  Future<void> loadAllClasses() async {
    try {
      _allClasses = await DBService.instance.getAllClasses();
      debugPrint('✅ AdminProvider: Clases cargadas: ${_allClasses.length}');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ AdminProvider: Error cargando clases: $e');
    }
  }

  // ==========================================
  // 📊 ESTADÍSTICAS
  // ==========================================

  int getTotalUsers() => _allUsers.length;
  int getActiveUsers() => _allUsers.where((u) => u.activo).length;
  int getTotalInstructors() => _allInstructors.length;
  int getTotalCategories() => _allCategories.length;
  int getTotalEnrollments() => _allEnrollments.length;
  int getTotalCourses() => _allCourses.length;
  int getTotalClasses() => _allClasses.length;
  int getTotalVideos() => _allClasses.where((c) => c.videoUrl.isNotEmpty).length;
  
  double getAverageRating() {
    if (_allInstructors.isEmpty) return 0;
    double total = 0;
    for (var inst in _allInstructors) {
      total += inst.calificacionPromedio;
    }
    return total / _allInstructors.length;
  }

  // ==========================================
  // 🔄 REFRESH
  // ==========================================

  Future<void> refreshAllData() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await Future.wait([
        loadAllUsers(),
        loadAllInstructors(),
        loadAllCategories(),
        loadAllEnrollments(),
        loadAllCourses(),
        loadAllClasses(),
      ]);
      debugPrint('✅ AdminProvider: Todos los datos actualizados');
    } catch (e) {
      debugPrint('❌ AdminProvider: Error refrescando datos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}