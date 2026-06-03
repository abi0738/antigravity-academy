import 'package:flutter/material.dart';
import '../models/enrollment_model.dart';
import '../models/payment_model.dart';
import '../models/review_model.dart';
import '../models/progress_model.dart';
import '../models/course_model.dart';
import '../services/db_service.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../core/constants.dart';
import 'package:uuid/uuid.dart';

class ProgressProvider extends ChangeNotifier {
  List<EnrollmentModel> _userEnrollments = [];
  List<PaymentModel> _allPayments = [];
  Map<String, List<ProgressModel>> _enrollmentProgress = {}; // idInscripcion -> progress
  Map<String, List<ReviewModel>> _courseReviews = {}; // idCurso -> reviews

  bool _isLoading = false;

  List<EnrollmentModel> get userEnrollments => _userEnrollments;
  List<PaymentModel> get allPayments => _allPayments;
  Map<String, List<ReviewModel>> get courseReviews => _courseReviews;
  bool get isLoading => _isLoading;
  // En progress_provider.dart
Future<List<EnrollmentModel>> getEnrollmentsByCourse(String idCurso) async {
  final allEnrollments = await DBService.instance.getAllEnrollments();
  return allEnrollments.where((e) => e.idCurso == idCurso).toList();
}


  /// Carga datos del estudiante (inscripciones y progresos)
  Future<void> loadStudentData(String uidUsuario) async {
    _isLoading = true;
    notifyListeners();
    try {
      _userEnrollments = await DBService.instance.getUserEnrollments(uidUsuario);
      
      // Cargar progresos para cada inscripción
      for (var en in _userEnrollments) {
        final prog = await DBService.instance.getProgress(en.id);
        _enrollmentProgress[en.id] = prog;
      }
    } catch (e) {
      debugPrint('ProgressProvider: Error al cargar datos del estudiante: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carga todos los pagos del sistema (para el Administrador)
  Future<void> loadAllPayments() async {
    try {
      _allPayments = await DBService.instance.getAllPayments();
      notifyListeners();
    } catch (e) {
      debugPrint('ProgressProvider: Error al cargar todos los pagos: $e');
    }
  }

  /// Determina si el estudiante está inscrito en un curso específico
  bool isEnrolled(String idCurso) {
    return _userEnrollments.any((e) => e.idCurso == idCurso);
  }

  /// Obtiene la inscripción activa de un curso específico
  EnrollmentModel? getEnrollmentForCourse(String idCurso) {
    try {
      return _userEnrollments.firstWhere((e) => e.idCurso == idCurso);
    } catch (_) {
      return null;
    }
  }

  /// Obtiene la lista de clases completadas de una inscripción
  List<String> getCompletedClassesIds(String idInscripcion) {
    final list = _enrollmentProgress[idInscripcion] ?? [];
    return list.where((p) => p.completada).map((p) => p.idClase).toList();
  }

  /// Inscribe a un estudiante en un curso realizando un pago visual ficticio
  Future<bool> enrollAndPay({
    required String uidUsuario,
    required CourseModel course,
    required String metodoPago,
    required String tarjetaNumero,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      // 1. Crear Inscripción
      final enrollment = await DBService.instance.enrollUser(uidUsuario, course.id);
      
      // 2. Crear Transacción de Pago
      final reference = 'TX-${const Uuid().v4().substring(0, 8).toUpperCase()}';
      final payment = PaymentModel(
        id: '',
        idInscripcion: enrollment.id,
        monto: course.precio,
        metodoPago: metodoPago,
        referenciaTransaccion: reference,
        fechaPago: DateTime.now(),
        estado: 'Aprobado',
      );
      await DBService.instance.savePayment(payment);

      // 3. Recargar estado local
      await loadStudentData(uidUsuario);
      await loadAllPayments();

      Fluttertoast.showToast(
        msg: "¡Inscripción exitosa! Curso desbloqueado.",
        backgroundColor: AppColors.electricBlue,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
      );
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: "Error en la pasarela de pago.");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Completa una clase de un curso y actualiza el progreso general
  Future<void> completeClass({
    required String uidUsuario,
    required String idInscripcion,
    required String idClase,
    required String idCurso,
  }) async {
    try {
      await DBService.instance.completeClass(idInscripcion, idClase, idCurso);
      
      // Recargar progresos e inscripción
      final prog = await DBService.instance.getProgress(idInscripcion);
      _enrollmentProgress[idInscripcion] = prog;
      
      // Recargar inscripciones
      _userEnrollments = await DBService.instance.getUserEnrollments(uidUsuario);
      notifyListeners();
      
      Fluttertoast.showToast(
        msg: "¡Excelente paso! Clase completada. 🎉",
        backgroundColor: AppColors.neonPurple,
      );
    } catch (e) {
      debugPrint('ProgressProvider: Error al completar clase: $e');
    }
  }

  // ==========================================
  // ⭐ RESEÑAS & ESTRELLAS
  // ==========================================

  Future<List<ReviewModel>> getReviewsForCourse(String idCurso) async {
    try {
      final list = await DBService.instance.getReviews(idCurso);
      _courseReviews[idCurso] = list;
      notifyListeners();
      return list;
    } catch (e) {
      debugPrint('ProgressProvider: Error al cargar reseñas del curso $idCurso: $e');
      return [];
    }
  }

  Future<void> addReview({
    required String uidUsuario,
    required String idCurso,
    required double calificacion,
    required String comentario,
  }) async {
    try {
      final review = ReviewModel(
        id: '',
        uidUsuario: uidUsuario,
        idCurso: idCurso,
        calificacion: calificacion,
        comentario: comentario,
        fechaResena: DateTime.now(),
      );
      await DBService.instance.saveReview(review);
      
      // Invalidar caché de reseñas
      _courseReviews.remove(idCurso);
      await getReviewsForCourse(idCurso);
      
      Fluttertoast.showToast(msg: "¡Gracias por valorar nuestro curso!");
    } catch (e) {
      Fluttertoast.showToast(msg: "Error al registrar valoración.");
    }
  }
}
