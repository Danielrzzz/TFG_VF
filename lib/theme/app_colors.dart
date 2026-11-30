import 'package:flutter/material.dart';

/// Colores de la app (paleta origami / papel).
class AppColors {
  // Colores del tema claro.
  static const primary = Color(0xFF2E8B7D);
  static const primaryStrong = Color(0xFF246F65);
  static const secondary = Color(0xFFFF7B61);
  static const secondaryStrong = Color(0xFFB3432C);
  /// Rojo del círculo del logo (fondo de bienvenida / icono).
  static const logoRed = Color(0xFFE05444);
  static const accent = Color(0xFFF4B942);
  static const accentStrong = Color(0xFF856000);
  static const background = Color(0xFFF7F4ED);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF6B7280);

  // Colores equivalentes para el tema oscuro.
  static const darkBackground = Color(0xFF151D1C);
  static const darkSurface = Color(0xFF202B29);
  static const darkSurfaceRaised = Color(0xFF293634);
  static const darkTextPrimary = Color(0xFFF4F4EF);
  static const darkTextSecondary = Color(0xFFC0C8C5);
  static const darkPrimary = Color(0xFF74C8B8);
  static const darkPrimaryStrong = Color(0xFF1B5B52);
  static const darkSecondary = Color(0xFFFF9A83);
  static const darkAccent = Color(0xFFFFD071);

  static const success = Color(0xFF27745E);
  static const border = Color(0xFFE5E1D8);
  static const darkBorder = Color(0xFF3B4946);
}

/// Medidas de separación reutilizadas para mantener una interfaz uniforme.
class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

/// Radios de borde reutilizados por tarjetas, paneles y controles.
class AppRadii {
  static const card = 16.0;
  static const panel = 16.0;
  static const control = 12.0;
}

/// Duraciones cortas por si hace falta alguna animación de Material.
class AppMotion {
  static const standard = Duration(milliseconds: 200);
}
