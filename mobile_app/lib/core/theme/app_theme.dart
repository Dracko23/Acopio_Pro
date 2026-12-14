import 'package:flutter/material.dart';

/// Paleta minimalista de LactoRuta Tarija (estilo field-tech moderno).
///
/// Fondo luminoso, tinta pizarra para texto y un único acento esmeralda usado
/// con moderación. Los nombres históricos se conservan para no romper las
/// pantallas existentes; sus valores apuntan a la nueva paleta sobria.
class LactoColors {
  LactoColors._();

  // Acento único
  static const Color acento = Color(0xFF059669); // Esmeralda profundo
  static const Color acentoTexto = Color(0xFF047857);

  // Neutros
  static const Color fondo = Color(0xFFF8FAFC); // Blanco alabastro
  static const Color superficie = Color(0xFFFFFFFF);
  static const Color borde = Color(0xFFE2E8F0);
  static const Color textoPrincipal = Color(0xFF0F172A); // Tinta pizarra
  static const Color textoSecundario = Color(0xFF64748B); // Gris neutro
  static const Color marcoFondo = Color(0xFFEEF2F6); // Fondo desktop
  static const Color neutroSuave = Color(0xFFF1F5F9);

  // Estados (fondo pastel + texto nítido)
  static const Color verdeSuave = Color(0xFFECFDF5);
  static const Color advertenciaSuave = Color(0xFFFFFBEB);
  static const Color advertencia = Color(0xFFB45309);
  static const Color errorSuave = Color(0xFFFEF2F2);
  static const Color error = Color(0xFFB91C1C);

  // Alias heredados (mapeados a la paleta sobria)
  static const Color verdeProfundo = acentoTexto;
  static const Color verdePrincipal = acento;
  static const Color azulInformativo = Color(0xFF475569);
  static const Color azulSuave = neutroSuave;
  static const Color turquesaSuave = acento;
  static const Color turquesaFondo = verdeSuave;
}

/// Sin sombras pesadas: la profundidad se expresa con bordes finos de 1px.
class LactoShadows {
  LactoShadows._();

  static const List<BoxShadow> card = [];
  static const List<BoxShadow> hero = [];

  /// Sombra ligera reservada al marco móvil centrado en escritorio.
  static const List<BoxShadow> marco = [
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
  ];
}

/// Tokens de forma reutilizables.
class LactoRadius {
  LactoRadius._();

  static const double card = 14;
  static const double control = 12;
  static const double pill = 999;
}

/// Decoraciones base para tarjetas y banners minimalistas.
class LactoDecor {
  LactoDecor._();

  static BoxDecoration card({Color color = LactoColors.superficie}) =>
      BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(LactoRadius.card),
        border: Border.all(color: LactoColors.borde),
      );

  /// Banner con borde izquierdo de 3px y fondo pastel tenue.
  static BoxDecoration banner({
    required Color fondo,
    required Color acento,
  }) =>
      BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(10),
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
      secondary: LactoColors.acentoTexto,
      onSecondary: Colors.white,
      tertiary: LactoColors.azulInformativo,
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
          fontWeight: FontWeight.w600,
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
          fontSize: 14,
          color: LactoColors.textoSecundario,
        ),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: LactoColors.textoSecundario,
        ),
        prefixIconColor: LactoColors.textoSecundario,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
          borderSide: const BorderSide(color: LactoColors.acento, width: 1.4),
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
          foregroundColor: LactoColors.acentoTexto,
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
            color:
                selected ? LactoColors.acentoTexto : LactoColors.textoSecundario,
            size: 21,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color:
                selected ? LactoColors.acentoTexto : LactoColors.textoSecundario,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
