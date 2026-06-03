// screens/dashboard/instructor/instructor_dashboard.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/course_provider.dart';
import '../../../providers/progress_provider.dart';
import '../../../widgets/glass_card.dart';
import '../../../widgets/custom_textfield.dart';
import '../../../models/course_model.dart';
import '../../../models/class_model.dart';
import '../../../models/enrollment_model.dart';

class InstructorDashboard extends StatefulWidget {
  const InstructorDashboard({Key? key}) : super(key: key);

  @override
  State<InstructorDashboard> createState() => _InstructorDashboardState();
}

class _InstructorDashboardState extends State<InstructorDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  CourseModel? _selectedCourse;
  List<ClassModel> _courseClasses = [];
  List<EnrollmentModel> _courseEnrollments = [];
  bool _isLoading = false;

  // Controllers para crear/editar curso
  final _courseTitleCtrl = TextEditingController();
  final _courseDescCtrl = TextEditingController();
  final _courseCoverCtrl = TextEditingController();
  final _courseBannerCtrl = TextEditingController();
  final _courseCategoryCtrl = TextEditingController();
  final _coursePriceCtrl = TextEditingController();
  String _selectedLevel = 'Principiante';
  final List<String> _levels = ['Principiante', 'Intermedio', 'Avanzado', 'Profesional'];

  // Controllers para clases
  final _classTitleCtrl = TextEditingController();
  final _classDescCtrl = TextEditingController();
  final _classOrderCtrl = TextEditingController();
  final _classImgCtrl = TextEditingController();
  final _classVideoCtrl = TextEditingController();
  bool _classIsFree = false;

  // En instructor_dashboard.dart - Corregir initState

