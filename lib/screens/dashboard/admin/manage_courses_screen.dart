import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants.dart';
import '../../../models/course_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/course_provider.dart';
import '../../../services/db_service.dart';
import '../../../widgets/custom_textfield.dart';
import '../../../widgets/glass_card.dart';

class ManageCoursesScreen extends StatefulWidget {
  const ManageCoursesScreen({Key? key}) : super(key: key);

  @override
  State<ManageCoursesScreen> createState() => _ManageCoursesScreenState();
}

class _ManageCoursesScreenState extends State<ManageCoursesScreen> {
  final _catNameCtrl = TextEditingController();
  final _catDescCtrl = TextEditingController();

  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _imgCtrl = TextEditingController();
  
  String? _selectedNivel = 'Principiante';
  String? _selectedCategoria;
  String? _selectedInstructor;

  List<UserModel> _instructors = [];

  @override
  void initState() {
    super.initState();
    _loadInstructors();
  }

  Future<void> _loadInstructors() async {
    final users = await DBService.instance.getAllUsers();
    setState(() {
      _instructors = users.where((u) => u.rol == 'Instructor').toList();
    });
  }

  @override
  void dispose() {
    _catNameCtrl.dispose();
    _catDescCtrl.dispose();
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    _precioCtrl.dispose();
    _imgCtrl.dispose();
    super.dispose();
  }

