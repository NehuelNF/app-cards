import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Base del sistema de diseño cartoon, animado y romántico.
/// Se ampliará con componentes y estilos detallados en Fase 1.
class AppTheme {
  const AppTheme._();

  static const Color primaryCoral = Color(0xFFFF5C8A);
  static const Color primaryCoralDark = Color(0xFFD93B6B);
  static const Color backgroundCream = Color(0xFFFFF8F5);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color inkDark = Color(0xFF2D1E2F);
  static const Color inkMuted = Color(0xFF6E5A70);

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryCoral,
        primary: primaryCoral,
        surface: surfaceWhite,
      ),
      scaffoldBackgroundColor: backgroundCream,
    );

    final bodyTextTheme = GoogleFonts.nunitoTextTheme(base.textTheme).apply(
      bodyColor: inkDark,
      displayColor: inkDark,
    );

    return base.copyWith(
      textTheme: bodyTextTheme.copyWith(
        displayLarge: GoogleFonts.fredoka(
          fontWeight: FontWeight.w600,
          color: inkDark,
        ),
        headlineMedium: GoogleFonts.fredoka(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: inkDark,
        ),
        titleLarge: GoogleFonts.fredoka(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: inkDark,
        ),
      ),
    );
  }
}
