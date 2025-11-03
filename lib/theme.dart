import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LightModeColors {
  static const accent = Color(0xFF7C6BA3);
  static const onAccent = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceCard = Color(0xFFF8FAFC);
  static const border = Color(0xFFE8EDF2);
  static const onSurface = Color(0xFF1A1A1A);
  static const onSurfaceSecondary = Color(0xFF6B7280);
  static const userBubble = Color(0xFF7C6BA3);
  static const botBubble = Color(0xFFF8FAFC);
  static const danger = Color(0xFFE53935);
  static const onDanger = Color(0xFFFFFFFF);
}

class DarkModeColors {
  static const accent = Color(0xFF9B8AC4);
  static const onAccent = Color(0xFF1A1A1A);
  static const surface = Color(0xFF0F1419);
  static const surfaceCard = Color(0xFF1A1F26);
  static const border = Color(0xFF2A3340);
  static const onSurface = Color(0xFFE5E7EB);
  static const onSurfaceSecondary = Color(0xFF9CA3AF);
  static const userBubble = Color(0xFF9B8AC4);
  static const botBubble = Color(0xFF1A1F26);
  static const danger = Color(0xFFEF4444);
  static const onDanger = Color(0xFFFFFFFF);
}

class FontSizes {
  static const double displayLarge = 57.0;
  static const double displayMedium = 45.0;
  static const double displaySmall = 36.0;
  static const double headlineLarge = 32.0;
  static const double headlineMedium = 24.0;
  static const double headlineSmall = 22.0;
  static const double titleLarge = 22.0;
  static const double titleMedium = 18.0;
  static const double titleSmall = 16.0;
  static const double labelLarge = 16.0;
  static const double labelMedium = 14.0;
  static const double labelSmall = 12.0;
  static const double bodyLarge = 16.0;
  static const double bodyMedium = 14.0;
  static const double bodySmall = 12.0;
}

