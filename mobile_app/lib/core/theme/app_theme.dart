import 'package:flutter/material.dart';

/// Identidad Visual V9: «AZUL PETRÓLEO EJECUTIVO & TERRACOTA» — LactoRuta Tarija.
///
/// Modo claro (WCAG AA):
/// - Fondo general (`#F5F7FA`): gris frío limpio (sin beige ni marfil).
/// - Tarjetas (`#FFFFFF`): sombra suave y borde `#E2E8F0`.
/// - Primario (`#102A43`): Azul Petróleo Ejecutivo (Hero, barra lateral, nav activa).
/// - Acento CTA (`#B84418`): Terracota vibrante.
/// - Éxito (`#11765F`): Esmeralda moderno (solo badges y gráficos).
/// - Aviso / Clima (`#F97316`): Ámbar cálido.
///
/// Modo oscuro (WCAG AA):
/// - Fondo: `#0B1320`
/// - Superficie / tarjetas: `#152238`
/// - Bordes: `#24324A`
/// - Texto principal: `#F1F5F9`
class LactoColors {
  LactoColors._();

  // Paleta principal RC3 (Modo claro y oscuro, WCAG AA)
  static const hueso = Color(0xFFF5F7FA);
  static const azulTinta = Color(0xFF123B56);
  static const azulTintaClaro = Color(0xFF1E5173);
  static const azulTintaSuave = Color(0xFFE6EFF5);
  static const turquesa = Color(0xFF0D9488);
  static const turquesaSuave = Color(0xFFE6F7F5);
  static const terracota = Color(0xFFD95D39);
  static const terracotaSuave = Color(0xFFFDF0EB);
  static const maiz = Color(0xFFF4B740);
  static const maizSuave = Color(0xFFFEF8E8);
  static const maizTexto = Color(0xFF8C5A0D);
  static const piedra = Color(0xFF64748B);
  static const rojoAlerta = Color(0xFFB42318);
  static const rojoSuave = Color(0xFFFEF2F2);

  // Superficies (Modo claro)
  static const fondo = hueso;
  static const fondoEscritorio = Color(0xFFEAF0F6);
  static const superficie = Color(0xFFFFFFFF);
  static const borde = Color(0xFFE2E8F0);
  static const neutroSuave = Color(0xFFEEF2F6);

  // Tipografía (Modo claro)
  static const textoPrincipal = Color(0xFF0F172A);
  static const grisNeutro = Color(0xFF64748B);
  static const textoSuave = piedra;

  // Texto sobre superficies oscuras (Hero / Sidebar)
  static const textoSobreOscuroSuave = Color(0xFFCBD5E1);
  static const textoSobreOscuroAcento = Color(0xFFFCD34D);

  // Éxito / Aprobado (verde agrícola)
  static const verdeFuncional = Color(0xFF087F5B);
  static const verdeSuave = Color(0xFFE6F5EF);

  // Info / enlaces técnicos
  static const cobalto = Color(0xFF1D4ED8);
  static const cobaltoSuave = Color(0xFFEFF6FF);

  // Modo oscuro
  static const oscuroFondo = Color(0xFF0B1220);
  static const oscuroSuperficie = Color(0xFF162337);
  static const oscuroSuperficieAlt = Color(0xFF1C2C44);
  static const oscuroBorde = Color(0xFF263852);
  static const oscuroTextoPrincipal = Color(0xFFF1F5F9);
  static const oscuroTextoSecundario = Color(0xFF94A3B8);

  // Alias semánticos para compatibilidad con módulos existentes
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

  static const double card = 18;
  static const double input = 12;
  static const double button = 12;
  static const double pill = 999;
}

class LactoShadows {
  LactoShadows._();

