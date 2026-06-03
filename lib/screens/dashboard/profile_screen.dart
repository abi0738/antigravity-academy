import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/course_provider.dart';
import '../../models/course_model.dart';
import '../../services/storage_service.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/neon_button.dart';
import '../../widgets/glass_card.dart';
import '../../routes/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();

  String _fotoUrl = '';
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    _fillUserData();
  }

  void _fillUserData() {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _nombreCtrl.text = user.nombre;
      _apellidoCtrl.text = user.apellido;
      _telefonoCtrl.text = user.telefono;
      _fotoUrl = user.fotoPerfil;
      
      // Cargar inscripciones si el rol es estudiante
      if (user.rol.toLowerCase() == 'estudiante') {
        Provider.of<ProgressProvider>(context, listen: false).loadStudentData(user.uid);
      }
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _telefonoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImage() async {
    final file = await StorageService.instance.pickImage(ImageSource.gallery);
    if (file != null) {
      setState(() {
        _imageFile = file;
      });
      
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        final uploadedUrl = await StorageService.instance.uploadFile(
          file: file,
          path: 'profiles/${user.uid}.jpg',
        );
        setState(() {
          _fotoUrl = uploadedUrl;
        });
      }
    }
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.updateProfile(
        nombre: _nombreCtrl.text.trim(),
        apellido: _apellidoCtrl.text.trim(),
        telefono: _telefonoCtrl.text.trim(),
        fotoPerfil: _fotoUrl,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Usuario no autenticado.')));
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  FadeInDown(
                    child: const Text(
                      'Mi Perfil de Baile 💃',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Avatar con botón de cambio
                  FadeInDown(
                    delay: const Duration(milliseconds: 100),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 56,
                          backgroundImage: _imageFile != null
                              ? FileImage(_imageFile!)
                              : getProfileImageProvider(_fotoUrl),
                          backgroundColor: Colors.white10,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _pickAndUploadImage,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.primaryGradient,
                              ),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Nombre y Rol
                  Text(
                    '${user.nombre} ${user.apellido}',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.rol.toUpperCase(),
                    style: const TextStyle(color: AppColors.electricBlue, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.0),
                  ),
                  const SizedBox(height: 28),

                  // Campos editables
                  FadeInUp(
                    child: GlassCard(
                      borderColor: Colors.white10,
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: _nombreCtrl,
                            labelText: 'Nombre',
                            hintText: 'Nombre',
                            prefixIcon: Icons.person_outline,
                            validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _apellidoCtrl,
                            labelText: 'Apellido',
                            hintText: 'Apellido',
                            prefixIcon: Icons.person_outline,
                            validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _telefonoCtrl,
                            labelText: 'Teléfono de Contacto',
                            hintText: '5566778899',
                            prefixIcon: Icons.phone_android_outlined,
                            keyboardType: TextInputType.phone,
                            validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botón de guardar
                  FadeInUp(
                    delay: const Duration(milliseconds: 100),
                    child: authProvider.isLoading
                        ? const CircularProgressIndicator(color: AppColors.neonPurple)
                        : NeonButton(
                            text: 'GUARDAR CAMBIOS',
                            onPressed: _saveProfile,
                          ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Mis Cursos Inscritos
                  if (user.rol.toLowerCase() == 'estudiante')
                    FadeInUp(
                      delay: const Duration(milliseconds: 150),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mis Cursos Inscritos',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Consumer2<ProgressProvider, CourseProvider>(
                            builder: (context, progressProvider, courseProvider, child) {
                              if (progressProvider.isLoading) {
                                return const Center(child: CircularProgressIndicator());
                              }
                              if (progressProvider.userEnrollments.isEmpty) {
                                return const GlassCard(
                                  padding: EdgeInsets.all(16),
                                  child: Center(
                                    child: Text('Aún no estás inscrito en ningún curso.', style: TextStyle(color: AppColors.grayText)),
                                  ),
                                );
                              }
                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: progressProvider.userEnrollments.length,
                                itemBuilder: (context, index) {
                                  final enrollment = progressProvider.userEnrollments[index];
                                  final course = courseProvider.courses.firstWhere(
                                    (c) => c.id == enrollment.idCurso,
                                    orElse: () => CourseModel(id: '', idInstructor: '', idCategoria: '', titulo: 'Curso Desconocido', descripcion: '', nivel: '', precio: 0, imagenPortada: '', banner: '', totalClases: 0, fechaCreacion: DateTime.now(), publicado: false),
                                  );
                                  
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12.0),
                                    child: GlassCard(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: course.imagenPortada.isNotEmpty ? Image.network(course.imagenPortada, width: 60, height: 60, fit: BoxFit.cover) : Container(width: 60, height: 60, color: Colors.white10),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(course.titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                                const SizedBox(height: 4),
                                                Text('Estado: ${enrollment.estado}', style: const TextStyle(color: AppColors.grayText, fontSize: 11)),
                                                const SizedBox(height: 8),
                                                LinearProgressIndicator(
                                                  value: enrollment.progresoPorcentaje / 100,
                                                  backgroundColor: Colors.white10,
                                                  color: AppColors.neonPurple,
                                                  minHeight: 4,
                                                ),
                                                const SizedBox(height: 4),
                                                Text('${enrollment.progresoPorcentaje.toStringAsFixed(0)}% Completado', style: const TextStyle(color: AppColors.electricBlue, fontSize: 10, fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Botón Cerrar Sesión
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: TextButton.icon(
                      onPressed: () async {
                        await authProvider.signOut();
                        if (mounted) {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppRoutes.login,
                            (route) => false,
                          );
                        }
                      },
                      icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 18),
                      label: const Text(
                        'CERRAR SESIÓN',
                        style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