@override
void initState() {
  super.initState();
  // Asegurar que el TabController tenga length 5
  _tabController = TabController(length: 5, vsync: this);
  _loadData();
}
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    await courseProvider.loadCourses();
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final instructorCourses = courseProvider.courses.where((c) => 
      c.idInstructor == authProvider.currentUser?.uid
    ).toList();
    
    if (instructorCourses.isNotEmpty && _selectedCourse == null) {
      setState(() {
        _selectedCourse = instructorCourses.first;
      });
      await _loadCourseData();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _loadCourseData() async {
    if (_selectedCourse == null) return;
    
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);
    
    _courseClasses = await courseProvider.getClassesForCourse(_selectedCourse!.id);
    _courseEnrollments = await progressProvider.getEnrollmentsByCourse(_selectedCourse!.id);
    
    setState(() {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    _courseTitleCtrl.dispose();
    _courseDescCtrl.dispose();
    _courseCoverCtrl.dispose();
    _courseBannerCtrl.dispose();
    _courseCategoryCtrl.dispose();
    _coursePriceCtrl.dispose();
    _classTitleCtrl.dispose();
    _classDescCtrl.dispose();
    _classOrderCtrl.dispose();
    _classImgCtrl.dispose();
    _classVideoCtrl.dispose();
    super.dispose();
  }

  // ==========================================
  // 🆕 CREAR NUEVO CURSO
  // ==========================================
  void _showCreateCourseDialog() {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    String selectedCategoryId = courseProvider.categories.isNotEmpty ? courseProvider.categories.first.id : '';

    _courseTitleCtrl.clear();
    _courseDescCtrl.clear();
    _courseCoverCtrl.clear();
    _courseBannerCtrl.clear();
    _courseCategoryCtrl.clear();
    _coursePriceCtrl.clear();
    _selectedLevel = 'Principiante';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E22),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Crear Nuevo Curso 🎓', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(
                        controller: _courseTitleCtrl,
                        labelText: 'Título del Curso *',
                        hintText: 'Ej. Salsa Principiantes',
                        prefixIcon: Icons.title,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _courseDescCtrl,
                        labelText: 'Descripción *',
                        hintText: 'Describe el contenido del curso...',
                        prefixIcon: Icons.description_outlined,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _courseCoverCtrl,
                        labelText: 'URL de la Portada',
                        hintText: 'https://...',
                        prefixIcon: Icons.image_outlined,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _courseBannerCtrl,
                        labelText: 'URL del Banner',
                        hintText: 'https://...',
                        prefixIcon: Icons.image,
                      ),
                      const SizedBox(height: 12),
                      if (courseProvider.categories.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonFormField<String>(
                            value: selectedCategoryId,
                            dropdownColor: const Color(0xFF2A2A2E),
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Categoría *',
                              labelStyle: TextStyle(color: Colors.white70),
                              border: InputBorder.none,
                            ),
                            items: courseProvider.categories.map((cat) {
                              return DropdownMenuItem(
                                value: cat.id,
                                child: Text(cat.nombre),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setStateDialog(() => selectedCategoryId = value);
                              }
                            },
                          ),
                        )
                      else
                        CustomTextField(
                          controller: _courseCategoryCtrl,
                          labelText: 'Categoría (ID) *',
                          hintText: 'Ej. cat_salsa',
                          prefixIcon: Icons.category,
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedLevel,
                                  isExpanded: true,
                                  dropdownColor: const Color(0xFF2A2A2E),
                                  style: const TextStyle(color: Colors.white),
                                  items: _levels.map((level) {
                                    return DropdownMenuItem(
                                      value: level,
                                      child: Text(level),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setStateDialog(() => _selectedLevel = value);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomTextField(
                              controller: _coursePriceCtrl,
                              labelText: 'Precio *',
                              hintText: '0.00',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.attach_money,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar', style: TextStyle(color: AppColors.grayText)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_courseTitleCtrl.text.isEmpty || 
                        _courseDescCtrl.text.isEmpty || 
                        _coursePriceCtrl.text.isEmpty ||
                        (courseProvider.categories.isEmpty && _courseCategoryCtrl.text.isEmpty)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Por favor completa los campos obligatorios (*)')),
                      );
                      return;
                    }

                    final authProvider = Provider.of<AuthProvider>(context, listen: false);

                    final newCourse = CourseModel(
                      id: '', // Se generará en Firebase
                      idInstructor: authProvider.currentUser!.uid,
                      idCategoria: courseProvider.categories.isNotEmpty 
                          ? selectedCategoryId 
                          : _courseCategoryCtrl.text.trim(),
                      titulo: _courseTitleCtrl.text.trim(),
                      descripcion: _courseDescCtrl.text.trim(),
                      nivel: _selectedLevel,
                      precio: double.tryParse(_coursePriceCtrl.text) ?? 0.0,
                      imagenPortada: _courseCoverCtrl.text.trim().isNotEmpty 
                          ? _courseCoverCtrl.text.trim() 
                          : AppAssets.salsaCover,
                      banner: _courseBannerCtrl.text.trim().isNotEmpty 
                          ? _courseBannerCtrl.text.trim() 
                          : AppAssets.salsaCover,
                      totalClases: 0,
                      fechaCreacion: DateTime.now(),
                      publicado: false,
                    );

                    final success = await courseProvider.addCourse(newCourse);
                    
                    if (success) {
                      await _loadData();
                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('¡Curso creado exitosamente!')),
                        );
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Error al crear el curso. Intenta de nuevo.')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue),
                  child: const Text('CREAR CURSO'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==========================================
  // ✏️ EDITAR CURSO
  // ==========================================
  void _showEditCourseDialog() {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    String selectedCategoryId = courseProvider.categories.any((cat) => cat.id == _selectedCourse!.idCategoria)
        ? _selectedCourse!.idCategoria
        : (courseProvider.categories.isNotEmpty ? courseProvider.categories.first.id : '');

    _courseTitleCtrl.text = _selectedCourse!.titulo;
    _courseDescCtrl.text = _selectedCourse!.descripcion;
    _courseCoverCtrl.text = _selectedCourse!.imagenPortada;
    _courseBannerCtrl.text = _selectedCourse!.banner;
    _courseCategoryCtrl.text = _selectedCourse!.idCategoria;
    _selectedLevel = _selectedCourse!.nivel;
    _coursePriceCtrl.text = _selectedCourse!.precio.toString();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E22),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Editar Curso ✏️', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(
                        controller: _courseTitleCtrl,
                        labelText: 'Título del Curso',
                        hintText: 'Ej. Salsa Principiantes',
                        prefixIcon: Icons.title,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _courseDescCtrl,
                        labelText: 'Descripción',
                        hintText: 'Describe el contenido del curso...',
                        prefixIcon: Icons.description_outlined,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _courseCoverCtrl,
                        labelText: 'URL de la Portada',
                        hintText: 'https://...',
                        prefixIcon: Icons.image_outlined,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _courseBannerCtrl,
                        labelText: 'URL del Banner',
                        hintText: 'https://...',
                        prefixIcon: Icons.image,
                      ),
                      const SizedBox(height: 12),
                      if (courseProvider.categories.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonFormField<String>(
                            value: selectedCategoryId,
                            dropdownColor: const Color(0xFF2A2A2E),
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Categoría *',
                              labelStyle: TextStyle(color: Colors.white70),
                              border: InputBorder.none,
                            ),
                            items: courseProvider.categories.map((cat) {
                              return DropdownMenuItem(
                                value: cat.id,
                                child: Text(cat.nombre),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setStateDialog(() => selectedCategoryId = value);
                              }
                            },
                          ),
                        )
                      else
                        CustomTextField(
                          controller: _courseCategoryCtrl,
                          labelText: 'Categoría',
                          hintText: 'Ej. salsa, bachata, etc.',
                          prefixIcon: Icons.category,
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedLevel,
                                  isExpanded: true,
                                  dropdownColor: const Color(0xFF2A2A2E),
                                  style: const TextStyle(color: Colors.white),
                                  items: _levels.map((level) {
                                    return DropdownMenuItem(
                                      value: level,
                                      child: Text(level),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setStateDialog(() => _selectedLevel = value);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomTextField(
                              controller: _coursePriceCtrl,
                              labelText: 'Precio',
                              hintText: '0.00',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.attach_money,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar', style: TextStyle(color: AppColors.grayText)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_courseTitleCtrl.text.isEmpty || 
                        _courseDescCtrl.text.isEmpty || 
                        _coursePriceCtrl.text.isEmpty ||
                        (courseProvider.categories.isEmpty && _courseCategoryCtrl.text.isEmpty)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Por favor completa todos los campos.')),
                      );
                      return;
                    }

                    final updatedCourse = CourseModel(
                      id: _selectedCourse!.id,
                      idInstructor: _selectedCourse!.idInstructor,
                      idCategoria: courseProvider.categories.isNotEmpty
                          ? selectedCategoryId
                          : _courseCategoryCtrl.text.trim(),
                      titulo: _courseTitleCtrl.text.trim(),
                      descripcion: _courseDescCtrl.text.trim(),
                      nivel: _selectedLevel,
                      precio: double.tryParse(_coursePriceCtrl.text) ?? 0.0,
                      imagenPortada: _courseCoverCtrl.text.trim().isNotEmpty 
                          ? _courseCoverCtrl.text.trim() 
                          : AppAssets.salsaCover,
                      banner: _courseBannerCtrl.text.trim().isNotEmpty 
                          ? _courseBannerCtrl.text.trim() 
                          : AppAssets.salsaCover,
                      totalClases: _selectedCourse!.totalClases,
                      fechaCreacion: _selectedCourse!.fechaCreacion,
                      publicado: _selectedCourse!.publicado,
                    );

                    final success = await courseProvider.updateCourse(updatedCourse);
                    
                    if (success) {
                      await _loadData();
                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('¡Curso actualizado exitosamente!')),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue),
                  child: const Text('GUARDAR CAMBIOS'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==========================================
  // 🗑️ ELIMINAR CURSO
  // ==========================================
  void _confirmDeleteCourse() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar Curso'),
        content: Text('¿Eliminar el curso "${_selectedCourse?.titulo}"?\n\nTodas las clases y progreso de estudiantes se perderán.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              final courseProvider = Provider.of<CourseProvider>(context, listen: false);
              final success = await courseProvider.deleteCourse(_selectedCourse!.id);
              
              if (success) {
                await _loadData();
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Curso eliminado.')),
                  );
                }
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MÉTODOS PARA CLASES
  // ==========================================
  Widget _buildClasesTab() {
    return RefreshIndicator(
      onRefresh: _loadCourseData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _courseClasses.length + 1,
        itemBuilder: (context, index) {
          if (index == _courseClasses.length) {
            return FadeInUp(
              child: ElevatedButton.icon(
                onPressed: () => _showAddClassDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Agregar Nueva Clase'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.electricBlue,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            );
          }
          
          final classItem = _courseClasses[index];
          return FadeInUp(
            delay: Duration(milliseconds: index * 50),
            child: Card(
              color: const Color(0xFF1E1E22).withOpacity(0.5),
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: classItem.esGratuita ? Colors.green : AppColors.electricBlue,
                  child: Icon(classItem.esGratuita ? Icons.lock_open : Icons.lock, color: Colors.white, size: 16),
                ),
                title: Text(
                  '${classItem.orden}. ${classItem.titulo}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  classItem.descripcion,
                  maxLines: 2,
                  style: const TextStyle(color: AppColors.grayText, fontSize: 12),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.electricBlue, size: 20),
                      onPressed: () => _showEditClassDialog(classItem),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: () => _confirmDeleteClass(classItem),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEstudiantesTab() {
    if (_courseEnrollments.isEmpty) {
      return Center(
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline, size: 64, color: AppColors.grayText),
              const SizedBox(height: 16),
              const Text(
                'No hay estudiantes inscritos',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Comparte tu curso para atraer estudiantes',
                style: TextStyle(color: AppColors.grayText, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCourseData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _courseEnrollments.length,
        itemBuilder: (context, index) {
          final enrollment = _courseEnrollments[index];
          return FadeInUp(
            delay: Duration(milliseconds: index * 50),
            child: Card(
              color: const Color(0xFF1E1E22).withOpacity(0.5),
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text('${index + 1}'),
                ),
                title: Text(
                  'Estudiante #${enrollment.uidUsuario.substring(0, 8)}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inscrito: ${_formatDate(enrollment.fechaInscripcion)}',
                      style: const TextStyle(color: AppColors.grayText, fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: enrollment.progresoPorcentaje / 100,
                      backgroundColor: Colors.white10,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.electricBlue),
                    ),
                    Text(
                      'Progreso: ${enrollment.progresoPorcentaje.toStringAsFixed(0)}%',
                      style: const TextStyle(color: AppColors.grayText, fontSize: 10),
                    ),
                  ],
                ),
                trailing: Chip(
                  label: Text(enrollment.estado),
                  backgroundColor: enrollment.estado == 'Completado' ? Colors.green : Colors.orange,
                  labelStyle: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEstadisticasTab() {
    final completedCount = _courseEnrollments.where((e) => e.estado == 'Completado').length;
    final activeCount = _courseEnrollments.where((e) => e.estado == 'Activo').length;
    final avgProgress = _getAverageProgress();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          FadeInUp(
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    '📊 Rendimiento del Curso',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildMetricRow('Total Estudiantes', _courseEnrollments.length.toString()),
                  _buildMetricRow('Completaron el Curso', completedCount.toString()),
                  _buildMetricRow('En Progreso', activeCount.toString()),
                  _buildMetricRow('Tasa de Completitud', '${_courseEnrollments.isEmpty ? 0 : (completedCount / _courseEnrollments.length * 100).toStringAsFixed(1)}%'),
                  _buildMetricRow('Progreso Promedio', '$avgProgress%'),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: avgProgress / 100,
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.electricBlue),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          FadeInUp(
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    '⚙️ Configuración del Curso',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Curso Publicado', style: TextStyle(color: Colors.white)),
                    subtitle: Text(
                      _selectedCourse!.publicado 
                          ? 'El curso es visible para los estudiantes' 
                          : 'El curso está en modo borrador',
                      style: const TextStyle(color: AppColors.grayText, fontSize: 12),
                    ),
                    value: _selectedCourse!.publicado,
                    activeColor: AppColors.electricBlue,
                    onChanged: (value) async {
                      final updatedCourse = _selectedCourse!.copyWith(publicado: value);
                      final courseProvider = Provider.of<CourseProvider>(context, listen: false);
                      await courseProvider.updateCourse(updatedCourse);
                      await _loadData();
                    },
                  ),
                  const Divider(color: Colors.white10),
                  ListTile(
                    leading: const Icon(Icons.info_outline, color: AppColors.electricBlue),
                    title: const Text('ID del Curso', style: TextStyle(color: Colors.white70)),
                    subtitle: Text(_selectedCourse!.id, style: const TextStyle(color: AppColors.grayText, fontSize: 11)),
                  ),
                  const Divider(color: Colors.white10),
                  ListTile(
                    leading: const Icon(Icons.calendar_today, color: AppColors.electricBlue),
                    title: const Text('Fecha de Creación', style: TextStyle(color: Colors.white70)),
                    subtitle: Text(_formatDate(_selectedCourse!.fechaCreacion), style: const TextStyle(color: AppColors.grayText)),
                  ),
                  const Divider(color: Colors.white10),
                  ListTile(
                    leading: const Icon(Icons.class_, color: AppColors.electricBlue),
                    title: const Text('Total de Clases', style: TextStyle(color: Colors.white70)),
                    subtitle: Text('${_selectedCourse!.totalClases} clases', style: const TextStyle(color: AppColors.grayText)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResumenTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          FadeInUp(
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _selectedCourse!.imagenPortada,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.white10,
                        child: const Icon(Icons.music_video, size: 40),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedCourse!.titulo,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedCourse!.descripcion,
                          maxLines: 2,
                          style: const TextStyle(color: AppColors.grayText, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Chip(
                              label: Text(_selectedCourse!.nivel),
                              backgroundColor: Colors.orange.withOpacity(0.2),
                              labelStyle: const TextStyle(color: Colors.orange, fontSize: 10),
                            ),
                            const SizedBox(width: 8),
                            Chip(
                              label: Text('\$${_selectedCourse!.precio.toStringAsFixed(2)}'),
                              backgroundColor: Colors.green.withOpacity(0.2),
                              labelStyle: const TextStyle(color: Colors.green, fontSize: 10),
                            ),
                            if (_selectedCourse!.publicado)
                              Chip(
                                label: const Text('Publicado'),
                                backgroundColor: Colors.blue.withOpacity(0.2),
                                labelStyle: const TextStyle(color: Colors.blue, fontSize: 10),
                              )
                            else
                              Chip(
                                label: const Text('Borrador'),
                                backgroundColor: Colors.grey.withOpacity(0.2),
                                labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: GridView.count(
              crossAxisCount: 3,
              childAspectRatio: 0.8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildStatCard('Total Clases', _courseClasses.length.toString(), Icons.video_library, AppColors.electricBlue),
                _buildStatCard('Estudiantes', _courseEnrollments.length.toString(), Icons.people, AppColors.neonPurple),
                _buildStatCard('Progreso Promedio', '${_getAverageProgress()}%', Icons.trending_up, Colors.orangeAccent),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: const TextStyle(color: AppColors.grayText, fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.grayText, fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  double _getAverageProgress() {
    if (_courseEnrollments.isEmpty) return 0;
    final total = _courseEnrollments.fold<double>(0, (sum, e) => sum + e.progresoPorcentaje);
    return double.parse((total / _courseEnrollments.length).toStringAsFixed(0));
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAddClassDialog() {
    _classTitleCtrl.clear();
    _classDescCtrl.clear();
    _classOrderCtrl.text = (_courseClasses.length + 1).toString();
    _classImgCtrl.clear();
    _classVideoCtrl.clear();
    _classIsFree = false;

    _buildClassFormDialog(isEdit: false);
  }

  void _showEditClassDialog(ClassModel classItem) {
    _classTitleCtrl.text = classItem.titulo;
    _classDescCtrl.text = classItem.descripcion;
    _classOrderCtrl.text = classItem.orden.toString();
    _classImgCtrl.text = classItem.imagenClase;
    _classVideoCtrl.text = classItem.videoUrl ?? '';
    _classIsFree = classItem.esGratuita;

    _buildClassFormDialog(isEdit: true, existingId: classItem.id);
  }

  void _buildClassFormDialog({required bool isEdit, String? existingId}) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E22),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(isEdit ? 'Editar Clase ✏️' : 'Nueva Clase 🎥', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(
                        controller: _classTitleCtrl,
                        labelText: 'Título de la Clase',
                        hintText: 'Ej. Paso Básico',
                        prefixIcon: Icons.title,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _classDescCtrl,
                        labelText: 'Descripción',
                        hintText: 'En esta clase veremos...',
                        prefixIcon: Icons.description_outlined,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _classOrderCtrl,
                              labelText: 'Orden',
                              hintText: '1',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.format_list_numbered,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            children: [
                              const Text('¿Gratuita?', style: TextStyle(color: AppColors.grayText, fontSize: 12)),
                              Switch(
                                value: _classIsFree,
                                activeColor: AppColors.electricBlue,
                                onChanged: (val) => setStateDialog(() => _classIsFree = val),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _classImgCtrl,
                        labelText: 'URL Miniatura (Opcional)',
                        hintText: 'https://...',
                        prefixIcon: Icons.image_outlined,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _classVideoCtrl,
                        labelText: 'URL Video',
                        hintText: 'https://...',
                        prefixIcon: Icons.video_collection_outlined,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar', style: TextStyle(color: AppColors.grayText)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_classTitleCtrl.text.isEmpty || _classDescCtrl.text.isEmpty || _classOrderCtrl.text.isEmpty || _classVideoCtrl.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor completa todos los campos requeridos.')));
                      return;
                    }

                    final newClass = ClassModel(
                      id: isEdit ? existingId! : '',
                      idCurso: _selectedCourse!.id,
                      titulo: _classTitleCtrl.text.trim(),
                      descripcion: _classDescCtrl.text.trim(),
                      imagenClase: _classImgCtrl.text.isNotEmpty ? _classImgCtrl.text.trim() : AppAssets.salsaCover,
                      orden: int.tryParse(_classOrderCtrl.text) ?? 1,
                      esGratuita: _classIsFree,
                      videoUrl: _classVideoCtrl.text.trim(),
                      miniaturaVideo: _classImgCtrl.text.isNotEmpty ? _classImgCtrl.text.trim() : AppAssets.salsaCover,
                    );

                    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
                    await courseProvider.saveClass(newClass);
                    await _loadCourseData(); 
                    if (mounted) Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue),
                  child: Text(isEdit ? 'GUARDAR' : 'CREAR CLASE'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteClass(ClassModel classItem) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar Clase'),
        content: Text('¿Eliminar la clase "${classItem.titulo}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              final courseProvider = Provider.of<CourseProvider>(context, listen: false);
              await courseProvider.deleteClass(_selectedCourse!.id, classItem.id);
              await _loadCourseData();
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);
    
    final myCourses = courseProvider.courses.where((c) => 
      c.idInstructor == authProvider.currentUser?.uid
    ).toList();

    // Guard _selectedCourse: if it is deleted or changed, update it
    if (_selectedCourse != null) {
      final matchingCourse = myCourses.firstWhere(
        (c) => c.id == _selectedCourse!.id, 
        orElse: () => CourseModel(
          id: '', 
          idInstructor: '', 
          idCategoria: '', 
          titulo: '', 
          descripcion: '', 
          nivel: '', 
          precio: 0.0, 
          imagenPortada: '', 
          banner: '', 
          totalClases: 0, 
          fechaCreacion: DateTime.now(), 
          publicado: false
        )
      );
      if (matchingCourse.id.isEmpty) {
        _selectedCourse = myCourses.isNotEmpty ? myCourses.first : null;
        if (_selectedCourse != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadCourseData();
          });
        }
      } else if (matchingCourse != _selectedCourse) {
        _selectedCourse = matchingCourse;
      }
    } else if (myCourses.isNotEmpty) {
      _selectedCourse = myCourses.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadCourseData();
      });
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            children: [
              FadeInDown(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Panel de Instructor 🎓',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${authProvider.currentUser?.nombre ?? 'Instructor'} - Gestiona tus cursos',
                            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                          ),
                        ],
                      ),
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: getProfileImageProvider(authProvider.currentUser?.fotoPerfil),
                      ),
                    ],
                  ),
                ),
              ),

              FadeInUp(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '📚 Mis Cursos',
                              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            ElevatedButton.icon(
                              onPressed: _showCreateCourseDialog,
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Nuevo Curso', style: TextStyle(fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.neonPurple,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (myCourses.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.school_outlined, size: 48, color: AppColors.grayText),
                                const SizedBox(height: 8),
                                const Text(
                                  'No tienes cursos aún',
                                  style: TextStyle(color: Colors.white),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Toca "Nuevo Curso" para crear tu primer curso',
                                  style: TextStyle(color: AppColors.grayText, fontSize: 12),
                                ),
                              ],
                            ),
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: myCourses.any((c) => c.id == _selectedCourse?.id) ? _selectedCourse?.id : null,
                                  dropdownColor: const Color(0xFF1E1E22),
                                  style: const TextStyle(color: Colors.white),
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.white10,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  items: myCourses.map((course) {
                                    return DropdownMenuItem<String>(
                                      value: course.id,
                                      child: Row(
                                        children: [
                                          if (course.imagenPortada.isNotEmpty)
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(4),
                                              child: Image.network(
                                                course.imagenPortada,
                                                width: 30,
                                                height: 30,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => const Icon(Icons.music_video, size: 30),
                                              ),
                                            ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  course.titulo, 
                                                  style: const TextStyle(fontSize: 12),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                Text(
                                                  '${course.nivel} • \$${course.precio.toStringAsFixed(2)}',
                                                  style: const TextStyle(fontSize: 10, color: AppColors.grayText),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (courseId) async {
                                    final course = myCourses.firstWhere((c) => c.id == courseId);
                                    setState(() {
                                      _selectedCourse = course;
                                    });
                                    await _loadCourseData();
                                  },
                                ),
                              ),
                              if (_selectedCourse != null) ...[
                                IconButton(
                                  icon: const Icon(Icons.edit, color: AppColors.electricBlue),
                                  onPressed: _showEditCourseDialog,
                                  tooltip: 'Editar curso',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: _confirmDeleteCourse,
                                  tooltip: 'Eliminar curso',
                                ),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (_selectedCourse != null) ...[
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppColors.electricBlue,
                    unselectedLabelColor: Colors.white54,
                    indicator: BoxDecoration(
                      color: AppColors.electricBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tabs: const [
                      Tab(text: '📊 Resumen', icon: Icon(Icons.dashboard)),
                      Tab(text: '📖 Clases', icon: Icon(Icons.video_library)),
                      Tab(text: '👥 Estudiantes', icon: Icon(Icons.people)),
                      Tab(text: '📈 Estadísticas', icon: Icon(Icons.bar_chart)),
                      Tab(text: '⚙️ Config', icon: Icon(Icons.settings)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.electricBlue))
                    : _selectedCourse == null
                        ? Center(
                            child: GlassCard(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.school, size: 64, color: AppColors.grayText),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'No tienes cursos asignados',
                                    style: TextStyle(color: Colors.white, fontSize: 16),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Presiona "Nuevo Curso" para crear tu primer curso',
                                    style: TextStyle(color: AppColors.grayText, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : TabBarView(
                            controller: _tabController,
                            children: [
                              _buildResumenTab(),
                              _buildClasesTab(),
                              _buildEstudiantesTab(),
                              _buildEstadisticasTab(),
                              _buildConfigTab(),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}