  static const List<BoxShadow> suave = [
    BoxShadow(
      color: Color(0x0F102A43),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
    BoxShadow(
      color: Color(0x08102A43),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> oscura = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 14,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> card = suave;
}

class LactoDecor {
  LactoDecor._();

  static BoxDecoration card(BuildContext context,
      {Color? color, Color? borderColor}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: color ?? context.tono(LactoColors.superficie),
      borderRadius: BorderRadius.circular(LactoRadius.card),
      border: Border.all(
        color: borderColor ?? context.tono(LactoColors.borde),
        width: 1,
      ),
      boxShadow: isDark ? LactoShadows.oscura : LactoShadows.suave,
    );
  }

  /// Encabezado estructural en Azul Petróleo Ejecutivo sólido.
  static BoxDecoration heroValle() => BoxDecoration(
        color: LactoColors.azulTinta,
        borderRadius: BorderRadius.circular(LactoRadius.card),
        boxShadow: LactoShadows.suave,
      );

  static BoxDecoration banner({required Color fondo, required Color acento}) =>
      BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(14),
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

  static ThemeData get darkTheme {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFFF8F6B),
      onPrimary: Color(0xFF2E0D03),
      primaryContainer: Color(0xFF4F2114),
      onPrimaryContainer: Color(0xFFFFDDD2),
      secondary: Color(0xFF93C5FD),
      onSecondary: Color(0xFF0A2036),
      secondaryContainer: Color(0xFF1C3554),
      onSecondaryContainer: Color(0xFFDCEAFE),
      tertiary: Color(0xFFF0B454),
      onTertiary: Color(0xFF311F00),
      tertiaryContainer: Color(0xFF402F12),
      onTertiaryContainer: Color(0xFFFFE4B5),
      error: Color(0xFFFCA5A5),
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF4C1515),
      onErrorContainer: Color(0xFFFEE2E2),
      surface: LactoColors.oscuroSuperficie,
      onSurface: LactoColors.oscuroTextoPrincipal,
      onSurfaceVariant: LactoColors.oscuroTextoSecundario,
      outline: Color(0xFF334155),
      outlineVariant: LactoColors.oscuroBorde,
      surfaceContainerHighest: LactoColors.oscuroSuperficieAlt,
      surfaceContainerHigh: Color(0xFF17243A),
      surfaceContainerLow: Color(0xFF0F1829),
    );
    const radius = BorderRadius.all(Radius.circular(LactoRadius.card));
    const inputRadius = BorderRadius.all(Radius.circular(LactoRadius.input));

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: LactoColors.oscuroFondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: LactoColors.oscuroSuperficie,
        foregroundColor: LactoColors.oscuroTextoPrincipal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: LactoColors.oscuroTextoPrincipal,
        ),
      ),
      cardTheme: const CardThemeData(
        margin: EdgeInsets.zero,
        color: LactoColors.oscuroSuperficie,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: LactoColors.oscuroBorde),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: LactoColors.oscuroBorde,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: LactoColors.oscuroSuperficie,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? scheme.onSecondaryContainer
                : LactoColors.oscuroTextoSecundario,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected
                ? scheme.onSecondaryContainer
                : LactoColors.oscuroTextoSecundario,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LactoColors.oscuroSuperficieAlt,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          color: LactoColors.oscuroTextoSecundario,
        ),
        hintStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.5,
          color: LactoColors.oscuroTextoSecundario,
        ),
        border: const OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: LactoColors.oscuroBorde),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: LactoColors.oscuroBorde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: scheme.secondary, width: 1.8),
        ),
        errorMaxLines: 4,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LactoColors.terracota,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(0, 48),
          shape: const RoundedRectangleBorder(borderRadius: inputRadius),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LactoColors.terracota,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(0, 48),
          shape: const RoundedRectangleBorder(borderRadius: inputRadius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.secondary,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(0, 48),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LactoColors.oscuroTextoPrincipal,
          side: const BorderSide(color: LactoColors.oscuroBorde, width: 1.2),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(0, 48),
          shape: const RoundedRectangleBorder(borderRadius: inputRadius),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: LactoColors.terracota,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LactoColors.oscuroSuperficieAlt,
        selectedColor: scheme.secondaryContainer,
        side: const BorderSide(color: LactoColors.oscuroBorde),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LactoRadius.pill),
        ),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: LactoColors.oscuroTextoPrincipal,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: LactoColors.oscuroSuperficieAlt,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.5,
          color: LactoColors.oscuroTextoPrincipal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: LactoColors.terracota,
      onPrimary: Colors.white,
      primaryContainer: LactoColors.terracotaSuave,
      onPrimaryContainer: Color(0xFF6B2410),
      secondary: LactoColors.azulTinta,
      onSecondary: Colors.white,
      secondaryContainer: LactoColors.azulTintaSuave,
      onSecondaryContainer: LactoColors.azulTinta,
      tertiary: LactoColors.maiz,
      onTertiary: Color(0xFF2B1C00),
      tertiaryContainer: LactoColors.maizSuave,
      onTertiaryContainer: LactoColors.maizTexto,
      error: LactoColors.rojoAlerta,
      onError: Colors.white,
      errorContainer: LactoColors.rojoSuave,
      onErrorContainer: Color(0xFF7A271A),
      surface: LactoColors.superficie,
      onSurface: LactoColors.textoPrincipal,
      onSurfaceVariant: LactoColors.grisNeutro,
      outline: Color(0xFFCBD5E1),
      outlineVariant: LactoColors.borde,
      surfaceContainerHighest: LactoColors.neutroSuave,
      surfaceContainerHigh: Color(0xFFF1F5F9),
      surfaceContainerLow: Color(0xFFF8FAFC),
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
      // Terracota vibrante para acciones principales (>= 48dp táctil)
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
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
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
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      // Azul Petróleo Ejecutivo para navegación activa
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: LactoColors.superficie,
        surfaceTintColor: Colors.transparent,
        indicatorColor: LactoColors.azulTinta,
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
            size: 21,
            color: selected ? Colors.white : LactoColors.piedra,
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
        selectedColor: LactoColors.azulTintaSuave,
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

/// Conserva la jerarquía de las superficies y acentos al cambiar el tema del sistema.
extension TonosDeCampo on BuildContext {
  Color tono(Color base) {
    final colores = Theme.of(this).colorScheme;
    if (colores.brightness == Brightness.light) return base;
    return switch (base) {
      LactoColors.hueso => LactoColors.oscuroFondo,
      LactoColors.superficie => LactoColors.oscuroSuperficie,
      LactoColors.textoPrincipal => LactoColors.oscuroTextoPrincipal,
      LactoColors.piedra => LactoColors.oscuroTextoSecundario,
      LactoColors.borde => LactoColors.oscuroBorde,
      LactoColors.neutroSuave => LactoColors.oscuroSuperficieAlt,
      LactoColors.azulTintaSuave ||
      LactoColors.verdeSuave ||
      const Color(0xffeaf1ec) =>
        colores.secondaryContainer,
      LactoColors.terracota => colores.primary,
      LactoColors.terracotaSuave => const Color(0xFF422116),
      LactoColors.maizSuave => const Color(0xFF3E2F14),
      LactoColors.maizTexto => const Color(0xFFFCD34D),
      LactoColors.rojoAlerta => colores.error,
      LactoColors.rojoSuave => colores.errorContainer,
      LactoColors.cobaltoSuave => const Color(0xFF1A2D4F),
      LactoColors.cobalto => const Color(0xFF93C5FD),
      LactoColors.verdeFuncional => const Color(0xFF34D399),
      LactoColors.azulTinta || LactoColors.azulTintaClaro => colores.secondary,
      _ => base
    };
  }
}
