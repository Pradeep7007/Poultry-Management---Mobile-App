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

  static ThemeData get lightTheme {
    final colorScheme = const ColorScheme.light(
      primary: Color(0xFF2E7D32),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFE8F5E9),
      onPrimaryContainer: Color(0xFF1B5E20),
      secondary: Color(0xFFF9A825),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFFF8E1),
      onSecondaryContainer: Color(0xFFF9A825), // Or a darker amber
      error: Color(0xFFC62828),
      onError: Color(0xFFFFFFFF),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF1B1F1C),
      onSurfaceVariant: Color(0xFF4B5563),
    );

    return _buildTheme(
      colorScheme,
      lightAppColors,
      const Color(0xFFF7F9F6), // Scaffold background
      const Color(0xFFD9E0DA), // Border color
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = const ColorScheme.dark(
      primary: Color(0xFF66BB6A),
      onPrimary: Color(0xFF101512),
      primaryContainer: Color(0xFF18351F),
      onPrimaryContainer: Color(0xFF66BB6A),
      secondary: Color(0xFFFFD54F),
      onSecondary: Color(0xFF101512),
      secondaryContainer: Color(0xFF3A3016),
      onSecondaryContainer: Color(0xFFFFD54F),
      error: Color(0xFFEF5350),
      onError: Color(0xFF101512),
      surface: Color(0xFF18201B),
      onSurface: Color(0xFFF1F5F2),
      onSurfaceVariant: Color(0xFFC5CEC7),
    );

    return _buildTheme(
      colorScheme,
      darkAppColors,
      const Color(0xFF101512), // Scaffold background
      const Color(0xFF354038), // Border color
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
