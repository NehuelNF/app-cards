import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static TextStyle display(
    double size, {
    Color color = AppColors.ivory,
    bool italic = false,
  }) => TextStyle(
    fontFamily: 'Fraunces',
    fontSize: size,
    fontWeight: FontWeight.w500,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    color: color,
    height: 1.09,
    letterSpacing: -size * .035,
  );

  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: AppColors.rose,
      onPrimary: AppColors.night,
      secondary: AppColors.lavender,
      tertiary: AppColors.gold,
      surface: AppColors.surface,
      onSurface: AppColors.ivory,
      onSurfaceVariant: AppColors.muted,
      outlineVariant: AppColors.line,
    );
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'DM Sans',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.night,
    );
    final text = base.textTheme.apply(
      bodyColor: AppColors.ivory,
      displayColor: AppColors.ivory,
    );
    return base.copyWith(
      textTheme: text.copyWith(
        headlineLarge: display(36),
        headlineMedium: display(30),
        headlineSmall: display(25),
        titleLarge: text.titleLarge!.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -.6,
        ),
        titleMedium: text.titleMedium!.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -.3,
        ),
        bodyLarge: text.bodyLarge!.copyWith(height: 1.4, letterSpacing: 0),
        bodyMedium: text.bodyMedium!.copyWith(
          color: AppColors.muted,
          height: 1.45,
          letterSpacing: 0,
        ),
        labelLarge: text.labelLarge!.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -.15,
        ),
        labelMedium: text.labelMedium!.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: AppColors.line),
        ),
        titleTextStyle: display(24),
        contentTextStyle: text.bodyLarge!.copyWith(color: AppColors.muted),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.raised,
        contentTextStyle: text.bodyMedium,
        actionTextColor: AppColors.rose,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.rose
              : AppColors.raised,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.night
              : AppColors.muted,
        ),
      ),
    );
  }
}
