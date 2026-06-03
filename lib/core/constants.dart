import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class AppColors {
  static const Color darkBg = Color(0xDFF0D0D0D); // Negro Oscuro principal (0x0D0D0D)
  static const Color cardBg = Color(0x1F7B2FF7); // Fondo de tarjeta semi-transparente
  static const Color neonPurple = Color(0xFF7B2FF7); // Morado Neón
  static const Color vibrantPink = Color(0xFFF107A3); // Rosa Vibrante
  static const Color electricBlue = Color(0xFF00C2FF); // Azul Eléctrico
  static const Color softWhite = Color(0xFFF5F5F5); // Blanco Suave
  static const Color grayText = Color(0xFF9E9E9E); // Gris para subtítulos

  // Gradientes Premium
  static const Gradient primaryGradient = LinearGradient(
    colors: [neonPurple, vibrantPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient bluePurpleGradient = LinearGradient(
    colors: [electricBlue, neonPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient darkGradient = LinearGradient(
    colors: [Color(0xFF0A0A0A), Color(0xFF141414)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppAssets {
  // Animación por defecto
  static const String loadingLottie = 'assets/lottie/loading.json';
  static const String dancingLottie = 'assets/lottie/dancing.json';
  
  // URLs de imágenes premium para baile en internet (usadas si no hay locales cargadas)
  static const String placeholderUser = 'https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?w=500&auto=format&fit=crop&q=60';
  static const String salsaCover = 'https://images.unsplash.com/photo-1504609773096-104ff2c73ba4?w=800&auto=format&fit=crop&q=60';
  static const String hiphopCover = 'https://images.unsplash.com/photo-1535525137872-a11018902787?w=800&auto=format&fit=crop&q=60';
  static const String bachataCover = 'https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=800&auto=format&fit=crop&q=60';
  static const String reggaetonCover = 'https://images.unsplash.com/photo-1547153760-18fc86324498?w=800&auto=format&fit=crop&q=60';
  
  static const Map<String, String> categoryCovers = {
    'Salsa': salsaCover,
    'Bachata': bachataCover,
    'Hip Hop': hiphopCover,
    'Reggaetón': reggaetonCover,
  };
}

class AppConstants {
  static const String appName = 'DanceAshley';
  static const String tagline = 'Aprende. Baila. Brilla.';
}

/// Helper to resolve image provider for user profiles, supporting base64 data URLs, regular URLs, and assets.
ImageProvider getProfileImageProvider(String? fotoPerfil) {
  if (fotoPerfil == null || fotoPerfil.isEmpty) {
    return const NetworkImage(AppAssets.placeholderUser);
  }
  
  if (fotoPerfil.startsWith('data:image/')) {
    try {
      final String base64Str = fotoPerfil.split(',').last;
      final Uint8List bytes = base64.decode(base64Str);
      return MemoryImage(bytes);
    } catch (e) {
      debugPrint('Error decoding base64 image: $e');
    }
  } else if (!fotoPerfil.startsWith('http://') && !fotoPerfil.startsWith('https://') && !fotoPerfil.startsWith('assets/')) {
    try {
      final Uint8List bytes = base64.decode(fotoPerfil);
      return MemoryImage(bytes);
    } catch (e) {
      debugPrint('Error decoding base64 image (raw): $e');
    }
  } else if (fotoPerfil.startsWith('assets/')) {
    return AssetImage(fotoPerfil);
  }
  
  return NetworkImage(fotoPerfil);
}
