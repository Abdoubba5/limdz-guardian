import 'package:flutter/material.dart';

/// LIM DZ Guardian — Brand Color System
abstract class AppColors {
  // ─── Primary Palette ────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF00C16A);
  static const Color primaryDark = Color(0xFF009952);
  static const Color primaryLight = Color(0xFF33CC80);
  static const Color primaryGlow = Color(0x4000C16A);

  // ─── Secondary ──────────────────────────────────────────────────────────────
  static const Color secondary = Color(0xFF0B1D16);
  static const Color secondaryLight = Color(0xFF122B21);

  // ─── Accent / Danger ────────────────────────────────────────────────────────
  static const Color accent = Color(0xFFFF2B55);
  static const Color accentGlow = Color(0x40FF2B55);
  static const Color danger = Color(0xFFFF1744);
  static const Color dangerDark = Color(0xFFCC1238);
  static const Color dangerGlow = Color(0x40FF1744);

  // ─── Semantic ───────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFB300);
  static const Color info = Color(0xFF29B6F6);

  // ─── Background Layers ──────────────────────────────────────────────────────
  static const Color bgDeep = Color(0xFF060D0A);
  static const Color bgBase = Color(0xFF080F0B);
  static const Color bgCard = Color(0xFF0D1F17);
  static const Color bgCardAlt = Color(0xFF111A14);
  static const Color bgGlass = Color(0x1A00C16A);
  static const Color bgOverlay = Color(0x80000000);

  // ─── Surface / Glass ────────────────────────────────────────────────────────
  static const Color surfaceLight = Color(0xFF162A1F);
  static const Color surfaceMedium = Color(0xFF1A3227);
  static const Color glassBorder = Color(0x2600C16A);
  static const Color glassBorderAccent = Color(0x26FF2B55);

  // ─── Text ───────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF0FFF6);
  static const Color textSecondary = Color(0xFFB0C4BA);
  static const Color textMuted = Color(0xFF6B8C7A);
  static const Color textDisabled = Color(0xFF3D5248);
  static const Color textOnPrimary = Color(0xFF000000);
  static const Color textOnDanger = Color(0xFFFFFFFF);

  // ─── Dividers & Borders ─────────────────────────────────────────────────────
  static const Color divider = Color(0xFF1A3227);
  static const Color border = Color(0xFF1E3D2D);
  static const Color borderFocus = Color(0xFF00C16A);

  // ─── SOS Specific ───────────────────────────────────────────────────────────
  static const Color sosPrimary = Color(0xFFFF1744);
  static const Color sosSecondary = Color(0xFFFF4569);
  static const Color sosTertiary = Color(0xFFFF6B85);
  static const Color sosGlow = Color(0x60FF1744);
  static const Color sosPulse = Color(0x20FF1744);

  // ─── Shadow Colors ──────────────────────────────────────────────────────────
  static const Color shadowGreen = Color(0x3300C16A);
  static const Color shadowRed = Color(0x33FF1744);
  static const Color shadowDeep = Color(0x80000000);

  // ─── Gradients ──────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00C16A), Color(0xFF009952)],
  );

  static const LinearGradient dangerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF2B55), Color(0xFFFF1744)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF080F0B), Color(0xFF060D0A)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D1F17), Color(0xFF111A14)],
  );

  static const RadialGradient sosRadialGradient = RadialGradient(
    colors: [Color(0xFFFF1744), Color(0xFFCC1238), Color(0xFF8B0D26)],
    stops: [0.0, 0.6, 1.0],
  );
}
