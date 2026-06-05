import 'package:flutter/material.dart';

/// Palette mirrors the Next.js admin portal (slate + indigo/violet accents)
/// so the two surfaces feel like one product.
class AppColors {
  AppColors._();

  // Brand
  static const Color brand        = Color(0xFF6366F1); // indigo-500
  static const Color brandDark    = Color(0xFF4F46E5); // indigo-600
  static const Color violet       = Color(0xFF7C3AED); // violet-600

  // Slate scale
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate50  = Color(0xFFF8FAFC);

  // Semantic
  static const Color success = Color(0xFF10B981); // emerald-500
  static const Color warning = Color(0xFFF59E0B); // amber-500
  static const Color danger  = Color(0xFFEF4444); // red-500
  static const Color info    = Color(0xFF3B82F6); // blue-500

  // Surfaces
  static const Color background = slate50;
  static const Color surface    = Colors.white;
  static const Color border     = slate200;

  // Text
  static const Color textPrimary   = slate900;
  static const Color textSecondary = slate500;
  static const Color textMuted     = slate400;
}
