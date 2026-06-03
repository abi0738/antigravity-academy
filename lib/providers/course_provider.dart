import 'dart:async';
import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../models/class_model.dart';
import '../models/category_model.dart';
import '../models/material_model.dart';
import '../services/db_service.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../core/constants.dart';
import 'package:uuid/uuid.dart';

class CourseProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  List<CourseModel> _courses = [];
  Map<String, List<ClassModel>> _courseClasses = {};
  Map<String, List<MaterialModel>> _classMaterials = {};

  bool _isLoading = false;
  CourseModel? _selectedCourse;

  StreamSubscription? _coursesSubscription;
  StreamSubscription? _categoriesSubscription;
  StreamSubscription? _classesSubscription;

  List<CategoryModel> get categories => _categories;
  List<CourseModel> get courses => _courses;
  bool get isLoading => _isLoading;
  CourseModel? get selectedCourse => _selectedCourse;

  CourseProvider() {
    startRealtimeSync();
  }

  void startRealtimeSync() {
    _coursesSubscription?.cancel();
    _categoriesSubscription?.cancel();

    _coursesSubscription = DBService.instance.coursesStream().listen((coursesList) {
      _courses = coursesList;
      notifyListeners();
    });

    _categoriesSubscription = DBService.instance.categoriesStream().listen((categoriesList) {
      _categories = categoriesList;
      notifyListeners();
    });
  }

  Future<void> refreshAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      await loadCategories();
      await loadCourses();
    } catch (e) {
      debugPrint('CourseProvider: Error al refrescar datos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 🎨 CATEGORÍAS
  // ==========================================

  Future<void> loadCategories() async {
    try {
      _categories = await DBService.instance.getCategories();
      notifyListeners();
    } catch (e) {
      debugPrint('CourseProvider: Error al cargar categorías: $e');
    }
  }

  Future<void> addCategory(String nombre, String descripcion, String imagen, String color) async {
    try {
      if (nombre.trim().isEmpty) {
        Fluttertoast.showToast(msg: "El nombre de la categoría es obligatorio.");
        return;
      }
      if (descripcion.trim().isEmpty) {
        Fluttertoast.showToast(msg: "La descripción de la categoría es obligatoria.");
        return;
      }
      final String generatedId = const Uuid().v4();
      final cat = CategoryModel(
        id: generatedId,
        nombre: nombre,
        descripcion: descripcion,
        imagen: imagen,
        color: color,
      );
      await DBService.instance.saveCategory(cat);
      await loadCategories();
      Fluttertoast.showToast(msg: "Categoría agregada con éxito.");
    } catch (e) {
      debugPrint('CourseProvider: Error al agregar categoría: $e');
      Fluttertoast.showToast(msg: "Error al agregar categoría");
    }
  }

  // ==========================================
  // 🎓 CURSOS
  // ==========================================

  Future<void> loadCourses() async {
    try {
      _courses = await DBService.instance.getCourses();
      notifyListeners();
    } catch (e) {
      debugPrint('CourseProvider: Error al cargar cursos: $e');
    }
  }

  void selectCourse(CourseModel? course) {
    _selectedCourse = course;
    notifyListeners();
  }

  // ✅ MÉTODO PARA CREAR CURSO
  Future<bool> addCourse(CourseModel course) async {
    _isLoading = true;
    notifyListeners();
    try {
      final String generatedId = const Uuid().v4();
      final courseWithId = course.copyWith(id: generatedId);
      
      await DBService.instance.saveCourse(courseWithId);
      await loadCourses();
      
      Fluttertoast.showToast(
        msg: "Curso creado correctamente.",
        backgroundColor: AppColors.neonPurple,
      );
      return true;
    } catch (e) {
      debugPrint('CourseProvider: Error al agregar curso: $e');
      Fluttertoast.showToast(
        msg: "Error al crear el curso: ${e.toString()}",
        backgroundColor: Colors.redAccent,
      );
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ MÉTODO PARA ACTUALIZAR CURSO
  Future<bool> updateCourse(CourseModel course) async {
    _isLoading = true;
    notifyListeners();
    try {
      await DBService.instance.saveCourse(course);
      await loadCourses();
      
      if (_selectedCourse != null && _selectedCourse!.id == course.id) {
        _selectedCourse = _courses.firstWhere((c) => c.id == course.id);
      }
      
      Fluttertoast.showToast(
        msg: "Curso actualizado correctamente.",
        backgroundColor: AppColors.neonPurple,
      );
      return true;
    } catch (e) {
      debugPrint('CourseProvider: Error al actualizar curso: $e');
      Fluttertoast.showToast(
        msg: "Error al actualizar el curso.",
        backgroundColor: Colors.redAccent,
      );
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ MÉTODO PARA ELIMINAR CURSO
  Future<bool> deleteCourse(String idCurso) async {
    _isLoading = true;
    notifyListeners();
    try {
      await DBService.instance.deleteCourse(idCurso);
      _courses.removeWhere((c) => c.id == idCurso);
      _courseClasses.remove(idCurso);
      
      if (_selectedCourse != null && _selectedCourse!.id == idCurso) {
        _selectedCourse = null;
      }
      
      Fluttertoast.showToast(msg: "Curso eliminado con éxito.");
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: "Error al eliminar curso.");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 📖 CLASES
  // ==========================================

  Future<List<ClassModel>> getClassesForCourse(String idCurso) async {
    _classesSubscription?.cancel();
    _classesSubscription = DBService.instance.classesStream(idCurso).listen((list) {
      _courseClasses[idCurso] = list;
      notifyListeners();
    });

    if (_courseClasses.containsKey(idCurso)) {
      return _courseClasses[idCurso]!;
    }
    
    try {
      final list = await DBService.instance.getClasses(idCurso);
      _courseClasses[idCurso] = list;
      notifyListeners();
      return list;
    } catch (e) {
      debugPrint('CourseProvider: Error al cargar clases del curso $idCurso: $e');
      return [];
    }
  }

  Future<bool> saveClass(ClassModel cl) async {
    try {
      await DBService.instance.saveClass(cl);
      
      _courseClasses.remove(cl.idCurso);
      await getClassesForCourse(cl.idCurso);
      await loadCourses();
      
      Fluttertoast.showToast(msg: "Clase guardada correctamente.");
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: "Error al guardar clase.");
      return false;
    }
  }

  Future<bool> deleteClass(String idCurso, String idClase) async {
    try {
      await DBService.instance.deleteClass(idCurso, idClase);
      
      _courseClasses.remove(idCurso);
      await getClassesForCourse(idCurso);
      await loadCourses();
      
      Fluttertoast.showToast(msg: "Clase eliminada.");
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: "Error al eliminar clase.");
      return false;
    }
  }

  // ==========================================
  // 📂 MATERIALES
  // ==========================================

  Future<List<MaterialModel>> getMaterialsForClass(String idClase) async {
    if (_classMaterials.containsKey(idClase)) {
      return _classMaterials[idClase]!;
    }
    
    try {
      final list = await DBService.instance.getMaterials(idClase);
      _classMaterials[idClase] = list;
      notifyListeners();
      return list;
    } catch (e) {
      debugPrint('CourseProvider: Error al obtener materiales para clase $idClase: $e');
      return [];
    }
  }

  Future<void> saveMaterial(MaterialModel mat) async {
    try {
      await DBService.instance.saveMaterial(mat);
      _classMaterials.remove(mat.idClase);
      await getMaterialsForClass(mat.idClase);
      Fluttertoast.showToast(msg: "Material educativo agregado.");
    } catch (e) {
      Fluttertoast.showToast(msg: "Error al agregar material.");
    }
  }

  @override
  void dispose() {
    _coursesSubscription?.cancel();
    _categoriesSubscription?.cancel();
    _classesSubscription?.cancel();
    super.dispose();
  }
}