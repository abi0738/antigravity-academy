import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme.dart';
import 'core/config.dart';
import 'routes/app_routes.dart';
import 'providers/auth_provider.dart';
import 'providers/course_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/ui_provider.dart';
import 'providers/admin_provider.dart'; // ✅ IMPORTAR AdminProvider
import 'services/auth_service.dart';
import 'services/db_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicialización Segura e Híbrida de Firebase
  try {
    // Si la plataforma soporta e inicializamos Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppConfig.firebaseInitialized = true;
    
    // Inicializar servicios que dependen de Firebase
    AuthService.instance.initialize();
    await DBService.instance.initialize();
    
    debugPrint('DanceAshley: ¡Firebase inicializado correctamente! Iniciando en modo Nube ☁️');
  } catch (e) {
    AppConfig.firebaseInitialized = false;
    
    // Inicializar servicios en modo local
    AuthService.instance.initialize();
    await DBService.instance.initialize();
    
    debugPrint('DanceAshley: Advertencia: Firebase no configurado. Utilizando Modo Mock Local Persistente ⚡');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
        ChangeNotifierProvider(create: (_) => UIProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()), // ✅ AGREGAR AdminProvider
      ],
      child: const DanceAshleyApp(),
    ),
  );
}

class DanceAshleyApp extends StatelessWidget {
  const DanceAshleyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DanceAshley',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}