// models/payment_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
class PaymentModel {
  final String id;
  final String idInscripcion;
  final double monto;
  final String metodoPago;
  final String referenciaTransaccion;
  final DateTime fechaPago;
  final String estado;

  PaymentModel({
    required this.id,
    required this.idInscripcion,
    required this.monto,
    required this.metodoPago,
    required this.referenciaTransaccion,
    required this.fechaPago,
    required this.estado,
  });

  // ✅ AGREGAR ESTE MÉTODO
  PaymentModel copyWith({
    String? id,
    String? idInscripcion,
    double? monto,
    String? metodoPago,
    String? referenciaTransaccion,
    DateTime? fechaPago,
    String? estado,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      idInscripcion: idInscripcion ?? this.idInscripcion,
      monto: monto ?? this.monto,
      metodoPago: metodoPago ?? this.metodoPago,
      referenciaTransaccion: referenciaTransaccion ?? this.referenciaTransaccion,
      fechaPago: fechaPago ?? this.fechaPago,
      estado: estado ?? this.estado,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_inscripcion': idInscripcion,
      'monto': monto,
      'metodo_pago': metodoPago,
      'referencia_transaccion': referenciaTransaccion,
      'fecha_pago': fechaPago.toIso8601String(),
      'estado': estado,
    };
  }

  factory PaymentModel.fromMap(String id, Map<String, dynamic> map) {
    return PaymentModel(
      id: id,
      idInscripcion: map['id_inscripcion'] ?? '',
      monto: (map['monto'] ?? 0).toDouble(),
      metodoPago: map['metodo_pago'] ?? '',
      referenciaTransaccion: map['referencia_transaccion'] ?? '',
      fechaPago: (map['fecha_pago'] as Timestamp?)?.toDate() ?? DateTime.now(),
      estado: map['estado'] ?? 'Pendiente',
    );
  }
}