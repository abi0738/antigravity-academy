import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants.dart';
import '../../../models/course_model.dart';
import '../../../providers/progress_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/custom_textfield.dart';
import '../../../widgets/neon_button.dart';
import '../../../widgets/glass_card.dart';

class PaymentScreen extends StatefulWidget {
  final CourseModel course;

  const PaymentScreen({
    Key? key,
    required this.course,
  }) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _holderController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  String _paymentMethod = 'Tarjeta';

  @override
  void dispose() {
    _holderController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _processPayment() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final progressProvider = Provider.of<ProgressProvider>(context, listen: false);

      final success = await progressProvider.enrollAndPay(
        uidUsuario: authProvider.currentUser!.uid,
        course: widget.course,
        metodoPago: _paymentMethod,
        tarjetaNumero: _numberController.text.trim(),
      );

      if (success && mounted) {
        Navigator.pop(context); // Retorna al detalle del curso desbloqueado
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressProvider = Provider.of<ProgressProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pasarela de Pago'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Resumen de Compra
                FadeInDown(
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    borderColor: AppColors.vibrantPink.withOpacity(0.2),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            widget.course.imagenPortada,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.course.titulo,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              const Text('Acceso ilimitado de por vida', style: TextStyle(color: AppColors.grayText, fontSize: 11)),
                              const SizedBox(height: 6),
                              Text(
                                '\$${widget.course.precio.toStringAsFixed(2)} USD',
                                style: const TextStyle(color: AppColors.vibrantPink, fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Formulario de Tarjeta
                FadeInUp(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detalles de Facturación',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        
                        CustomTextField(
                          controller: _holderController,
                          labelText: 'Nombre del Tarjetahabiente',
                          hintText: 'JUAN PEREZ SANCHEZ',
                          prefixIcon: Icons.person_outline,
                          validator: (val) => val == null || val.isEmpty ? 'Requerido' : null,
                        ),
                        const SizedBox(height: 16),
                        
                        CustomTextField(
                          controller: _numberController,
                          labelText: 'Número de Tarjeta',
                          hintText: '4152 3658 9852 1478',
                          prefixIcon: Icons.credit_card_outlined,
                          keyboardType: TextInputType.number,
                          validator: (val) {
                            if (val == null || val.isEmpty) return 'Requerido';
                            if (val.length < 16) return 'Número incompleto';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: _expiryController,
                                labelText: 'Vencimiento',
                                hintText: 'MM/AA',
                                prefixIcon: Icons.date_range_outlined,
                                keyboardType: TextInputType.datetime,
                                validator: (val) {
                                  if (val == null || val.isEmpty) return 'Requerido';
                                  if (!RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(val)) return 'Formato MM/AA';
                                  
                                  final parts = val.split('/');
                                  final month = int.parse(parts[0]);
                                  final year = int.parse('20${parts[1]}');
                                  final now = DateTime.now();
                                  
                                  if (year < now.year || (year == now.year && month < now.month)) {
                                    return 'Tarjeta vencida';
                                  }
                                  
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CustomTextField(
                                controller: _cvvController,
                                labelText: 'CVV',
                                hintText: '123',
                                prefixIcon: Icons.security_outlined,
                                keyboardType: TextInputType.number,
                                isPassword: true,
                                validator: (val) => val == null || val.isEmpty ? 'Requerido' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 36),

                        // Botón de Pago
                        progressProvider.isLoading
                            ? const Center(child: CircularProgressIndicator(color: AppColors.neonPurple))
                            : NeonButton(
                                text: 'COMPLETAR PAGO AHORA',
                                onPressed: _processPayment,
                                shadowColor: AppColors.electricBlue,
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
