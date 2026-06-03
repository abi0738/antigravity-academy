import 'package:flutter/foundation.dart';

class AppConfig {
  /// Determina si Firebase fue inicializado con éxito.
  static bool firebaseInitialized = false;

  /// Bandera para forzar el modo de prueba (Mock Mode) incluso si Firebase funciona.
  static bool forceMockMode = false;

  /// Getter para determinar el modo de operación actual.
  /// Si Firebase no se inicializa, retorna true (modo local).
  static bool get useMockMode {
    return false;
  }

  /// Informa el estado actual en consola
  static void logStatus() {
    debugPrint('=========================================');
    debugPrint('🎵 DANCEASHLEY ENGINE STATUS:');
    debugPrint('🔥 Firebase Inicializado: $firebaseInitialized');
    debugPrint('💾 Modo Local (Mock) Activo: $useMockMode');
    debugPrint('=========================================');
  }
}