ThemeData get lightTheme => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.light(
    primary: LightModeColors.accent,
    onPrimary: LightModeColors.onAccent,
    surface: LightModeColors.surface,
    onSurface: LightModeColors.onSurface,
  ),
  brightness: Brightness.light,
  scaffoldBackgroundColor: LightModeColors.surface,
  appBarTheme: AppBarTheme(
    backgroundColor: LightModeColors.surface,
    foregroundColor: LightModeColors.onSurface,
    elevation: 0,
    centerTitle: true,
  ),
  iconTheme: IconThemeData(color: LightModeColors.onSurface),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: LightModeColors.surface,
    indicatorColor: LightModeColors.accent.withValues(alpha: 0.12),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    elevation: 0,
    iconTheme: MaterialStateProperty.resolveWith((states) {
      final selected = states.contains(MaterialState.selected);
      return IconThemeData(color: selected ? LightModeColors.accent : LightModeColors.onSurfaceSecondary);
    }),
    labelTextStyle: MaterialStateProperty.resolveWith((states) {
      final selected = states.contains(MaterialState.selected);
      return GoogleFonts.inter(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected ? LightModeColors.accent : LightModeColors.onSurfaceSecondary,
      );
    }),
  ),
  cardTheme: CardThemeData(
    color: LightModeColors.surfaceCard,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: LightModeColors.border, width: 1)),
    margin: EdgeInsets.zero,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: LightModeColors.surfaceCard,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: LightModeColors.border, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: LightModeColors.border, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: LightModeColors.accent, width: 1.5),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: LightModeColors.accent,
      foregroundColor: LightModeColors.onAccent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    ),
  ),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(foregroundColor: LightModeColors.accent),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: LightModeColors.surfaceCard,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  chipTheme: ChipThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: LightModeColors.border)),
    backgroundColor: LightModeColors.surfaceCard,
    selectedColor: LightModeColors.accent.withValues(alpha: 0.2),
    labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  ),
  checkboxTheme: CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    fillColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) return LightModeColors.accent;
      return LightModeColors.border;
    }),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: LightModeColors.onSurface.withValues(alpha: 0.9),
    contentTextStyle: GoogleFonts.inter(color: LightModeColors.surface, fontSize: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),
  textTheme: TextTheme(
    displayLarge: GoogleFonts.inter(
      fontSize: FontSizes.displayLarge,
      fontWeight: FontWeight.normal,
    ),
    displayMedium: GoogleFonts.inter(
      fontSize: FontSizes.displayMedium,
      fontWeight: FontWeight.normal,
    ),
    displaySmall: GoogleFonts.inter(
      fontSize: FontSizes.displaySmall,
      fontWeight: FontWeight.w600,
    ),
    headlineLarge: GoogleFonts.inter(
      fontSize: FontSizes.headlineLarge,
      fontWeight: FontWeight.normal,
    ),
    headlineMedium: GoogleFonts.inter(
      fontSize: FontSizes.headlineMedium,
      fontWeight: FontWeight.w500,
    ),
    headlineSmall: GoogleFonts.inter(
      fontSize: FontSizes.headlineSmall,
      fontWeight: FontWeight.bold,
    ),
    titleLarge: GoogleFonts.inter(
      fontSize: FontSizes.titleLarge,
      fontWeight: FontWeight.w500,
    ),
    titleMedium: GoogleFonts.inter(
      fontSize: FontSizes.titleMedium,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: GoogleFonts.inter(
      fontSize: FontSizes.titleSmall,
      fontWeight: FontWeight.w500,
    ),
    labelLarge: GoogleFonts.inter(
      fontSize: FontSizes.labelLarge,
      fontWeight: FontWeight.w500,
    ),
    labelMedium: GoogleFonts.inter(
      fontSize: FontSizes.labelMedium,
      fontWeight: FontWeight.w500,
    ),
    labelSmall: GoogleFonts.inter(
      fontSize: FontSizes.labelSmall,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: GoogleFonts.inter(
      fontSize: FontSizes.bodyLarge,
      fontWeight: FontWeight.normal,
    ),
    bodyMedium: GoogleFonts.inter(
      fontSize: FontSizes.bodyMedium,
      fontWeight: FontWeight.normal,
    ),
    bodySmall: GoogleFonts.inter(
      fontSize: FontSizes.bodySmall,
      fontWeight: FontWeight.normal,
    ),
  ),
);

ThemeData get darkTheme => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.dark(
    primary: DarkModeColors.accent,
    onPrimary: DarkModeColors.onAccent,
    surface: DarkModeColors.surface,
    onSurface: DarkModeColors.onSurface,
  ),
  brightness: Brightness.dark,
  scaffoldBackgroundColor: DarkModeColors.surface,
  appBarTheme: AppBarTheme(
    backgroundColor: DarkModeColors.surface,
    foregroundColor: DarkModeColors.onSurface,
    elevation: 0,
    centerTitle: true,
  ),
  iconTheme: IconThemeData(color: DarkModeColors.onSurface),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: DarkModeColors.surface,
    indicatorColor: DarkModeColors.accent.withValues(alpha: 0.12),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    elevation: 0,
    iconTheme: MaterialStateProperty.resolveWith((states) {
      final selected = states.contains(MaterialState.selected);
      return IconThemeData(color: selected ? DarkModeColors.accent : DarkModeColors.onSurfaceSecondary);
    }),
    labelTextStyle: MaterialStateProperty.resolveWith((states) {
      final selected = states.contains(MaterialState.selected);
      return GoogleFonts.inter(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected ? DarkModeColors.accent : DarkModeColors.onSurfaceSecondary,
      );
    }),
  ),
  cardTheme: CardThemeData(
    color: DarkModeColors.surfaceCard,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: DarkModeColors.border, width: 1)),
    margin: EdgeInsets.zero,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: DarkModeColors.surfaceCard,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: DarkModeColors.border, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: DarkModeColors.border, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: DarkModeColors.accent, width: 1.5),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: DarkModeColors.accent,
      foregroundColor: DarkModeColors.onAccent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    ),
  ),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(foregroundColor: DarkModeColors.accent),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: DarkModeColors.surfaceCard,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  chipTheme: ChipThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: DarkModeColors.border)),
    backgroundColor: DarkModeColors.surfaceCard,
    selectedColor: DarkModeColors.accent.withValues(alpha: 0.2),
    labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  ),
  checkboxTheme: CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    fillColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) return DarkModeColors.accent;
      return DarkModeColors.border;
    }),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: DarkModeColors.onSurface.withValues(alpha: 0.9),
    contentTextStyle: GoogleFonts.inter(color: DarkModeColors.surface, fontSize: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),
  textTheme: TextTheme(
    displayLarge: GoogleFonts.inter(
      fontSize: FontSizes.displayLarge,
      fontWeight: FontWeight.normal,
    ),
    displayMedium: GoogleFonts.inter(
      fontSize: FontSizes.displayMedium,
      fontWeight: FontWeight.normal,
    ),
    displaySmall: GoogleFonts.inter(
      fontSize: FontSizes.displaySmall,
      fontWeight: FontWeight.w600,
    ),
    headlineLarge: GoogleFonts.inter(
      fontSize: FontSizes.headlineLarge,
      fontWeight: FontWeight.normal,
    ),
    headlineMedium: GoogleFonts.inter(
      fontSize: FontSizes.headlineMedium,
      fontWeight: FontWeight.w500,
    ),
    headlineSmall: GoogleFonts.inter(
      fontSize: FontSizes.headlineSmall,
      fontWeight: FontWeight.bold,
    ),
    titleLarge: GoogleFonts.inter(
      fontSize: FontSizes.titleLarge,
      fontWeight: FontWeight.w500,
    ),
    titleMedium: GoogleFonts.inter(
      fontSize: FontSizes.titleMedium,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: GoogleFonts.inter(
      fontSize: FontSizes.titleSmall,
      fontWeight: FontWeight.w500,
    ),
    labelLarge: GoogleFonts.inter(
      fontSize: FontSizes.labelLarge,
      fontWeight: FontWeight.w500,
    ),
    labelMedium: GoogleFonts.inter(
      fontSize: FontSizes.labelMedium,
      fontWeight: FontWeight.w500,
    ),
    labelSmall: GoogleFonts.inter(
      fontSize: FontSizes.labelSmall,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: GoogleFonts.inter(
      fontSize: FontSizes.bodyLarge,
      fontWeight: FontWeight.normal,
    ),
    bodyMedium: GoogleFonts.inter(
      fontSize: FontSizes.bodyMedium,
      fontWeight: FontWeight.normal,
    ),
    bodySmall: GoogleFonts.inter(
      fontSize: FontSizes.bodySmall,
      fontWeight: FontWeight.normal,
    ),
  ),
);
