import 'package:flutter/material.dart';

/// Identidad visual «Valle Lechero de Tarija» — Editorial y de Campo (V2).
///
/// - Lienzo Crema Pergamino Cálido (`#F7F5F0`)
/// - Tarjetas Blanco Marfil (`#FFFFFF`) con borde orgánico `1px` (`#E4DFD3`) y `18px`
/// - Degradado Hero Verde Valle Profundo (`#133E2B` -> `#1E563C`)
/// - Acento Cobre Quesero / Ámbar (`#B45309` sobre `#FEF3C7`)
/// - Verde Bosque (`#15803D` sobre `#DCFCE7`) para Planta Industrial / Sincronizado
/// - Carmesí (`#B91C1C` sobre `#FEE2E2`) para Rechazada / Alerta Mastitis
class LactoColors {
  LactoColors._();

  // Paleta editorial Valle de Tarija
  static const Color valleOscuro = Color(0xFF133E2B);
  static const Color valleMedio = Color(0xFF1E563C);
  static const Color acento = valleOscuro;
  static const Color acentoTexto = Color(0xFF15803D);
  static const Color esmeraldaVivo = Color(0xFF15803D);
  static const Color cobre = Color(0xFFB45309); // Cobre Quesero / Ámbar
  static const Color cobreSuave = Color(0xFFFEF3C7);
  static const Color cobalto = Color(0xFF1D4ED8);
  static const Color cobaltoSuave = Color(0xFFEFF6FF);

  // Neutros cálidos
  static const Color fondo = Color(0xFFF7F5F0); // Crema Pergamino Cálido
  static const Color superficie = Color(0xFFFFFFFF); // Blanco Marfil
  static const Color borde = Color(0xFFE4DFD3); // Borde orgánico fino
  static const Color textoPrincipal = Color(0xFF1C1917); // Tinta cálida
  static const Color textoSecundario = Color(0xFF57534E); // Piedra
  static const Color marcoFondo = Color(0xFFEBE6DC); // Lienzo desktop
  static const Color neutroSuave = Color(0xFFF0ECE3);

  // Estados semánticos
  static const Color verdeSuave = Color(0xFFDCFCE7);
  static const Color advertenciaSuave = cobreSuave;
  static const Color advertencia = cobre;
  static const Color errorSuave = Color(0xFFFEE2E2);
  static const Color error = Color(0xFFB91C1C);

  // Alias retrocompatibles
  static const Color verdeProfundo = valleOscuro;
  static const Color verdePrincipal = valleMedio;
  static const Color azulInformativo = cobalto;
  static const Color azulSuave = cobaltoSuave;
  static const Color turquesaSuave = esmeraldaVivo;
  static const Color turquesaFondo = verdeSuave;
}

class LactoShadows {
  LactoShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0A1C1917),
      blurRadius: 10,
      offset: Offset(0, 3),
    ),
  ];

  static const List<BoxShadow> hero = [
    BoxShadow(
      color: Color(0x24133E2B),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> marco = [
    BoxShadow(
      color: Color(0x1F1C1917),
      blurRadius: 38,
      offset: Offset(0, 16),
    ),
  ];
}

class LactoRadius {
  LactoRadius._();

  static const double card = 18;
  static const double control = 13;
  static const double pill = 999;
}

class LactoDecor {
  LactoDecor._();

  static BoxDecoration card({Color color = LactoColors.superficie}) =>
      BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(LactoRadius.card),
        border: Border.all(color: LactoColors.borde),
        boxShadow: LactoShadows.card,
      );

  static BoxDecoration heroValle() => BoxDecoration(
        gradient: const LinearGradient(
          colors: [LactoColors.valleOscuro, LactoColors.valleMedio],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: LactoShadows.hero,
      );

  static BoxDecoration banner({
    required Color fondo,
    required Color acento,
  }) =>
      BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: acento, width: 3.5),
        ),
      );
}

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Roboto';

  static const List<FontFeature> cifras = [FontFeature.tabularFigures()];

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: LactoColors.valleOscuro,
      primary: LactoColors.valleOscuro,
      onPrimary: Colors.white,
      secondary: LactoColors.cobre,
      onSecondary: Colors.white,
      tertiary: LactoColors.esmeraldaVivo,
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
        fontWeight: FontWeight.w700,
        color: LactoColors.textoPrincipal,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w700,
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
        fontSize: 13.5,
        color: LactoColors.textoPrincipal,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        color: LactoColors.textoSecundario,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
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
      fontSize: 13.5,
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
          fontSize: 13,
          color: LactoColors.textoSecundario,
        ),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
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
          borderSide:
              const BorderSide(color: LactoColors.valleOscuro, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.control),
          borderSide: const BorderSide(color: LactoColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LactoColors.valleOscuro,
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
          backgroundColor: LactoColors.valleOscuro,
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
          foregroundColor: LactoColors.valleOscuro,
          side: const BorderSide(color: LactoColors.borde),
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LactoColors.valleOscuro,
          textStyle: buttonText.copyWith(fontSize: 13),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: LactoColors.valleOscuro,
        foregroundColor: Colors.white,
        elevation: 2,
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
      sliderTheme: SliderThemeData(
        activeTrackColor: LactoColors.valleOscuro,
        inactiveTrackColor: LactoColors.borde,
        thumbColor: LactoColors.cobre,
        overlayColor: LactoColors.cobre.withValues(alpha: 0.14),
        valueIndicatorColor: LactoColors.valleOscuro,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: LactoColors.valleOscuro,
        linearTrackColor: LactoColors.neutroSuave,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: LactoColors.superficie,
        surfaceTintColor: Colors.transparent,
        indicatorColor: LactoColors.verdeSuave,
        elevation: 0,
        height: 66,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? LactoColors.valleOscuro
                : LactoColors.textoSecundario,
            size: 21,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? LactoColors.valleOscuro
                : LactoColors.textoSecundario,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: LactoColors.valleOscuro,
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
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: LactoColors.borde),
        ),
        titleTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: LactoColors.textoPrincipal,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.5,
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
