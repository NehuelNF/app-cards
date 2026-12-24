import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Sistema tipográfico y de tema oficial de Entre Dos.
/// - Plus Jakarta Sans: títulos, navegación y botones.
/// - Nunito Sans: descripciones y metadatos.
/// - Fraunces Semibold: preguntas principales y marca.
class AppTheme {
  const AppTheme._();

  static const double buttonHeight = 56;
  static const double buttonRadius = 20;
  static const double cardRadius = 28;
  static const double minTouchTarget = 48;

  static TextStyle questionStyle({bool tableMode = false}) {
    return GoogleFonts.fraunces(
      fontSize: tableMode ? 33 : 29,
      fontWeight: FontWeight.w600,
      color: AppColors.ivory,
      height: 1.32,
      letterSpacing: -0.2,
    );
  }

  static TextStyle brandWordmarkStyle({double fontSize = 36}) {
    return GoogleFonts.fraunces(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: AppColors.ivory,
      letterSpacing: -0.5,
      height: 1.1,
    );
  }

  static ThemeData get dark {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.bondPink,
        onPrimary: AppColors.plumNight,
        secondary: AppColors.lavender,
        onSecondary: AppColors.plumNight,
        tertiary: AppColors.premiumGold,
        onTertiary: AppColors.plumNight,
        surface: AppColors.secondarySurface,
        onSurface: AppColors.ivory,
      ),
      scaffoldBackgroundColor: AppColors.plumNight,
    );

    final bodyTextTheme = GoogleFonts.nunitoSansTextTheme(base.textTheme).apply(
      bodyColor: AppColors.ivory,
      displayColor: AppColors.ivory,
    );

    return base.copyWith(
      textTheme: bodyTextTheme.copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: AppColors.ivory,
          height: 1.15,
          letterSpacing: -0.4,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: AppColors.ivory,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        headlineSmall: GoogleFonts.plusJakartaSans(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.ivory,
          height: 1.25,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.ivory,
          height: 1.25,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.ivory,
          height: 1.3,
        ),
        bodyLarge: GoogleFonts.nunitoSans(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.ivory,
          height: 1.45,
        ),
        bodyMedium: GoogleFonts.nunitoSans(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.secondaryText,
          height: 1.4,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.plumNight,
          letterSpacing: 0.1,
        ),
        labelMedium: GoogleFonts.nunitoSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.ivory,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.ivory,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.subtleOutline,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.secondarySurface,
        contentTextStyle: GoogleFonts.nunitoSans(
          color: AppColors.ivory,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: AppColors.bondPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.subtleOutline),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.plumNight;
          }
          return AppColors.secondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.bondPink;
          }
          return AppColors.plumNight;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.bondPink;
          }
          return AppColors.subtleOutline;
        }),
      ),
    );
  }
}
