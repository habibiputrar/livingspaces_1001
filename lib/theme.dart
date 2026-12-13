import 'package:flutter/material.dart';

ThemeData livingSpacesTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF1579E6),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFFB9DEFF) : const Color(0xFF0D3E7C),
        onPrimary: dark ? const Color(0xFF0A1F44) : Colors.white,
        surface: dark ? const Color(0xFF14233A) : Colors.white,
        onSurface: dark ? const Color(0xFFF4F8FC) : const Color(0xFF0A1F44),
        onSurfaceVariant: dark
            ? const Color(0xFFB7C7DB)
            : const Color(0xFF52647B),
        outline: dark ? const Color(0xFF41536C) : const Color(0xFFC3CEDB),
        secondaryContainer: dark
            ? const Color(0xFF203B5A)
            : const Color(0xFFEAF6FF),
        onSecondaryContainer: dark
            ? const Color(0xFF5BAFF9)
            : const Color(0xFF0D3E7C),
        error: dark ? const Color(0xFFFDA29B) : const Color(0xFFB42318),
      );
  final theme = ThemeData(
    colorScheme: colors,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: dark
        ? const Color(0xFF0B1425)
        : const Color(0xFFF5F7FA),
  );
  final border = OutlineInputBorder(borderRadius: BorderRadius.circular(10));
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  return theme.copyWith(
    textTheme: theme.textTheme
        .apply(bodyColor: colors.onSurface, displayColor: colors.onSurface)
        .copyWith(
          headlineSmall: TextStyle(
            color: colors.onSurface,
            fontSize: 28,
            height: 36 / 28,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: TextStyle(
            color: colors.onSurface,
            fontSize: 20,
            height: 28 / 20,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: TextStyle(
            color: colors.onSurface,
            fontSize: 16,
            height: 24 / 16,
            fontWeight: FontWeight.w500,
          ),
          bodyMedium: TextStyle(
            color: colors.onSurface,
            fontSize: 14,
            height: 20 / 14,
          ),
          bodySmall: TextStyle(
            color: colors.onSurface,
            fontSize: 12,
            height: 16 / 12,
          ),
        ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      border: border,
      enabledBorder: border.copyWith(
        borderSide: BorderSide(color: colors.outline),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.secondaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? colors.onSecondaryContainer
              : colors.onSurfaceVariant,
        ),
      ),
    ),
  );
}
