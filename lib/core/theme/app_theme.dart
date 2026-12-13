import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Modern Dark tokens. `live` is a small status signal, not a general accent.
abstract final class BloomColors {
  static const ground = Color(0xFF050505),
      panel = Color(0xFF0E0E0E),
      hairline = Color(0xFF222222),
      hairline2 = Color(0xFF303030),
      bright = Color(0xFFF2F2F2),
      read = Color(0xFFA6A9AD),
      meta = Color(0xFF8A8D91),
      dim = Color(0xFF96999D),
      live = Color(0xFF3FD6C6),
      inverseInk = Color(0xFF0A0A0A);
}

abstract final class AppTheme {
  static const face = 'Geist', mono = 'GeistMono';
  static const motion = Duration(milliseconds: 120);

  /// Numbers, dates and short labels.
  static TextStyle monoStyle(BuildContext context, {double size = 13}) =>
      TextStyle(
        fontFamily: mono,
        fontSize: size,
        letterSpacing: 0,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );

  static ThemeData build({bool light = false}) {
    // The light variant inverts the same neutral roles.
    final scheme = light
        ? const ColorScheme.light(
            primary: BloomColors.inverseInk,
            onPrimary: BloomColors.bright,
            primaryContainer: Color(0xFFEDEDEB),
            onPrimaryContainer: BloomColors.inverseInk,
            secondary: Color(0xFF4A4D52),
            secondaryContainer: Color(0xFFEDEDEB),
            onSecondaryContainer: BloomColors.inverseInk,
            tertiary: Color(0xFF0C7D73),
            surface: Color(0xFFF7F7F5),
            onSurface: BloomColors.inverseInk,
            surfaceContainer: Colors.white,
            onSurfaceVariant: Color(0xFF4A4D52),
            outline: Color(0xFFD4D4D2),
            outlineVariant: Color(0xFFE4E4E2),
            error: Color(0xFFB3261E),
          )
        : const ColorScheme.dark(
            primary: BloomColors.bright,
            onPrimary: BloomColors.inverseInk,
            primaryContainer: BloomColors.panel,
            onPrimaryContainer: BloomColors.bright,
            secondary: BloomColors.read,
            secondaryContainer: BloomColors.hairline,
            onSecondaryContainer: BloomColors.bright,
            tertiary: BloomColors.live,
            surface: BloomColors.ground,
            onSurface: BloomColors.bright,
            surfaceContainer: BloomColors.panel,
            onSurfaceVariant: BloomColors.read,
            outline: BloomColors.hairline2,
            outlineVariant: BloomColors.hairline,
            error: Color(0xFFFF8A80),
          );
    final pill = WidgetStateProperty.resolveWith<BorderSide?>(
      (s) => s.contains(WidgetState.focused)
          ? BorderSide(color: scheme.tertiary, width: 2)
          : null,
    );
    return ThemeData(
      useMaterial3: true,
      splashFactory: NoSplash.splashFactory,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: face,
      visualDensity: VisualDensity.standard,
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          fontSize: 44,
          fontWeight: FontWeight.w400,
          height: 1.02,
          letterSpacing: -1.6,
          color: scheme.onSurface,
        ),
        headlineMedium: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w400,
          height: 1.08,
          letterSpacing: -0.8,
          color: scheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.1,
          color: scheme.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 1.55,
          color: scheme.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.55,
          color: scheme.onSurfaceVariant,
        ),
        labelSmall: TextStyle(
          fontFamily: mono,
          fontSize: 11,
          letterSpacing: 0.4,
          color: light ? const Color(0xFF63666B) : BloomColors.meta,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
          statusBarBrightness: light ? Brightness.light : Brightness.dark,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: face,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          shape: const StadiumBorder(),
          animationDuration: motion,
        ).copyWith(side: pill),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: scheme.onSurface,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: const StadiumBorder(),
              animationDuration: motion,
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.focused)
                    ? BorderSide(color: scheme.tertiary, width: 2)
                    : BorderSide(
                        color: s.contains(WidgetState.hovered)
                            ? scheme.onSurfaceVariant
                            : scheme.outline,
                      ),
              ),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurface,
          shape: const StadiumBorder(),
          animationDuration: motion,
        ).copyWith(side: pill),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: scheme.outline)),
        backgroundColor: scheme.surface,
        selectedColor: scheme.secondaryContainer,
        labelStyle: TextStyle(fontFamily: face, color: scheme.onSurface),
        showCheckmark: false,
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStatePropertyAll(scheme.outline),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.onSurface,
        linearTrackColor: scheme.outlineVariant,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: scheme.outline),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: mono,
            fontSize: 11,
            letterSpacing: 0.3,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onSurface),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainer,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
