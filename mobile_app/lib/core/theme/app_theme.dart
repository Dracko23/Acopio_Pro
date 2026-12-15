import 'package:flutter/material.dart';

/// Paleta Agro-Fintech Bento Minimalist de LactoRuta Tarija.
///
/// Lienzo Marfil Mineral (`#F6F8F7`), tarjetas Blanco Puro (`#FFFFFF`) con
/// borde fino `1px` (`#E2E8F0`), radios de `16px`, tinta pizarra (`#0F172A`),
/// acento Verde Bosque (`#065F46`), Esmeralda Vivo (`#10B981`) para estado
/// sincronizado, Ámbar Cálido (`#D97706`) para pendiente y Azul Cobalto
/// (`#1D4ED8`) para verificación Active Recall.
class LactoColors {
  LactoColors._();

  // Acentos primarios y semánticos
  static const Color acento = Color(0xFF065F46); // Verde Bosque Contemporáneo
  static const Color acentoTexto = Color(0xFF065F46);
  static const Color esmeraldaVivo = Color(0xFF10B981); // Estado Sincronizado
  static const Color cobalto = Color(0xFF1D4ED8); // Active Recall
  static const Color cobaltoSuave = Color(0xFFEFF6FF);

  // Neutros de lienzo y tipografía
  static const Color fondo = Color(0xFFF6F8F7); // Marfil Mineral
  static const Color superficie = Color(0xFFFFFFFF);
  static const Color borde = Color(0xFFE2E8F0);
  static const Color textoPrincipal = Color(0xFF0F172A);
  static const Color textoSecundario = Color(0xFF475569);
  static const Color marcoFondo = Color(0xFFEBF0EE);
  static const Color neutroSuave = Color(0xFFF1F5F4);

  // Estados
  static const Color verdeSuave = Color(0xFFECFDF5);
  static const Color advertenciaSuave = Color(0xFFFFFBEB);
  static const Color advertencia = Color(0xFFD97706); // Ámbar Cálido
  static const Color errorSuave = Color(0xFFFEF2F2);
  static const Color error = Color(0xFFB91C1C);

  // Alias compatibles con pantallas existentes
  static const Color verdeProfundo = acento;
  static const Color verdePrincipal = esmeraldaVivo;
  static const Color azulInformativo = cobalto;
  static const Color azulSuave = cobaltoSuave;
  static const Color turquesaSuave = esmeraldaVivo;
  static const Color turquesaFondo = verdeSuave;
}

/// Sin sombras pesadas: bordes limpios de 1px en tarjetas y sombra ligera en desktop.
class LactoShadows {
  LactoShadows._();

  static const List<BoxShadow> card = [];
  static const List<BoxShadow> hero = [];

  static const List<BoxShadow> marco = [
    BoxShadow(
      color: Color(0x160F172A),
      blurRadius: 36,
      offset: Offset(0, 14),
    ),
  ];
}

class LactoRadius {
  LactoRadius._();

  static const double card = 16;
  static const double control = 12;
  static const double pill = 999;
}

class LactoDecor {
  LactoDecor._();

  static BoxDecoration card({Color color = LactoColors.superficie}) =>
      BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(LactoRadius.card),
        border: Border.all(color: LactoColors.borde),
      );

  static BoxDecoration banner({
    required Color fondo,
    required Color acento,
  }) =>
      BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: acento, width: 3),
        ),
      );
}

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Roboto';

  static const List<FontFeature> cifras = [FontFeature.tabularFigures()];

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: LactoColors.acento,
      primary: LactoColors.acento,
      onPrimary: Colors.white,
      secondary: LactoColors.esmeraldaVivo,
      onSecondary: Colors.white,
      tertiary: LactoColors.cobalto,
      onTertiary: Colors.white,
      surface: LactoColors.fondo,
      onSurface: LactoColors.textoPrincipal,
      surfaceContainerHighest: LactoColors.neutroSuave,
      outline: LactoColors.borde,
      outlineVariant: LactoColors.borde,
      error: LactoColors.error,
      onError: Colors.white,
      brightness: Brightness.light,
    );

    const baseTextTheme = TextTheme(
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: LactoColors.textoPrincipal,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: LactoColors.textoPrincipal,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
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
        color: LactoColors.textoPrincipal,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        color: LactoColors.textoPrincipal,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        color: LactoColors.textoSecundario,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: LactoColors.textoPrincipal,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: LactoColors.textoSecundario,
      ),
    );

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(LactoRadius.control),
    );
    const buttonText = TextStyle(
      fontFamily: fontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 14,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      textTheme: baseTextTheme,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LactoColors.fondo,
      dividerTheme: const DividerThemeData(
        color: LactoColors.borde,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(
        color: LactoColors.textoSecundario,
        size: 20,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: LactoColors.fondo,
        foregroundColor: LactoColors.textoPrincipal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: LactoColors.textoPrincipal, size: 20),
        actionsIconTheme:
            IconThemeData(color: LactoColors.textoSecundario, size: 20),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: LactoColors.textoPrincipal,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: LactoColors.superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LactoRadius.card),
          side: const BorderSide(color: LactoColors.borde),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LactoColors.superficie,
        isDense: true,
        hintStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.5,
          color: LactoColors.textoSecundario,
        ),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.5,
          color: LactoColors.textoSecundario,
        ),
        prefixIconColor: LactoColors.textoSecundario,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.control),
          borderSide: const BorderSide(color: LactoColors.borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.control),
          borderSide: const BorderSide(color: LactoColors.borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.control),
          borderSide: const BorderSide(color: LactoColors.acento, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.control),
          borderSide: const BorderSide(color: LactoColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LactoColors.acento,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LactoColors.acento,
          foregroundColor: Colors.white,
          disabledBackgroundColor: LactoColors.neutroSuave,
          disabledForegroundColor: LactoColors.textoSecundario,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LactoColors.textoPrincipal,
          side: const BorderSide(color: LactoColors.borde),
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LactoColors.acento,
          textStyle: buttonText.copyWith(fontSize: 13.5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: LactoColors.acento,
        foregroundColor: Colors.white,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LactoColors.superficie,
        selectedColor: LactoColors.verdeSuave,
        side: const BorderSide(color: LactoColors.borde),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: LactoColors.textoPrincipal,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Colors.white
              : LactoColors.textoSecundario,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? LactoColors.acento
              : LactoColors.neutroSuave,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? LactoColors.acento
              : LactoColors.borde,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: LactoColors.acento,
        linearTrackColor: LactoColors.neutroSuave,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: LactoColors.superficie,
        surfaceTintColor: Colors.transparent,
        indicatorColor: LactoColors.verdeSuave,
        elevation: 0,
        height: 64,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? LactoColors.acento : LactoColors.textoSecundario,
            size: 21,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? LactoColors.acento : LactoColors.textoSecundario,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: LactoColors.textoPrincipal,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          color: Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: LactoColors.superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: LactoColors.borde),
        ),
        titleTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: LactoColors.textoPrincipal,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: LactoColors.textoPrincipal,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: LactoColors.superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}