  void _showAddCategoryDialog() {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E22),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Agregar Disciplina / Categoría 🎨', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: _catNameCtrl,
                labelText: 'Nombre del Ritmo',
                hintText: 'Kizomba',
                prefixIcon: Icons.music_note_rounded,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _catDescCtrl,
                labelText: 'Descripción',
                hintText: 'Ritmo sensual angoleño...',
                prefixIcon: Icons.description_outlined,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: AppColors.grayText)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_catNameCtrl.text.trim().isEmpty || _catDescCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor completa todos los campos')),
                  );
                  return;
                }

                await courseProvider.addCategory(
                  _catNameCtrl.text.trim(),
                  _catDescCtrl.text.trim(),
                  'https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=300',
                  '#FF007F',
                );

                _catNameCtrl.clear();
                _catDescCtrl.clear();

                if (mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.neonPurple),
              child: const Text('CREAR'),
            ),
          ],
        );
      },
    );
  }

  void _showAddCourseDialog() {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    
    if (courseProvider.categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero debes crear una categoría.')),
      );
      return;
    }
    
    _tituloCtrl.clear();
    _descCtrl.clear();
    _precioCtrl.clear();
    _imgCtrl.clear();
    _selectedNivel = 'Principiante';
    _selectedCategoria = courseProvider.categories.first.id;
    _selectedInstructor = _instructors.isNotEmpty ? _instructors.first.uid : null;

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
                        controller: _tituloCtrl,
                        labelText: 'Título del Curso',
                        hintText: 'Ej. Salsa Básica',
                        prefixIcon: Icons.title,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _descCtrl,
                        labelText: 'Descripción',
                        hintText: 'Aprende los fundamentos...',
                        prefixIcon: Icons.description_outlined,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _precioCtrl,
                        labelText: 'Precio (\$)',
                        hintText: '19.99',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.attach_money,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _imgCtrl,
                        labelText: 'URL de Portada (Opcional)',
                        hintText: 'https://...',
                        prefixIcon: Icons.image_outlined,
                      ),
                      const SizedBox(height: 16),
                      
                      DropdownButtonFormField<String>(
                        value: _selectedNivel,
                        dropdownColor: const Color(0xFF2A2A30),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Nivel',
                          filled: true,
                          fillColor: Colors.white10,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                        items: ['Principiante', 'Intermedio', 'Avanzado'].map((nivel) {
                          return DropdownMenuItem(value: nivel, child: Text(nivel));
                        }).toList(),
                        onChanged: (val) => setStateDialog(() => _selectedNivel = val),
                      ),
                      const SizedBox(height: 12),
                      
                      DropdownButtonFormField<String>(
                        value: _selectedCategoria,
                        dropdownColor: const Color(0xFF2A2A30),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Categoría',
                          filled: true,
                          fillColor: Colors.white10,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                        items: courseProvider.categories.map((cat) {
                          return DropdownMenuItem(value: cat.id, child: Text(cat.nombre));
                        }).toList(),
                        onChanged: (val) => setStateDialog(() => _selectedCategoria = val),
                      ),
                      const SizedBox(height: 12),

                      if (_instructors.isEmpty)
                        const Text('No hay instructores registrados.', style: TextStyle(color: Colors.redAccent, fontSize: 12))
                      else
                        DropdownButtonFormField<String>(
                          value: _selectedInstructor,
                          dropdownColor: const Color(0xFF2A2A30),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Instructor',
                            filled: true,
                            fillColor: Colors.white10,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                          items: _instructors.map((inst) {
                            return DropdownMenuItem(value: inst.uid, child: Text('${inst.nombre} ${inst.apellido}'));
                          }).toList(),
                          onChanged: (val) => setStateDialog(() => _selectedInstructor = val),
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
                    if (_tituloCtrl.text.isEmpty || _descCtrl.text.isEmpty || _precioCtrl.text.isEmpty || _selectedCategoria == null || _selectedInstructor == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor completa todos los campos requeridos.')));
                      return;
                    }

                    final newCourse = CourseModel(
                      id: '',
                      idInstructor: _selectedInstructor!,
                      idCategoria: _selectedCategoria!,
                      titulo: _tituloCtrl.text.trim(),
                      descripcion: _descCtrl.text.trim(),
                      nivel: _selectedNivel ?? 'Principiante',
                      precio: double.tryParse(_precioCtrl.text) ?? 0.0,
                      imagenPortada: _imgCtrl.text.isNotEmpty ? _imgCtrl.text.trim() : AppAssets.salsaCover,
                      banner: _imgCtrl.text.isNotEmpty ? _imgCtrl.text.trim() : AppAssets.salsaCover,
                      totalClases: 0,
                      fechaCreacion: DateTime.now(),
                      publicado: false,
                    );

                    await courseProvider.addCourse(newCourse);
                    if (mounted) Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.neonPurple),
                  child: const Text('CREAR CURSO'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);
    final courses = courseProvider.courses;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCourseDialog,
        backgroundColor: AppColors.neonPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gestión de Cursos 🎓',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        SizedBox(height: 4),
                        Text('Supervisa publicaciones y añade disciplinas', style: TextStyle(color: AppColors.grayText, fontSize: 12)),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: _showAddCategoryDialog,
                      icon: const Icon(Icons.add, size: 14),
                      label: const Text('Categoría', style: TextStyle(fontSize: 11)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white10,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),

              // Lista de Categorías (Disciplinas)
              if (courseProvider.categories.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text('Categorías Existentes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: courseProvider.categories.length,
                    itemBuilder: (context, index) {
                      final cat = courseProvider.categories[index];
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.electricBlue.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.electricBlue.withOpacity(0.5)),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          cat.nombre,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Lista global de cursos
              Expanded(
                child: courses.isEmpty
                    ? const Center(child: Text('No hay cursos creados en el sistema.', style: TextStyle(color: AppColors.grayText)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: courses.length,
                        itemBuilder: (context, index) {
                          final c = courses[index];
                          return FadeInUp(
                            delay: Duration(milliseconds: index * 40),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: GlassCard(
                                padding: const EdgeInsets.all(12),
                                borderColor: c.publicado ? Colors.white10 : Colors.orangeAccent.withOpacity(0.3),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(c.imagenPortada, width: 45, height: 45, fit: BoxFit.cover),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(c.titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                          const SizedBox(height: 4),
                                          Text('Nivel: ${c.nivel} • Clases: ${c.totalClases}', style: const TextStyle(color: AppColors.grayText, fontSize: 10)),
                                        ],
                                      ),
                                    ),
                                    // Toggle Publicado
                                    IconButton(
                                      icon: Icon(
                                        c.publicado ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                                        color: c.publicado ? AppColors.electricBlue : Colors.white24,
                                        size: 20,
                                      ),
                                      onPressed: () async {
                                        final updated = c.copyWith(publicado: !c.publicado);
                                        await courseProvider.updateCourse(updated);
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.white30, size: 20),
                                      onPressed: () => courseProvider.deleteCourse(c.id),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
