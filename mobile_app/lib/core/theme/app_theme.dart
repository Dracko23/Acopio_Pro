import 'package:flutter/material.dart';

/// Nueva Identidad Visual V4: «TIERRA & TERRITORIO» — LactoRuta Tarija.
///
/// Paleta editorial de LactoRuta Tarija:
/// - Lienzo (`#F6F8F6`) y tarjetas blancas con bordes discretos.
/// - Azul profundo (`#17324A`) para navegación y resúmenes.
/// - Terracota (`#C66A43`) para acciones principales.
/// - Oro (`#D9A441`) para avisos de atención.
/// - Rojo (`#B42318`) para alertas críticas.
/// - Verde (`#287A55`) reservado para estados
///   completados/positivos (Sincronizado, Pagado, Aceptado).
class LactoColors {
  LactoColors._();

  // Paleta oficial Tierra & Territorio
  static const hueso = Color(0xFFF6F8F6);
  static const azulTinta = Color(0xFF17324A);
  static const azulTintaClaro = Color(0xFF284B64);
  static const azulTintaSuave = Color(0xFFEAF0F3);
  static const terracota = Color(0xFFC66A43);
  static const terracotaSuave = Color(0xFFFAEEE8);
  static const maiz = Color(0xFFD9A441);
  static const maizSuave = Color(0xFFFFF5DF);
  static const maizTexto = Color(0xFF8A641F);
  static const piedra = Color(0xFF5A6B75);
  static const rojoAlerta = Color(0xFFB42318);
  static const rojoSuave = Color(0xFFFDECEB);

  // Superficies
  static const fondo = hueso;
  static const fondoEscritorio = Color(0xFFF0F3F0);
  static const superficie = Color(0xFFFFFFFF);
  static const borde = Color(0xFFE3E8E4);
  static const neutroSuave = Color(0xFFF0F3F0);

  // Tipografía
  static const textoPrincipal = Color(0xFF25333B);
  static const grisNeutro = Color(0xFF5A6B75);
  static const textoSuave = piedra;

  // Verde estrictamente funcional (solo estado positivo completado)
  static const verdeFuncional = Color(0xFF287A55);
  static const verdeSuave = Color(0xFFE8F4ED);

  // Info / enlaces técnicos
  static const cobalto = Color(0xFF2A5B84);
  static const cobaltoSuave = Color(0xFFEBF2F8);

  // Alias semánticos para módulos existentes (sin verde dominante!)
  static const verdeOscuro = azulTinta;
  static const verdeOscuroMedio = azulTintaClaro;
  static const verdeProductivo = verdeFuncional;
  static const valleOscuro = azulTinta;
  static const valleMedio = azulTintaClaro;
  static const verdeProfundo = azulTinta;
  static const verdePrincipal = verdeFuncional;
  static const acento = terracota;
  static const acentoTexto = verdeFuncional;
  static const esmeraldaVivo = verdeFuncional;
  static const cobre = terracota;
  static const cobreSuave = terracotaSuave;
  static const advertencia = maizTexto;
  static const advertenciaSuave = maizSuave;
  static const error = rojoAlerta;
  static const errorSuave = rojoSuave;
  static const textoSecundario = grisNeutro;
  static const info = cobalto;
  static const infoSuave = cobaltoSuave;
  static const azulInformativo = cobalto;
  static const azulSuave = cobaltoSuave;
}

class LactoRadius {
  LactoRadius._();

  static const double card = 16;
  static const double input = 12;
  static const double button = 12;
  static const double pill = 999;
}

class LactoShadows {
  LactoShadows._();

  static const List<BoxShadow> suave = [
    BoxShadow(
      color: Color(0x12243442),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> card = suave;
}

class LactoDecor {
  LactoDecor._();

  static BoxDecoration card({Color? color, Color? borderColor}) =>
      BoxDecoration(
        color: color ?? LactoColors.superficie,
        borderRadius: BorderRadius.circular(LactoRadius.card),
        border: Border.all(color: borderColor ?? LactoColors.borde, width: 1),
      );

  /// Encabezado estructural en Azul Tinta sólido (sin gradientes innecesarios).
  static BoxDecoration heroValle() => BoxDecoration(
        color: LactoColors.azulTinta,
        borderRadius: BorderRadius.circular(18),
      );

  static BoxDecoration banner({required Color fondo, required Color acento}) =>
      BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: acento.withValues(alpha: 0.4),
          width: 1.2,
        ),
      );
}

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Roboto';
  static const List<FontFeature> cifras = [FontFeature.tabularFigures()];

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: LactoColors.azulTinta,
      brightness: Brightness.light,
      primary: LactoColors.terracota,
      onPrimary: Colors.white,
      secondary: LactoColors.azulTinta,
      onSecondary: Colors.white,
      tertiary: LactoColors.maiz,
      surface: LactoColors.superficie,
      onSurface: LactoColors.textoPrincipal,
      error: LactoColors.rojoAlerta,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: LactoColors.hueso,
      appBarTheme: const AppBarTheme(
        backgroundColor: LactoColors.hueso,
        foregroundColor: LactoColors.azulTinta,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: LactoColors.azulTinta,
        ),
      ),
      cardTheme: CardThemeData(
        color: LactoColors.superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LactoRadius.card),
          side: const BorderSide(color: LactoColors.borde),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: LactoColors.borde,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LactoColors.superficie,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          color: LactoColors.grisNeutro,
        ),
        hintStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.5,
          color: LactoColors.piedra,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.input),
          borderSide: const BorderSide(color: LactoColors.borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.input),
          borderSide: const BorderSide(color: LactoColors.borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.input),
          borderSide: const BorderSide(
            color: LactoColors.azulTinta,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.input),
          borderSide: const BorderSide(color: LactoColors.rojoAlerta),
        ),
      ),
      // Terracota para acciones principales importantes (>= 48dp táctil)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LactoColors.terracota,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LactoRadius.button),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LactoColors.azulTinta,
          backgroundColor: LactoColors.superficie,
          minimumSize: const Size(0, 48),
          side: const BorderSide(color: LactoColors.borde, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LactoRadius.button),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LactoColors.azulTinta,
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: LactoColors.terracota,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      // Azul Tinta para navegación estructural
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: LactoColors.superficie,
        surfaceTintColor: Colors.transparent,
        indicatorColor: LactoColors.azulTintaSuave,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? LactoColors.azulTinta : LactoColors.piedra,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? LactoColors.azulTinta : LactoColors.piedra,
          );
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: LactoColors.azulTinta,
          selectedForegroundColor: Colors.white,
          backgroundColor: LactoColors.superficie,
          foregroundColor: LactoColors.azulTinta,
          side: const BorderSide(color: LactoColors.borde),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: LactoColors.terracota,
        thumbColor: LactoColors.terracota,
        inactiveTrackColor: LactoColors.borde,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LactoColors.superficie,
        selectedColor: LactoColors.maizSuave,
        side: const BorderSide(color: LactoColors.borde),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LactoRadius.pill),
        ),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: LactoColors.textoPrincipal,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: LactoColors.azulTinta,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.5,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
