import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppAccent {
  teal('تیل علمی', 'Science Teal', Color(0xFF0EA5A4), Color(0xFF2563EB)),
  ocean('آبی اقیانوس', 'Ocean Blue', Color(0xFF2563EB), Color(0xFF06B6D4)),
  violet('بنفش کیهانی', 'Cosmic Violet', Color(0xFF7C3AED), Color(0xFFEC4899)),
  emerald('سبز زیست‌شناسی', 'Bio Emerald', Color(0xFF059669), Color(0xFF0EA5A4)),
  amber('کهربایی انرژی', 'Energy Amber', Color(0xFFD97706), Color(0xFFEF4444));

  const AppAccent(this.labelFa, this.labelEn, this.primary, this.secondary);
  final String labelFa;
  final String labelEn;
  final Color primary;
  final Color secondary;
}

class AppTheme {
  AppTheme._();

  static ThemeData buildTheme({
    required Brightness brightness,
    required AppAccent accent,
    required bool isPersian,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: accent.primary,
      secondary: accent.secondary,
      brightness: brightness,
      surface: isDark ? const Color(0xFF0F172A) : const Color(0xFFF4F8FB),
    );

    final baseTextTheme = isDark
        ? ThemeData.dark(useMaterial3: true).textTheme
        : ThemeData.light(useMaterial3: true).textTheme;

    final textTheme = isPersian
        ? GoogleFonts.vazirmatnTextTheme(baseTextTheme)
        : GoogleFonts.plusJakartaSansTextTheme(baseTextTheme);

    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFF0F172A).withValues(alpha: 0.07);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF0B1120) : const Color(0xFFF2F6FA),
      textTheme: textTheme.apply(
        bodyColor: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF0F172A),
        displayColor: isDark ? Colors.white : const Color(0xFF0F172A),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: borderColor),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: accent.primary, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: accent.primary.withValues(alpha: 0.4)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: borderColor),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: cardBg.withValues(alpha: 0.96),
        indicatorColor: accent.primary.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected
                ? accent.primary
                : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? accent.primary
                : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
