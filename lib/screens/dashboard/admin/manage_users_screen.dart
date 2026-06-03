import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants.dart';
import '../../../models/user_model.dart';
import '../../../services/db_service.dart';
import '../../../widgets/custom_textfield.dart';
import '../../../widgets/neon_button.dart';
import '../../../widgets/glass_card.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({Key? key}) : super(key: key);

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  List<UserModel> _users = [];
  bool _loading = false;
  String _roleFilter = 'Todos';

  // Form controllers para crear
  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  String _selectedRol = 'Estudiante';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _emailCtrl.dispose();
    _telefonoCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    try {
      final res = await DBService.instance.getAllUsers();
      setState(() {
        _users = res;
      });
    } catch (e) {
      debugPrint('ManageUsersScreen: Error loading users: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E22),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Agregar Usuario 👤', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(
                      controller: _nombreCtrl,
                      labelText: 'Nombre',
                      hintText: 'Ana',
                      prefixIcon: Icons.person_outline,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _apellidoCtrl,
                      labelText: 'Apellido',
                      hintText: 'Gómez',
                      prefixIcon: Icons.person_outline,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _emailCtrl,
                      labelText: 'Correo Electrónico',
                      hintText: 'ana@ejemplo.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _telefonoCtrl,
                      labelText: 'Teléfono',
                      hintText: '5566778899',
                      prefixIcon: Icons.phone_android_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedRol,
                      dropdownColor: const Color(0xFF1E1E22),
                      decoration: const InputDecoration(labelText: 'Rol del Sistema'),
                      items: ['Estudiante', 'Instructor', 'Administrador'].map((r) {
                        return DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(color: Colors.white)));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            _selectedRol = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar', style: TextStyle(color: AppColors.grayText)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_nombreCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty) return;

                    final uid = 'user_admin_added_${DateTime.now().millisecondsSinceEpoch}';
                    final newUser = UserModel(
                      uid: uid,
                      nombre: _nombreCtrl.text.trim(),
                      apellido: _apellidoCtrl.text.trim(),
                      email: _emailCtrl.text.trim(),
                      telefono: _telefonoCtrl.text.trim(),
                      fotoPerfil: AppAssets.placeholderUser,
                      fechaNacimiento: '1999-01-01',
                      fechaRegistro: DateTime.now(),
                      rol: _selectedRol,
                      activo: true,
                    );

                    await DBService.instance.saveUser(newUser);

                    _nombreCtrl.clear();
                    _apellidoCtrl.clear();
                    _emailCtrl.clear();
                    _telefonoCtrl.clear();

                    await _loadUsers();

                    if (mounted) Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.neonPurple),
                  child: const Text('GUARDAR'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filtrar usuarios
    final filteredUsers = _users.where((u) {
      return _roleFilter == 'Todos' || u.rol == _roleFilter;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddUserDialog,
        backgroundColor: AppColors.vibrantPink,
        child: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gestión de Usuarios 👥',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    const Text('Administra cuentas, activa/desactiva perfiles y asigna roles', style: TextStyle(color: AppColors.grayText, fontSize: 12)),
                    const SizedBox(height: 16),
                    
                    // Filtro de roles
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: ['Todos', 'Estudiante', 'Instructor', 'Administrador'].map((role) {
                          final isSelected = _roleFilter == role;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(role, style: TextStyle(color: isSelected ? Colors.white : AppColors.grayText, fontSize: 12)),
                              selected: isSelected,
                              onSelected: (val) {
                                setState(() {
                                  _roleFilter = role;
                                });
                              },
                              selectedColor: AppColors.neonPurple,
                              backgroundColor: const Color(0xFF1E1E22),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              // Lista de Usuarios
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.neonPurple))
                    : filteredUsers.isEmpty
                        ? const Center(child: Text('No hay usuarios en este rol.', style: TextStyle(color: AppColors.grayText)))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filteredUsers.length,
                            itemBuilder: (context, index) {
                              final u = filteredUsers[index];
                              return FadeInUp(
                                delay: Duration(milliseconds: index * 40),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: GlassCard(
                                    padding: const EdgeInsets.all(12),
                                    borderColor: u.activo ? Colors.white10 : Colors.redAccent.withOpacity(0.3),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundImage: getProfileImageProvider(u.fotoPerfil),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('${u.nombre} ${u.apellido}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                              const SizedBox(height: 4),
                                              Text('${u.rol} • ${u.email}', style: const TextStyle(color: AppColors.grayText, fontSize: 10)),
                                            ],
                                          ),
                                        ),
                                        // Toggle Activo
                                        IconButton(
                                          icon: Icon(
                                            u.activo ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                            color: u.activo ? Colors.green : Colors.redAccent,
                                            size: 22,
                                          ),
                                          onPressed: () async {
                                            final updated = u.copyWith(activo: !u.activo);
                                            await DBService.instance.saveUser(updated);
                                            await _loadUsers();
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.white30, size: 20),
                                          onPressed: () async {
                                            await DBService.instance.deleteUser(u.uid);
                                            await _loadUsers();
                                          },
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
