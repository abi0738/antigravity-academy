import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:danceashley/main.dart';
import 'package:danceashley/providers/auth_provider.dart';
import 'package:danceashley/providers/course_provider.dart';
import 'package:danceashley/providers/progress_provider.dart';
import 'package:danceashley/providers/ui_provider.dart';

void main() {
  testWidgets('DanceAshleyApp Smoke Test', (WidgetTester tester) async {
    // Construir la aplicación principal
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => CourseProvider()),
          ChangeNotifierProvider(create: (_) => ProgressProvider()),
          ChangeNotifierProvider(create: (_) => UIProvider()),
        ],
        child: const DanceAshleyApp(),
      ),
    );

    // Verificar que se construye sin colapsar
    expect(find.byType(DanceAshleyApp), findsOneWidget);
  });
}
