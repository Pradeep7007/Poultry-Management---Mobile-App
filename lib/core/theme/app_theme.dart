import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  // Spacing system
  static const double spacingXs = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXl = 32.0;

  // Border radius
  static const double borderRadiusS = 8.0;
  static const double borderRadiusM = 12.0;
  static const double borderRadiusL = 16.0;

  static TextStyle statLabelStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium!.copyWith(
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.primary, // Distinct color for labels
      fontSize: 15.0,
      letterSpacing: 0.3,
    );
  }

  static TextStyle statValueStyle(BuildContext context) {
    return Theme.of(context).textTheme.headlineSmall!.copyWith(
      fontWeight: FontWeight.w900,
      color: Theme.of(context).colorScheme.onSurface, // High contrast for values
      fontSize: 26.0,
      height: 1.2,
    );
  }

  static ThemeData get lightTheme {
    final colorScheme = const ColorScheme.light(
      primary: Color(0xFF4F46E5), // Indigo 600
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFE0E7FF), // Indigo 100
      onPrimaryContainer: Color(0xFF312E81), // Indigo 900
      secondary: Color(0xFFF97316), // Orange 500
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFFEDD5), // Orange 100
      onSecondaryContainer: Color(0xFF9A3412), // Orange 800
      error: Color(0xFFEF4444),
      onError: Color(0xFFFFFFFF),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF0F172A), // Slate 900
      onSurfaceVariant: Color(0xFF475569), // Slate 600
    );

    return _buildTheme(
      colorScheme,
      lightAppColors,
      const Color(0xFFF8FAFC), // Slate 50 scaffold background
      const Color(0xFFE2E8F0), // Slate 200 border color
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = const ColorScheme.dark(
      primary: Color(0xFF818CF8), // Indigo 400
      onPrimary: Color(0xFF0F172A),
      primaryContainer: Color(0xFF3730A3), // Indigo 800
      onPrimaryContainer: Color(0xFFE0E7FF),
      secondary: Color(0xFFFB923C), // Orange 400
      onSecondary: Color(0xFF0F172A),
      secondaryContainer: Color(0xFF9A3412), // Orange 800
      onSecondaryContainer: Color(0xFFFFEDD5),
      error: Color(0xFFF87171),
      onError: Color(0xFF0F172A),
      surface: Color(0xFF1E293B), // Slate 800
      onSurface: Color(0xFFF8FAFC), // Slate 50
      onSurfaceVariant: Color(0xFF94A3B8), // Slate 400
    );

    return _buildTheme(
      colorScheme,
      darkAppColors,
      const Color(0xFF0F172A), // Slate 900 scaffold background
      const Color(0xFF334155), // Slate 700 border color
    );
  }

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    AppColorsExtension customColors,
    Color scaffoldBackgroundColor,
    Color outlineColor,
  ) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      extensions: [customColors],
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: scaffoldBackgroundColor,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusM),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: spacingL, vertical: spacingM),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadiusS),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary),
          padding: const EdgeInsets.symmetric(horizontal: spacingL, vertical: spacingM),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadiusS),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadiusS),
          borderSide: BorderSide(color: outlineColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadiusS),
          borderSide: BorderSide(color: outlineColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadiusS),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        filled: true,
        fillColor: customColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: spacingM, vertical: spacingM),
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        hintStyle: TextStyle(color: customColors.mutedText),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusL),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusS),
        ),
        backgroundColor: colorScheme.onSurface,
        contentTextStyle: TextStyle(color: colorScheme.surface),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(borderRadiusL)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: outlineColor,
        thickness: 1,
      ),
    );
  }
}
