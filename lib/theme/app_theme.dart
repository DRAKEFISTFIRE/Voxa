import 'package:flutter/material.dart';

/// AppColors — tokens de color globales de LinguaDark.
///
/// Por qué usar una clase abstracta con constantes static:
/// - No se puede instanciar (abstract)
/// - Acceso limpio: AppColors.amber en vez de AppColors().amber
/// - El compilador los trata como compile-time constants (más eficiente)
///
/// En un proyecto más grande, considera ThemeExtension<T> para integrar
/// esto con el sistema de temas de Flutter (light/dark mode automático).
abstract class AppColors {
  // ── Backgrounds ──────────────────────────────────────────
  static const Color bgPrimary = Color(0xFF0D0D0D);    // Fondo principal
  static const Color bgCard = Color(0xFF1A1A1A);        // Tarjetas
  static const Color bgElevated = Color(0xFF222222);    // Elementos elevados

  // ── Amber (accent principal) ──────────────────────────────
  static const Color amber = Color(0xFFE8A020);
  static const Color amberDim = Color(0xFF3A3010);     // Amber muy oscuro
  static const Color amberGlow = Color(0xFF1F1A0F);    // Amber casi negro

  // ── Texto ─────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF0F0F0);
  static const Color textSecondary = Color(0xFFAAAAAA);
  static const Color textMuted = Color(0xFF666666);

  // ── Bordes ────────────────────────────────────────────────
  static const Color border = Color(0xFF2A2A2A);

  // ── Semánticos ────────────────────────────────────────────
  static const Color error = Color(0xFFE05555);
  static const Color success = Color(0xFF4CAF50);
}