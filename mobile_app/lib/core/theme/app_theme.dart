import 'package:flutter/material.dart';

/// Paleta visual Agro-Tech Tarija de LactoRuta Tarija (Material 3).
class LactoColors {
  LactoColors._();

  static const Color verdeProfundo = Color(0xFF0F3D2E);
  static const Color verdePrincipal = Color(0xFF1B6B50);
  static const Color azulInformativo = Color(0xFF1D6FA5);
  static const Color turquesaSuave = Color(0xFF2D9C8A);
  static const Color advertencia = Color(0xFFD97706);
  static const Color fondo = Color(0xFFF7F9F7);
  static const Color superficie = Color(0xFFFFFFFF);
  static const Color textoPrincipal = Color(0xFF14261E);
  static const Color textoSecundario = Color(0xFF54685E);
  static const Color error = Color(0xFFDC2626);

  static const Color borde = Color(0xFFDCE6E0);
  static const Color verdeSuave = Color(0xFFE6F4EE);
  static const Color azulSuave = Color(0xFFE8F3FA);
  static const Color turquesaFondo = Color(0xFFE4F5F2);
  static const Color advertenciaSuave = Color(0xFFFEF3C7);
  static const Color errorSuave = Color(0xFFFEE2E2);
}

/// Sombras suaves reutilizables para profundidad moderna sin sobrecarga visual.
class LactoShadows {
  LactoShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0D0F3D2E),
      blurRadius: 14,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> hero = [
    BoxShadow(
      color: Color(0x260F3D2E),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];
}

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Roboto';

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: LactoColors.verdePrincipal,
      primary: LactoColors.verdeProfundo,
      onPrimary: Colors.white,
      secondary: LactoColors.verdePrincipal,
      onSecondary: Colors.white,
      tertiary: LactoColors.azulInformativo,
      onTertiary: Colors.white,
      surface: LactoColors.fondo,
      onSurface: LactoColors.textoPrincipal,
      error: LactoColors.error,
      onError: Colors.white,
      brightness: Brightness.light,
    );

    const baseTextTheme = TextTheme(
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: LactoColors.textoPrincipal,
        letterSpacing: -0.2,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: LactoColors.textoPrincipal,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: LactoColors.textoPrincipal,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: LactoColors.textoPrincipal,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: LactoColors.textoPrincipal,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: LactoColors.textoPrincipal,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: LactoColors.textoSecundario,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: LactoColors.textoPrincipal,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: LactoColors.textoSecundario,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      textTheme: baseTextTheme,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LactoColors.fondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: LactoColors.verdeProfundo,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.1,
        ),
      ),
      cardTheme: CardThemeData(
        color: LactoColors.superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: LactoColors.borde),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LactoColors.superficie,
        hintStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: LactoColors.textoSecundario,
        ),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: LactoColors.textoSecundario,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LactoColors.borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LactoColors.borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: LactoColors.verdePrincipal, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LactoColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LactoColors.verdeProfundo,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LactoColors.verdePrincipal,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LactoColors.verdeProfundo,
          side: const BorderSide(color: LactoColors.borde),
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LactoColors.azulInformativo,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: LactoColors.verdeProfundo,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LactoColors.superficie,
        selectedColor: LactoColors.verdeSuave,
        side: const BorderSide(color: LactoColors.borde),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: LactoColors.textoPrincipal,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: LactoColors.superficie,
        indicatorColor: LactoColors.verdeSuave,
        elevation: 0,
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? LactoColors.verdeProfundo
                : LactoColors.textoSecundario,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? LactoColors.verdeProfundo
                : LactoColors.textoSecundario,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: LactoColors.verdeProfundo,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          color: Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: LactoColors.superficie,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: LactoColors.textoPrincipal,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: LactoColors.textoPrincipal,
        ),
      ),
    );
  }
}
