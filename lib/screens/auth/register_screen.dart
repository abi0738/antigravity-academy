import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../routes/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/neon_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _birthController = TextEditingController();

  String _selectedRol = 'Estudiante'; // 'Estudiante' o 'Instructor'

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _telefonoController.dispose();
    _birthController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 6570)), // ~18 años
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.neonPurple,
              onPrimary: Colors.white,
              surface: Color(0xFF1E1E22),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _birthController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.register(
        nombre: _nombreController.text.trim(),
        apellido: _apellidoController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        telefono: _telefonoController.text.trim(),
        fechaNacimiento: _birthController.text,
        rol: _selectedRol,
      );
      if (success && mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Cuenta'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.darkGradient,
        ),
        child: Stack(
          children: [
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                  child: Column(
                    children: [
                      // Encabezado
                      FadeInDown(
                        duration: const Duration(milliseconds: 600),
                        child: const Column(
                          children: [
                            Text(
                              'Únete a DanceAshley',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Completa tus datos para registrarte',
                              style: TextStyle(color: AppColors.grayText, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Formulario
                      FadeInUp(
                        duration: const Duration(milliseconds: 600),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              // Nombre y Apellido
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      controller: _nombreController,
                                      labelText: 'Nombre',
                                      hintText: 'Juan',
                                      prefixIcon: Icons.person_outline,
                                      validator: (val) => val == null || val.isEmpty ? 'Requerido' : null,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: CustomTextField(
                                      controller: _apellidoController,
                                      labelText: 'Apellido',
                                      hintText: 'Pérez',
                                      prefixIcon: Icons.person_outline,
                                      validator: (val) => val == null || val.isEmpty ? 'Requerido' : null,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              
                              // Correo
                              CustomTextField(
                                controller: _emailController,
                                labelText: 'Correo Electrónico',
                                hintText: 'juan@ejemplo.com',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: (val) {
                                  if (val == null || val.isEmpty) return 'El correo es requerido';
                                  if (!val.contains('@')) return 'Ingrese un correo válido';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),

                              // Teléfono y Nacimiento
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      controller: _telefonoController,
                                      labelText: 'Teléfono',
                                      hintText: '5512345678',
                                      prefixIcon: Icons.phone_android_outlined,
                                      keyboardType: TextInputType.phone,
                                      validator: (val) => val == null || val.isEmpty ? 'Requerido' : null,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: CustomTextField(
                                      controller: _birthController,
                                      labelText: 'F. Nacimiento',
                                      hintText: 'AAAA-MM-DD',
                                      prefixIcon: Icons.calendar_today_outlined,
                                      readOnly: true,
                                      onTap: _selectDate,
                                      validator: (val) => val == null || val.isEmpty ? 'Requerido' : null,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Contraseña
                              CustomTextField(
                                controller: _passwordController,
                                labelText: 'Contraseña',
                                hintText: 'Min. 6 caracteres',
                                prefixIcon: Icons.lock_outline_rounded,
                                isPassword: true,
                                validator: (val) =>
                                    val == null || val.length < 6 ? 'Mínimo 6 caracteres' : null,
                              ),
                              const SizedBox(height: 24),

                              // Selección de Rol
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: EdgeInsets.only(left: 4.0, bottom: 8),
                                  child: Text(
                                    '¿Cuál es tu Rol?',
                                    style: TextStyle(
                                      color: AppColors.softWhite,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildRoleSelectOption('Estudiante', Icons.school_outlined),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildRoleSelectOption('Instructor', Icons.sports_kabaddi_outlined),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 32),

                              // Botón de Registro
                              authProvider.isLoading
                                  ? const CircularProgressIndicator(color: AppColors.neonPurple)
                                  : NeonButton(
                                      text: 'REGISTRARSE',
                                      onPressed: _submit,
                                    ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleSelectOption(String rol, IconData icon) {
    final bool isSelected = _selectedRol == rol;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRol = rol;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.neonPurple.withOpacity(0.2) : const Color(0xFF1E1E22),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppColors.neonPurple : Colors.white10,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppColors.neonPurple : AppColors.grayText,
            ),
            const SizedBox(width: 8),
            Text(
              rol,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.grayText,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
