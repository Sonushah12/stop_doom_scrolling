import 'package:flutter/material.dart';

abstract final class BloomColors {
  static const night = Color(0xFF17142F),
      surface = Color(0xFF25213E),
      raised = Color(0xFF302A4B);
  static const mint = Color(0xFF8AE6BD),
      lavender = Color(0xFFC3B5FA),
      cream = Color(0xFFFFF8EE);
  static const muted = Color(0xFFBBB4CE), coral = Color(0xFFFF9DAB);
}

abstract final class AppTheme {
  static ThemeData build({bool light = false}) {
    final scheme = light
        ? const ColorScheme.light(
            primary: Color(0xFF226E51),
            onPrimary: Colors.white,
            primaryContainer: Color(0xFFD5F4E4),
            onPrimaryContainer: Color(0xFF174A36),
            secondary: Color(0xFF695298),
            secondaryContainer: Color(0xFFECE3FF),
            onSecondaryContainer: Color(0xFF443368),
            surface: Color(0xFFF7F5F0),
            onSurface: Color(0xFF25213E),
            surfaceContainer: Colors.white,
            onSurfaceVariant: Color(0xFF635C73),
            outline: Color(0xFFBEB7CC),
          )
        : const ColorScheme.dark(
            primary: BloomColors.mint,
            onPrimary: BloomColors.night,
            primaryContainer: BloomColors.raised,
            onPrimaryContainer: BloomColors.mint,
            secondary: BloomColors.lavender,
            secondaryContainer: BloomColors.raised,
            onSecondaryContainer: BloomColors.lavender,
            surface: BloomColors.night,
            onSurface: BloomColors.cream,
            surfaceContainer: BloomColors.surface,
            onSurfaceVariant: BloomColors.muted,
            outline: Color(0xFF696078),
            error: BloomColors.coral,
          );
    return ThemeData(
      useMaterial3: true,
      splashFactory: InkRipple.splashFactory,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'Nunito',
      visualDensity: VisualDensity.standard,
      textTheme: TextTheme(
        displaySmall: TextStyle(
          fontSize: 38,
          fontWeight: FontWeight.w800,
          height: 1.15,
          color: scheme.onSurface,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          height: 1.2,
          color: scheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 1.5,
          color: scheme.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.5,
          color: scheme.onSurfaceVariant,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 56),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outline),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: .15),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: .15),
        selectedIconTheme: IconThemeData(color: scheme.primary),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
