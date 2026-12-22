import 'package:flutter/material.dart';

/// 🎨 Coaching Sheba — Modern Education design palette (blue brand).
class AppColors {
  // ---- Brand ----
  static const primary = Color(0xFF2563EB);
  static const primaryDeep = Color(0xFF1E3A8A);
  static const secondary = Color(0xFF60A5FA);

  // ---- Surfaces ----
  static const background = Color(0xFFEEF3FB); // soft app background
  static const card = Color(0xFFFFFFFF);
  static const field = Color(0xFFF4F7FE); // input fill

  // ---- Text / lines ----
  static const ink = Color(0xFF0F1B33); // headings
  static const muted = Color(0xFF64748B); // secondary text
  static const line = Color(0xFFE7EEFB); // borders / dividers

  // ---- Category accents (quick-access tiles etc.) ----
  static const teal = Color(0xFF0D9488);
  static const purple = Color(0xFF7C3AED);
  static const green = Color(0xFF16A34A);
  static const orange = Color(0xFFEA7A0C);
  static const pink = Color(0xFFDB2777);

  // ---- Status ----
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFEA7A0C);
  static const danger = Color(0xFFEF4444);

  // ---- Dark mode (kept for the dark theme) ----
  static const primaryDark = Color(0xFF93C5FD);
  static const secondaryDark = Color(0xFF60A5FA);

  // ---- Brand gradient (hero headers, primary buttons) ----
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8), Color(0xFF1E3A8A)],
  );

  static const buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
  );
}
