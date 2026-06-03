import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart'; // ✅ AGREGAR ESTA IMPORTACIÓN
import '../core/config.dart';
import '../core/constants.dart';
import '../models/user_model.dart';
import '../models/instructor_model.dart';
import '../models/category_model.dart';
import '../models/course_model.dart';
import '../models/class_model.dart';
import '../models/enrollment_model.dart';
import '../models/payment_model.dart';
import '../models/review_model.dart';
import '../models/progress_model.dart';
import '../models/material_model.dart';

class DBService {
  static final DBService instance = DBService._init();
  DBService._init();
    // ==========================================
  // 📂 MATERIALES (Agregar estos métodos)
  // ==========================================

  Future<List<MaterialModel>> getMaterials(String idClase) async {
    if (AppConfig.useMockMode) {
      return _mockMaterials[idClase] ?? [];
    } else {
      final snap = await _firestore!
          .collection('materials')
          .where('id_clase', isEqualTo: idClase)
          .get();
      return snap.docs.map((doc) => MaterialModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<void> saveMaterial(MaterialModel material) async {
    final id = material.id.isEmpty ? const Uuid().v4() : material.id;
    final updated = MaterialModel(
      id: id,
      idClase: material.idClase,
      nombre: material.nombre,
      tipo: material.tipo,
      imagen: material.imagen,
      urlArchivo: material.urlArchivo,
      fechaSubida: material.fechaSubida,
    );

    if (AppConfig.useMockMode) {
      final list = _mockMaterials[material.idClase] ?? [];
      list.add(updated);
      _mockMaterials[material.idClase] = list;
      await _saveMockDataToPrefs();
    } else {
      await _firestore!.collection('materials').doc(id).set(updated.toMap());
    }
  }

  // ==========================================
  // 💳 INSCRIPCIONES (Agregar estos métodos)
  // ==========================================

  Future<List<EnrollmentModel>> getUserEnrollments(String uidUsuario) async {
    if (AppConfig.useMockMode) {
      return _mockEnrollments.values.where((e) => e.uidUsuario == uidUsuario).toList();
    } else {
      final snap = await _firestore!
          .collection('enrollments')
          .where('uid_usuario', isEqualTo: uidUsuario)
          .get();
      return snap.docs.map((doc) => EnrollmentModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<List<EnrollmentModel>> getAllEnrollments() async {
    if (AppConfig.useMockMode) {
      return _mockEnrollments.values.toList();
    } else {
      final snap = await _firestore!.collection('enrollments').get();
      return snap.docs.map((doc) => EnrollmentModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<EnrollmentModel> enrollUser(String uidUsuario, String idCurso) async {
    final id = const Uuid().v4();
    final enrollment = EnrollmentModel(
      id: id,
      uidUsuario: uidUsuario,
      idCurso: idCurso,
      fechaInscripcion: DateTime.now(),
      progresoPorcentaje: 0.0,
      estado: 'Activo',
    );

    if (AppConfig.useMockMode) {
      _mockEnrollments[id] = enrollment;
      _mockProgress[id] = [];
      await _saveMockDataToPrefs();
      return enrollment;
    } else {
      await _firestore!.collection('enrollments').doc(id).set(enrollment.toMap());
      return enrollment;
    }
  }

  // ==========================================
  // 📈 PROGRESO (Agregar estos métodos)
  // ==========================================

  Future<List<ProgressModel>> getProgress(String idInscripcion) async {
    if (AppConfig.useMockMode) {
      return _mockProgress[idInscripcion] ?? [];
    } else {
      final snap = await _firestore!
          .collection('progress')
          .where('id_inscripcion', isEqualTo: idInscripcion)
          .get();
      return snap.docs.map((doc) => ProgressModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<void> completeClass(String idInscripcion, String idClase, String idCurso) async {
    final progressList = await getProgress(idInscripcion);
    final isAlreadyCompleted = progressList.any((p) => p.idClase == idClase && p.completada);
    
    if (isAlreadyCompleted) return;

    final id = const Uuid().v4();
    final newProgress = ProgressModel(
      id: id,
      idInscripcion: idInscripcion,
      idClase: idClase,
      completada: true,
      porcentajeVisto: 100.0,
      fechaCompletado: DateTime.now(),
    );

    if (AppConfig.useMockMode) {
      final list = _mockProgress[idInscripcion] ?? [];
      list.add(newProgress);
      _mockProgress[idInscripcion] = list;

      final totalClassesInCourse = (_mockClasses[idCurso] ?? []).length;
      final completedCount = list.where((p) => p.completada).length;
      final percent = totalClassesInCourse > 0 
          ? (completedCount / totalClassesInCourse) * 100.0 
          : 100.0;

      await updateEnrollmentProgress(idInscripcion, double.parse(percent.toStringAsFixed(1)));
      await _saveMockDataToPrefs();
    } else {
      await _firestore!.collection('progress').doc(id).set(newProgress.toMap());
      
      final classes = await getClasses(idCurso);
      final progSnap = await _firestore!
          .collection('progress')
          .where('id_inscripcion', isEqualTo: idInscripcion)
          .get();
      final finishedCount = progSnap.docs.where((d) => d.data()['completada'] == true).length;
      final percent = classes.isNotEmpty 
          ? (finishedCount / classes.length) * 100.0 
          : 100.0;
          
      await updateEnrollmentProgress(idInscripcion, double.parse(percent.toStringAsFixed(1)));
    }
  }

  Future<void> updateEnrollmentProgress(String idInscripcion, double progreso) async {
    if (AppConfig.useMockMode) {
      final en = _mockEnrollments[idInscripcion];
      if (en != null) {
        _mockEnrollments[idInscripcion] = EnrollmentModel(
          id: en.id,
          uidUsuario: en.uidUsuario,
          idCurso: en.idCurso,
          fechaInscripcion: en.fechaInscripcion,
          progresoPorcentaje: progreso,
          estado: progreso >= 100.0 ? 'Completado' : en.estado,
        );
        await _saveMockDataToPrefs();
      }
    } else {
      await _firestore!.collection('enrollments').doc(idInscripcion).update({
        'progreso_porcentaje': progreso,
        'estado': progreso >= 100.0 ? 'Completado' : 'Activo',
      });
    }
  }

  // ==========================================
  // ⭐ RESEÑAS (Agregar estos métodos)
  // ==========================================

  Future<List<ReviewModel>> getReviews(String idCurso) async {
    if (AppConfig.useMockMode) {
      return _mockReviews[idCurso] ?? [];
    } else {
      final snap = await _firestore!
          .collection('reviews')
          .where('id_curso', isEqualTo: idCurso)
          .get();
      return snap.docs.map((doc) => ReviewModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<void> saveReview(ReviewModel review) async {
    final id = review.id.isEmpty ? const Uuid().v4() : review.id;
    final updated = ReviewModel(
      id: id,
      uidUsuario: review.uidUsuario,
      idCurso: review.idCurso,
      calificacion: review.calificacion,
      comentario: review.comentario,
      fechaResena: review.fechaResena,
    );

    if (AppConfig.useMockMode) {
      final list = _mockReviews[review.idCurso] ?? [];
      list.add(updated);
      _mockReviews[review.idCurso] = list;
      await _saveMockDataToPrefs();
    } else {
      await _firestore!.collection('reviews').doc(id).set(updated.toMap());
    }
  }




  // Instancia real de Firestore (puede ser nula si no se inicializa Firebase)
  FirebaseFirestore? _firestore;

  // Base de datos en memoria local (Mock database)
  final Map<String, UserModel> _mockUsers = {};
  final Map<String, InstructorModel> _mockInstructors = {};
  final Map<String, CategoryModel> _mockCategories = {};
  final Map<String, CourseModel> _mockCourses = {};
  final Map<String, List<ClassModel>> _mockClasses = {};
  final Map<String, EnrollmentModel> _mockEnrollments = {};
  final Map<String, PaymentModel> _mockPayments = {};
  final Map<String, List<ReviewModel>> _mockReviews = {};
  final Map<String, List<ProgressModel>> _mockProgress = {};
  final Map<String, List<MaterialModel>> _mockMaterials = {};

  // SharedPreferences para persistencia del Mock Mode
  SharedPreferences? _prefs;

  /// Inicializa la base de datos
  Future<void> initialize() async {
    try {
      if (AppConfig.firebaseInitialized) {
        _firestore = FirebaseFirestore.instance;
        debugPrint('DBService: Inicializado con éxito en Cloud Firestore.');
      } else {
        debugPrint('DBService: Iniciando en modo local (Mock).');
      }
    } catch (e) {
      debugPrint('DBService: Error al conectar con Firestore: $e. Activando Mock Mode.');
      AppConfig.firebaseInitialized = false;
    }

    await _initPrefs();
  }

  Future<void> _initPrefs() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _seedInitialData();
      _loadMockDataFromPrefs();
    } catch (e) {
      debugPrint('DBService: Error al inicializar SharedPreferences: $e');
      _seedInitialData();
    }
  }

  // Cargar datos locales desde SharedPreferences
  void _loadMockDataFromPrefs() {
    if (_prefs == null) return;
    try {
      final usersStr = _prefs!.getString('mock_users');
      final coursesStr = _prefs!.getString('mock_courses');
      final classesStr = _prefs!.getString('mock_classes');
      final enrollmentsStr = _prefs!.getString('mock_enrollments');
      final paymentsStr = _prefs!.getString('mock_payments');
      final progressStr = _prefs!.getString('mock_progress');

      if (usersStr != null) {
        final Map<String, dynamic> decoded = jsonDecode(usersStr);
        decoded.forEach((key, val) {
          _mockUsers[key] = UserModel.fromMap(key, Map<String, dynamic>.from(val));
        });
      }
      if (coursesStr != null) {
        final Map<String, dynamic> decoded = jsonDecode(coursesStr);
        decoded.forEach((key, val) {
          _mockCourses[key] = CourseModel.fromMap(key, Map<String, dynamic>.from(val));
        });
      }
      if (classesStr != null) {
        final Map<String, dynamic> decoded = jsonDecode(classesStr);
        decoded.forEach((key, val) {
          final list = (val as List).map((c) => ClassModel.fromMap(c['id'] ?? '', Map<String, dynamic>.from(c))).toList();
          _mockClasses[key] = list;
        });
      }
      if (enrollmentsStr != null) {
        final Map<String, dynamic> decoded = jsonDecode(enrollmentsStr);
        decoded.forEach((key, val) {
          _mockEnrollments[key] = EnrollmentModel.fromMap(key, Map<String, dynamic>.from(val));
        });
      }
      if (paymentsStr != null) {
        final Map<String, dynamic> decoded = jsonDecode(paymentsStr);
        decoded.forEach((key, val) {
          _mockPayments[key] = PaymentModel.fromMap(key, Map<String, dynamic>.from(val));
        });
      }
      if (progressStr != null) {
        final Map<String, dynamic> decoded = jsonDecode(progressStr);
        decoded.forEach((key, val) {
          final list = (val as List).map((p) => ProgressModel.fromMap(p['id'] ?? '', Map<String, dynamic>.from(p))).toList();
          _mockProgress[key] = list;
        });
      }
      debugPrint('DBService: Mock data cargada desde SharedPreferences.');
    } catch (e) {
      debugPrint('DBService: Error al cargar datos persistidos: $e');
    }
  }

  // Guardar datos locales en SharedPreferences
  Future<void> _saveMockDataToPrefs() async {
    if (_prefs == null) return;
    try {
      final usersMap = _mockUsers.map((key, value) => MapEntry(key, value.toMap()));
      final coursesMap = _mockCourses.map((key, value) => MapEntry(key, value.toMap()));
      final enrollmentsMap = _mockEnrollments.map((key, value) => MapEntry(key, value.toMap()));
      final paymentsMap = _mockPayments.map((key, value) => MapEntry(key, value.toMap()));
      
      final classesMap = _mockClasses.map((key, list) => MapEntry(key, list.map((c) => {'id': c.id, ...c.toMap()}).toList()));
      final progressMap = _mockProgress.map((key, list) => MapEntry(key, list.map((p) => {'id': p.id, ...p.toMap()}).toList()));

      await _prefs!.setString('mock_users', jsonEncode(usersMap));
      await _prefs!.setString('mock_courses', jsonEncode(coursesMap));
      await _prefs!.setString('mock_classes', jsonEncode(classesMap));
      await _prefs!.setString('mock_enrollments', jsonEncode(enrollmentsMap));
      await _prefs!.setString('mock_payments', jsonEncode(paymentsMap));
      await _prefs!.setString('mock_progress', jsonEncode(progressMap));
    } catch (e) {
      debugPrint('DBService: Error al guardar mock data en SharedPreferences: $e');
    }
  }

  // Semilla de datos de prueba
  void _seedInitialData() {
    // Usuarios por defecto
    final admin = UserModel(
      uid: 'admin_ashley',
      nombre: 'Ashley',
      apellido: 'Dance',
      email: 'admin@danceashley.com',
      telefono: '+525512345678',
      fotoPerfil: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=300&auto=format&fit=crop&q=80',
      fechaNacimiento: '1995-04-12',
      fechaRegistro: DateTime.now().subtract(const Duration(days: 30)),
      rol: 'Administrador',
      activo: true,
    );
    final instructor = UserModel(
      uid: 'instructor_carlos',
      nombre: 'Carlos',
      apellido: 'Valdez',
      email: 'instructor@danceashley.com',
      telefono: '+525587654321',
      fotoPerfil: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=300&auto=format&fit=crop&q=80',
      fechaNacimiento: '1988-09-18',
      fechaRegistro: DateTime.now().subtract(const Duration(days: 25)),
      rol: 'Instructor',
      activo: true,
    );
    final student = UserModel(
      uid: 'student_sofia',
      nombre: 'Sofía',
      apellido: 'Hernández',
      email: 'student@danceashley.com',
      telefono: '+525544332211',
      fotoPerfil: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=300&auto=format&fit=crop&q=80',
      fechaNacimiento: '2001-11-05',
      fechaRegistro: DateTime.now().subtract(const Duration(days: 10)),
      rol: 'Estudiante',
      activo: true,
    );

    _mockUsers[admin.uid] = admin;
    _mockUsers[instructor.uid] = instructor;
    _mockUsers[student.uid] = student;

    // Instructor Details
    final carlosDetails = InstructorModel(
      id: 'inst_details_carlos',
      uidUsuario: 'instructor_carlos',
      biografia: 'Bailarín internacional con más de 12 años de experiencia',
      especialidad: 'Ritmos Latinos (Salsa & Bachata)',
      anosExperiencia: 12,
      certificaciones: ['Campeón Nacional de Salsa 2021'],
      calificacionPromedio: 4.9,
    );
    _mockInstructors[carlosDetails.uidUsuario] = carlosDetails;

    // Categorías
    final cats = [
      CategoryModel(id: 'cat_salsa', nombre: 'Salsa', descripcion: 'Ritmo rápido, giros increíbles', imagen: AppAssets.salsaCover, color: '#7B2FF7'),
      CategoryModel(id: 'cat_bachata', nombre: 'Bachata', descripcion: 'Sensualidad, ritmo suave', imagen: AppAssets.bachataCover, color: '#F107A3'),
    ];
    for (var c in cats) {
      _mockCategories[c.id] = c;
    }

    // Cursos
    final course1 = CourseModel(
      id: 'course_salsa_101',
      idInstructor: 'instructor_carlos',
      idCategoria: 'cat_salsa',
      titulo: 'Salsa Cubana para Principiantes',
      descripcion: 'Domina los pasos básicos',
      nivel: 'Principiante',
      precio: 19.99,
      imagenPortada: AppAssets.salsaCover,
      banner: AppAssets.salsaCover,
      totalClases: 4,
      fechaCreacion: DateTime.now().subtract(const Duration(days: 20)),
      publicado: true,
    );

    _mockCourses[course1.id] = course1;
  }

  // ==========================================
  // 👤 USUARIOS
  // ==========================================

  Future<UserModel?> getUser(String uid) async {
    if (AppConfig.useMockMode) {
      return _mockUsers[uid];
    } else {
      final doc = await _firestore!.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.id, doc.data()!);
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    if (AppConfig.useMockMode) {
      return _mockUsers.values.toList();
    } else {
      final snap = await _firestore!.collection('users').get();
      return snap.docs.map((doc) => UserModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<void> saveUser(UserModel user) async {
    try {
      if (AppConfig.useMockMode) {
        _mockUsers[user.uid] = user;
        await _saveMockDataToPrefs();
        debugPrint('✅ Usuario guardado en Mock Mode');
      } else {
        if (_firestore == null) throw Exception('Firestore no está inicializado');
        
        await _firestore!
            .collection('users')
            .doc(user.uid)
            .set(user.toMap())
            .timeout(const Duration(seconds: 30));
            
        debugPrint('✅ Usuario guardado en Firestore');
      }
    } catch (e) {
      debugPrint('❌ Error en saveUser: $e');
      rethrow;
    }
  }

  Future<void> deleteUser(String uid) async {
    if (AppConfig.useMockMode) {
      _mockUsers.remove(uid);
      await _saveMockDataToPrefs();
    } else {
      await _firestore!.collection('users').doc(uid).delete();
    }
  }

  // ==========================================
  // 👨‍🏫 INSTRUCTORES
  // ==========================================

  Future<InstructorModel?> getInstructor(String uidUsuario) async {
    if (AppConfig.useMockMode) {
      return _mockInstructors[uidUsuario];
    } else {
      final snap = await _firestore!
          .collection('instructors')
          .where('uid_usuario', isEqualTo: uidUsuario)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      return InstructorModel.fromMap(snap.docs.first.id, snap.docs.first.data());
    }
  }

  Future<List<InstructorModel>> getAllInstructors() async {
    if (AppConfig.useMockMode) {
      return _mockInstructors.values.toList();
    } else {
      final snap = await _firestore!.collection('instructors').get();
      return snap.docs.map((doc) => InstructorModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<void> saveInstructor(InstructorModel inst) async {
    if (AppConfig.useMockMode) {
      _mockInstructors[inst.uidUsuario] = inst;
      await _saveMockDataToPrefs();
    } else {
      final docRef = _firestore!.collection('instructors').doc(inst.id);
      await docRef.set(inst.toMap());
    }
  }

  // ==========================================
  // 🎨 CATEGORÍAS
  // ==========================================

  Future<List<CategoryModel>> getCategories() async {
    if (AppConfig.useMockMode) {
      return _mockCategories.values.toList();
    } else {
      final snap = await _firestore!.collection('categories').get();
      return snap.docs.map((doc) => CategoryModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<void> saveCategory(CategoryModel cat) async {
    final id = cat.id.isEmpty ? const Uuid().v4() : cat.id;
    if (AppConfig.useMockMode) {
      _mockCategories[id] = cat.copyWith(id: id);
      await _saveMockDataToPrefs();
    } else {
      await _firestore!.collection('categories').doc(id).set(cat.toMap());
    }
  }

  // ==========================================
  // 🎓 CURSOS
  // ==========================================

  Future<List<CourseModel>> getCourses() async {
    if (AppConfig.useMockMode) {
      return _mockCourses.values.toList();
    } else {
      try {
        if (_firestore == null) throw Exception('Firestore no está inicializado');
        
        final snap = await _firestore!.collection('courses').get();
        final courses = snap.docs.map((doc) => CourseModel.fromMap(doc.id, doc.data())).toList();
        debugPrint('✅ Cursos cargados: ${courses.length}');
        return courses;
      } catch (e) {
        debugPrint('❌ Error cargando cursos: $e');
        return [];
      }
    }
  }

  Future<void> saveCourse(CourseModel course) async {
    final id = course.id.isEmpty ? const Uuid().v4() : course.id;
    final updated = course.copyWith(id: id);

    if (AppConfig.useMockMode) {
      _mockCourses[id] = updated;
      await _saveMockDataToPrefs();
      debugPrint('✅ Curso guardado en Mock Mode: ${updated.titulo}');
    } else {
      try {
        if (_firestore == null) throw Exception('Firestore no está inicializado');
        
        debugPrint('🔥 Guardando curso: ${updated.titulo}');
        await _firestore!.collection('courses').doc(id).set(updated.toMap());
        debugPrint('✅ Curso guardado en Firestore');
      } catch (e) {
        debugPrint('❌ Error guardando curso: $e');
        rethrow;
      }
    }
  }

  Future<void> deleteCourse(String idCurso) async {
    if (AppConfig.useMockMode) {
      _mockCourses.remove(idCurso);
      _mockClasses.remove(idCurso);
      await _saveMockDataToPrefs();
    } else {
      await _firestore!.collection('courses').doc(idCurso).delete();
    }
  }

  // ==========================================
  // 📖 CLASES
  // ==========================================

  Future<List<ClassModel>> getAllClasses() async {
    if (AppConfig.useMockMode) {
      final all = <ClassModel>[];
      _mockClasses.values.forEach((list) => all.addAll(list));
      return all;
    } else {
      final snap = await _firestore!.collection('classes').get();
      return snap.docs.map((doc) => ClassModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<List<ClassModel>> getClasses(String idCurso) async {
    if (AppConfig.useMockMode) {
      final list = _mockClasses[idCurso] ?? [];
      list.sort((a, b) => a.orden.compareTo(b.orden));
      return list;
    } else {
      final snap = await _firestore!
          .collection('classes')
          .where('id_curso', isEqualTo: idCurso)
          .get();
      final list = snap.docs.map((doc) => ClassModel.fromMap(doc.id, doc.data())).toList();
      list.sort((a, b) => a.orden.compareTo(b.orden));
      return list;
    }
  }

  Future<void> saveClass(ClassModel cl) async {
    final id = cl.id.isEmpty ? const Uuid().v4() : cl.id;
    final updated = cl.copyWith(id: id);

    if (AppConfig.useMockMode) {
      final list = _mockClasses[cl.idCurso] ?? [];
      final index = list.indexWhere((e) => e.id == id);
      if (index >= 0) {
        list[index] = updated;
      } else {
        list.add(updated);
      }
      _mockClasses[cl.idCurso] = list;
      await _saveMockDataToPrefs();
    } else {
      await _firestore!.collection('classes').doc(id).set(updated.toMap());
    }
  }

  Future<void> deleteClass(String idCurso, String idClase) async {
    if (AppConfig.useMockMode) {
      final list = _mockClasses[idCurso] ?? [];
      list.removeWhere((c) => c.id == idClase);
      _mockClasses[idCurso] = list;
      await _saveMockDataToPrefs();
    } else {
      await _firestore!.collection('classes').doc(idClase).delete();
    }
  }

  // ==========================================
  // 💳 PAGOS
  // ==========================================

  Future<List<PaymentModel>> getAllPayments() async {
    if (AppConfig.useMockMode) {
      return _mockPayments.values.toList();
    } else {
      final snap = await _firestore!.collection('payments').get();
      return snap.docs.map((doc) => PaymentModel.fromMap(doc.id, doc.data())).toList();
    }
  }

  Future<void> savePayment(PaymentModel payment) async {
    final id = payment.id.isEmpty ? const Uuid().v4() : payment.id;
    final updated = payment.copyWith(id: id);

    if (AppConfig.useMockMode) {
      _mockPayments[id] = updated;
      await _saveMockDataToPrefs();
    } else {
      await _firestore!.collection('payments').doc(id).set(updated.toMap());
    }
  }

  // ==========================================
  // ⚡ STREAMS EN TIEMPO REAL
  // ==========================================

  Stream<List<CourseModel>> coursesStream() {
    return _firestore!.collection('courses').snapshots().map((snap) {
      return snap.docs.map((doc) => CourseModel.fromMap(doc.id, doc.data())).toList();
    });
  }

  Stream<List<CategoryModel>> categoriesStream() {
    return _firestore!.collection('categories').snapshots().map((snap) {
      return snap.docs.map((doc) => CategoryModel.fromMap(doc.id, doc.data())).toList();
    });
  }

  Stream<List<ClassModel>> classesStream(String idCurso) {
    return _firestore!
        .collection('classes')
        .where('id_curso', isEqualTo: idCurso)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((doc) => ClassModel.fromMap(doc.id, doc.data())).toList();
          list.sort((a, b) => a.orden.compareTo(b.orden));
          return list;
        });
  }
}