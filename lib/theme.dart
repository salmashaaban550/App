import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF0D0B16);
  static const card = Color(0xFF17141F);
  static const surface = Color(0xFF16141F);
  static const border = Color(0xFF2A2540);
  static const navBorder = Color(0xFF2E2A45);
  static const primary = Color(0xFF7C3AED);
  static const primaryLight = Color(0xFFA78BFA);
  static const muted = Color(0xFF8B86A3);
  static const textSecondary = Color(0xFFA5A1BB);
  static const insightBg = Color(0xFF1E192F);
  static const outcomeBg = Color(0xFF241F36);
  static const track = Color(0xFFD6D1F0);
}

class AppRadius {
  static const card = 18.0;
  static const sheet = 24.0;
  static const pill = 999.0;
}

class AppText {
  static TextStyle inter(double size, FontWeight w,
      {Color color = Colors.white, bool italic = false, double h = 1.2}) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: w,
        color: color,
        height: h,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      );
}

ThemeData buildTheme() => ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.bg,
  useMaterial3: true,
);
