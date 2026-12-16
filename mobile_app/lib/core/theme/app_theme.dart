import 'package:flutter/material.dart';

/// Paleta AgriTech Rural y Comercial — LactoRuta Tarija V3.
///
/// Diseñada para alta legibilidad bajo luz solar y pantallas Android económicas
/// (`360x800` / `412x915`), evitando plantillas beige genéricas:
/// - Fondo claro natural: `#F6F7F4`
/// - Verde oscuro (navegación y acciones principales): `#163E2E`
/// - Verde productivo (estados positivos): `#1E7E48`
/// - Terracota (acentos secundarios y quesería): `#B85D3B`
/// - Gris neutro (información auxiliar): `#5A6560`
/// - Rojo (solo alertas críticas): `#B91C1C`
class LactoColors {
  LactoColors._();

  static const fondo = Color(0xFFF6F7F4);
  static const fondoEscritorio = Color(0xFFE7ECE8);
  static const superficie = Color(0xFFFFFFFF);
  static const borde = Color(0xFFDCE2DD);

  // Marca principal AgriTech
  static const verdeOscuro = Color(0xFF163E2E);
  static const verdeOscuroMedio = Color(0xFF1E523D);
  static const verdeProductivo = Color(0xFF1E7E48);
  static const verdeSuave = Color(0xFFE7F4EC);

  // Acento secundario / quesería / pendiente
  static const terracota = Color(0xFFB85D3B);
  static const terracotaSuave = Color(0xFFFDF0EB);

  // Tipografía y neutros
  static const textoPrincipal = Color(0xFF141D19);
  static const grisNeutro = Color(0xFF5A6560);
  static const neutroSuave = Color(0xFFEDF1EE);

  // Alertas críticas e info
  static const error = Color(0xFFB91C1C);
  static const errorSuave = Color(0xFFFEF2F2);
  static const cobalto = Color(0xFF1D4ED8);
  static const cobaltoSuave = Color(0xFFEFF6FF);

  // Alias semánticos compatibles con widgets reutilizados
  static const valleOscuro = verdeOscuro;
  static const valleMedio = verdeOscuroMedio;
  static const verdeProfundo = verdeOscuro;
  static const verdePrincipal = verdeProductivo;
  static const acento = verdeOscuro;
  static const acentoTexto = verdeProductivo;
  static const esmeraldaVivo = verdeProductivo;
  static const cobre = terracota;
  static const cobreSuave = terracotaSuave;
  static const advertencia = terracota;
  static const advertenciaSuave = terracotaSuave;
  static const textoSecundario = grisNeutro;
  static const textoSuave = Color(0xFF74807A);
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
      color: Color(0x0F141D19),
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

  static BoxDecoration heroValle() => BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LactoColors.verdeOscuro, LactoColors.verdeOscuroMedio],
        ),
        borderRadius: BorderRadius.circular(18),
      );

  static BoxDecoration banner({required Color fondo, required Color acento}) =>
      BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: acento.withValues(alpha: 0.35),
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
      seedColor: LactoColors.verdeOscuro,
      brightness: Brightness.light,
      primary: LactoColors.verdeOscuro,
      onPrimary: Colors.white,
      secondary: LactoColors.terracota,
      onSecondary: Colors.white,
      surface: LactoColors.superficie,
      onSurface: LactoColors.textoPrincipal,
      error: LactoColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: LactoColors.fondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: LactoColors.fondo,
        foregroundColor: LactoColors.textoPrincipal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: LactoColors.textoPrincipal,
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
          color: LactoColors.textoSuave,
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
            color: LactoColors.verdeOscuro,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LactoRadius.input),
          borderSide: const BorderSide(color: LactoColors.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LactoColors.verdeOscuro,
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
          foregroundColor: LactoColors.verdeOscuro,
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
          foregroundColor: LactoColors.verdeOscuro,
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: LactoColors.verdeOscuro,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: LactoColors.superficie,
        surfaceTintColor: Colors.transparent,
        indicatorColor: LactoColors.verdeSuave,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color:
                selected ? LactoColors.verdeOscuro : LactoColors.grisNeutro,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color:
                selected ? LactoColors.verdeOscuro : LactoColors.grisNeutro,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LactoColors.superficie,
        selectedColor: LactoColors.verdeSuave,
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
        backgroundColor: LactoColors.verdeOscuro,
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
