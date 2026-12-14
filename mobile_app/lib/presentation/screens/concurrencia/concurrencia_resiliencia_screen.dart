import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/repositories/concurrencia_repository.dart';

/// Centro de Concurrencia y Resiliencia (Actividad 6 — LactoRuta Tarija).
///
/// Demuestra en tiempo real:
/// - Procesamiento paralelo de 5.000 lotes en `Isolate.run()`.
/// - Flujo reactivo continuo (`Stream<EstadoCargaMasiva>`) con inserción por
///   bloques (`batch` / transacción) en SQLite sin congelar el Main Isolate.
/// - Los 3 controles de error: Timeout/Red + Reintentar, aislamiento de datos
///   corruptos y protección de ciclo de vida (`mounted` + `dispose()`).
class ConcurrenciaResilienciaScreen extends StatefulWidget {
  const ConcurrenciaResilienciaScreen({
    super.key,
    required this.crearServicio,
    this.esPantallaAislada = false,
  });

  final ConcurrenciaRepository Function() crearServicio;
  final bool esPantallaAislada;

  @override
  State<ConcurrenciaResilienciaScreen> createState() =>
      _ConcurrenciaResilienciaScreenState();
}

class _ConcurrenciaResilienciaScreenState
    extends State<ConcurrenciaResilienciaScreen> {
  late final ConcurrenciaRepository _servicio;
  final ScrollController _scrollController = ScrollController();

  bool _simularFalloRed = false;
  bool _usarSocketException = false;
  bool _inyectarCorruptos = true;
  int _toquesFluidezUi = 0;

  @override
  void initState() {
    super.initState();
    _servicio = widget.crearServicio();
  }

  @override
  void dispose() {
    _servicio.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _iniciarProcesamiento() async {
    await _servicio.ejecutarProcesamientoMasivo(
      cantidadRegistros: 5000,
      incluirCorruptos: _inyectarCorruptos,
      simularFalloRed: _simularFalloRed,
      simularSocketException: _simularFalloRed && _usarSocketException,
    );
    // Control 3: guarda obligatoria tras await antes de interactuar con el árbol
    if (!mounted) return;
  }

  Future<void> _reintentarSinFalloRed() async {
    if (!mounted) return;
    setState(() => _simularFalloRed = false);
    await _servicio.reintentarSincronizacion(
      incluirCorruptos: _inyectarCorruptos,
    );
    if (!mounted) return;
  }

  void _abrirPruebaCicloVida() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConcurrenciaResilienciaScreen(
          crearServicio: widget.crearServicio,
          esPantallaAislada: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.esPantallaAislada
                  ? 'Prueba Ciclo de Vida (dispose)'
                  : 'Concurrencia y Resiliencia',
            ),
            const SizedBox(height: 2),
            const Text(
              'Isolate.run · Stream · SQLite batch',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: LactoColors.textoSecundario,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<EstadoCargaMasiva>(
        stream: _servicio.stream,
        initialData: _servicio.estadoActual,
        builder: (context, snapshot) {
          final estado = snapshot.data ?? const EstadoCargaMasiva();
          final enCurso = estado.estaEnCurso;

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildEstadoProgreso(estado, enCurso),
                    const SizedBox(height: 10),
                    _buildMetricas(estado),
                    const SizedBox(height: 12),
                    _buildBotonPrincipal(enCurso),
                    const SizedBox(height: 12),
                    if (estado.faseActual == FaseCargaMasiva.errorRed &&
                        estado.mensajeError != null) ...[
                      _buildBannerErrorRed(estado.mensajeError!),
                      const SizedBox(height: 12),
                    ],
                    if (estado.corruptosCount > 0) ...[
                      _buildBannerCorruptos(estado),
                      const SizedBox(height: 12),
                    ],
                    _buildPanelControles(enCurso),
                    const SizedBox(height: 18),
                    _buildEncabezadoLista(estado),
                    const SizedBox(height: 8),
                  ]),
                ),
              ),
              if (estado.ultimosRegistros.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    child: _buildListaVacia(),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      decoration: LactoDecor.card(),
                      child: Column(
                        children: [
                          for (var i = 0;
                              i < estado.ultimosRegistros.length;
                              i++) ...[
                            if (i > 0) const Divider(indent: 14, endIndent: 14),
                            _buildItemLote(estado.ultimosRegistros[i]),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Estado y progreso
  // ---------------------------------------------------------------------------

  Widget _buildEstadoProgreso(EstadoCargaMasiva estado, bool enCurso) {
    final porcentaje = (estado.progreso * 100).clamp(0, 100).toStringAsFixed(0);
    final esError = estado.faseActual == FaseCargaMasiva.errorRed;
    final esCompleto = estado.faseActual == FaseCargaMasiva.completado;

    final Color colorFase = esError
        ? LactoColors.error
        : esCompleto
            ? LactoColors.acentoTexto
            : LactoColors.textoSecundario;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (enCurso)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 1.8),
                )
              else
                Icon(
                  esError
                      ? Icons.error_outline_rounded
                      : esCompleto
                          ? Icons.check_circle_outline_rounded
                          : Icons.radio_button_unchecked_rounded,
                  size: 16,
                  color: colorFase,
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  estado.faseActual.etiqueta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: enCurso ? LactoColors.textoPrincipal : colorFase,
                  ),
                ),
              ),
              Text(
                '$porcentaje%',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: LactoColors.textoPrincipal,
                  fontFeatures: AppTheme.cifras,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(LactoRadius.pill),
            child: LinearProgressIndicator(
              value: enCurso && estado.progreso <= 0.06
                  ? null
                  : estado.progreso.clamp(0.0, 1.0),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  estado.resumenEstadistico.isEmpty
                      ? 'Main Isolate libre. Listo para procesar el lote.'
                      : estado.resumenEstadistico,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    height: 1.35,
                    color: LactoColors.textoSecundario,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _buildChipFluidez(),
            ],
          ),
        ],
      ),
    );
  }

  /// Chip táctil para comprobar que la UI responde durante la carga.
  Widget _buildChipFluidez() {
    return Material(
      color: LactoColors.neutroSuave,
      borderRadius: BorderRadius.circular(LactoRadius.pill),
      child: InkWell(
        key: const Key('chip_fluidez_ui'),
        borderRadius: BorderRadius.circular(LactoRadius.pill),
        onTap: () => setState(() => _toquesFluidezUi++),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.touch_app_outlined,
                size: 14,
                color: LactoColors.textoSecundario,
              ),
              const SizedBox(width: 4),
              Text(
                'UI 60fps: $_toquesFluidezUi',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: LactoColors.textoPrincipal,
                  fontFeatures: AppTheme.cifras,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricas(EstadoCargaMasiva estado) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _metrica(
                icono: Icons.storage_outlined,
                label: 'SQLite (Stream)',
                valor: '${estado.procesados} / ${estado.total}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metrica(
                icono: Icons.water_drop_outlined,
                label: 'Litros válidos',
                valor: '${estado.totalLitrosValidos.toStringAsFixed(0)} L',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _metrica(
                icono: Icons.memory_outlined,
                label: 'CPU Isolate',
                valor: '${estado.tiempoCpuMs} ms',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metrica(
                icono: Icons.filter_alt_outlined,
                label: 'Aislados',
                valor: '${estado.corruptosCount}',
                colorIcono: estado.corruptosCount > 0
                    ? LactoColors.advertencia
                    : LactoColors.textoSecundario,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metrica({
    required IconData icono,
    required String label,
    required String valor,
    Color colorIcono = LactoColors.textoSecundario,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: 16, color: colorIcono),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    color: LactoColors.textoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: LactoColors.textoPrincipal,
              fontFeatures: AppTheme.cifras,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotonPrincipal(bool enCurso) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        key: const Key('btn_simular_lotes_5000'),
        onPressed: enCurso ? null : _iniciarProcesamiento,
        icon: enCurso
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: LactoColors.textoSecundario,
                ),
              )
            : const Icon(Icons.play_arrow_rounded, size: 20),
        label: Text(
          enCurso
              ? 'Procesando lote en Isolate + SQLite...'
              : 'Simular Procesamiento Masivo de Lotes (5.000)',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13.5),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Banners minimalistas (borde izquierdo 3px + fondo pastel)
  // ---------------------------------------------------------------------------

  Widget _buildBannerErrorRed(String mensaje) {
    return Container(
      key: const Key('banner_error_red'),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
      decoration: LactoDecor.banner(
        fondo: LactoColors.errorSuave,
        acento: LactoColors.error,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.wifi_off_rounded, size: 18, color: LactoColors.error),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Control 1: Fallo de red / Timeout capturado',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: LactoColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 26, right: 4),
            child: Text(
              mensaje,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                height: 1.4,
                color: LactoColors.textoPrincipal,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const Key('btn_reintentar_red'),
              onPressed: _reintentarSinFalloRed,
              style: TextButton.styleFrom(
                foregroundColor: LactoColors.error,
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reintentar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerCorruptos(EstadoCargaMasiva estado) {
    final muestra = estado.detalleCorruptos.take(3).toList();
    return Container(
      key: const Key('card_corruptos_aislados'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: LactoDecor.banner(
        fondo: LactoColors.advertenciaSuave,
        acento: LactoColors.advertencia,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.filter_alt_outlined,
                size: 18,
                color: LactoColors.advertencia,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Control 2: ${estado.corruptosCount} corruptos aislados · '
                  '${estado.validosCount} válidos guardados',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: LactoColors.advertencia,
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final anomalia in muestra)
            Padding(
              padding: const EdgeInsets.only(left: 26, bottom: 3),
              child: Text(
                '#${anomalia.indiceOriginal}  ${anomalia.motivoRechazo}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 11.5,
                  color: LactoColors.textoPrincipal,
                  fontFeatures: AppTheme.cifras,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Controles compactos
  // ---------------------------------------------------------------------------

  Widget _buildPanelControles(bool enCurso) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _filaSwitch(
            key: const Key('switch_simular_red'),
            icono: Icons.wifi_off_rounded,
            titulo: 'Simular fallo / timeout de red',
            descripcion: _usarSocketException
                ? 'Lanza SocketException (sin señal 4G)'
                : 'Lanza TimeoutException tras 2 s',
            valor: _simularFalloRed,
            onChanged: enCurso
                ? null
                : (v) => setState(() => _simularFalloRed = v),
          ),
          if (_simularFalloRed)
            Padding(
              padding: const EdgeInsets.only(left: 28, right: 8, bottom: 8),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(fontSize: 12),
                  selectedBackgroundColor: LactoColors.neutroSuave,
                  selectedForegroundColor: LactoColors.textoPrincipal,
                  side: const BorderSide(color: LactoColors.borde),
                ),
                segments: const [
                  ButtonSegment<bool>(
                    value: false,
                    label: Text('TimeoutException'),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    label: Text('SocketException'),
                  ),
                ],
                selected: {_usarSocketException},
                onSelectionChanged: enCurso
                    ? null
                    : (sel) => setState(() => _usarSocketException = sel.first),
              ),
            ),
          const Divider(endIndent: 8),
          _filaSwitch(
            key: const Key('switch_inyectar_corruptos'),
            icono: Icons.rule_outlined,
            titulo: 'Inyectar registros corruptos en lote (5.000)',
            descripcion: '~3 % con litros <= 0, productor vacío o > 35 °C',
            valor: _inyectarCorruptos,
            onChanged: enCurso
                ? null
                : (v) => setState(() => _inyectarCorruptos = v),
          ),
          if (!widget.esPantallaAislada) ...[
            const Divider(endIndent: 8),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 18,
                    color: LactoColors.textoSecundario,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ciclo de vida (mounted / dispose)',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: LactoColors.textoPrincipal,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Inicia la carga y vuelve atrás a mitad',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            color: LactoColors.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('btn_prueba_ciclo_vida'),
                    onPressed: _abrirPruebaCicloVida,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Probar'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filaSwitch({
    required Key key,
    required IconData icono,
    required String titulo,
    required String descripcion,
    required bool valor,
    required ValueChanged<bool>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icono, size: 18, color: LactoColors.textoSecundario),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  descripcion,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    color: LactoColors.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.85,
            child: Switch.adaptive(
              key: key,
              value: valor,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Lista reactiva
  // ---------------------------------------------------------------------------

  Widget _buildEncabezadoLista(EstadoCargaMasiva estado) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Últimos lotes en flujo reactivo',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: LactoColors.textoPrincipal,
            ),
          ),
        ),
        Text(
          '${estado.totalPersistidosEnSqlite} en SQLite',
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 12,
            color: LactoColors.textoSecundario,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }

  Widget _buildListaVacia() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: LactoDecor.card(),
      child: const Column(
        children: [
          Icon(
            Icons.stream_rounded,
            size: 22,
            color: LactoColors.textoSecundario,
          ),
          SizedBox(height: 8),
          Text(
            'Flujo reactivo en espera',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: LactoColors.textoPrincipal,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Los lotes aparecerán aquí a medida que se guarden en SQLite.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              color: LactoColors.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemLote(RegistroLoteProcesado item) {
    final esAlerta = item.temperaturaC > 6.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: esAlerta ? LactoColors.advertencia : LactoColors.acento,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.codigoLote,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: LactoColors.textoPrincipal,
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.comunidad} · ${item.codigoProductor}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    color: LactoColors.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item.litros.toStringAsFixed(1)} L',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: LactoColors.textoPrincipal,
                  fontFeatures: AppTheme.cifras,
                ),
              ),
              Text(
                '${item.temperaturaC.toStringAsFixed(1)} °C',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 11.5,
                  color: esAlerta
                      ? LactoColors.advertencia
                      : LactoColors.textoSecundario,
                  fontFeatures: AppTheme.cifras,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
