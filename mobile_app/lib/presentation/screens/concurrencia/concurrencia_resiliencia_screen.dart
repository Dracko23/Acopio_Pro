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
      backgroundColor: LactoColors.fondo,
      appBar: AppBar(
        title: Text(
          widget.esPantallaAislada
              ? 'Prueba Ciclo de Vida (dispose)'
              : 'Concurrencia y Resiliencia',
        ),
        backgroundColor: LactoColors.verdeProfundo,
        foregroundColor: Colors.white,
        elevation: 0,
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
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildHeroContadorReactivo(estado, enCurso),
                    const SizedBox(height: 14),
                    _buildBotonPrincipal(enCurso),
                    const SizedBox(height: 14),
                    if (estado.faseActual == FaseCargaMasiva.errorRed &&
                        estado.mensajeError != null) ...[
                      _buildBannerErrorRed(estado.mensajeError!),
                      const SizedBox(height: 14),
                    ],
                    _buildPanelControlesError(enCurso),
                    const SizedBox(height: 14),
                    if (estado.corruptosCount > 0) ...[
                      _buildTarjetaCorruptosAislados(estado),
                      const SizedBox(height: 14),
                    ],
                    _buildEncabezadoListaReactiva(estado),
                  ]),
                ),
              ),
              if (estado.ultimosRegistros.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: LactoColors.superficie,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: LactoColors.borde),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.stream_rounded,
                            size: 36,
                            color: LactoColors.verdePrincipal,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Flujo reactivo listo (Stream en espera)',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: LactoColors.textoPrincipal,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Pulsa «Simular Procesamiento Masivo de Lotes (5.000)» '
                            'para ejecutar Isolate.run() y observar la inserción '
                            'progresiva por bloques en SQLite sin congelar la UI.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: LactoColors.textoSecundario,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  sliver: SliverList.separated(
                    itemCount: estado.ultimosRegistros.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = estado.ultimosRegistros[index];
                      return _buildItemLoteReactivo(item);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeroContadorReactivo(EstadoCargaMasiva estado, bool enCurso) {
    final porcentaje = (estado.progreso * 100).clamp(0, 100).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [LactoColors.verdeProfundo, LactoColors.verdePrincipal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: LactoShadows.hero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (enCurso)
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else
                      const Icon(
                        Icons.bolt_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    const SizedBox(width: 6),
                    Text(
                      estado.faseActual.etiqueta,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '$porcentaje%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMetricaHero(
                  label: 'SQLite (Stream)',
                  valor: '${estado.procesados} / ${estado.total}',
                ),
              ),
              Expanded(
                child: _buildMetricaHero(
                  label: 'Litros válidos',
                  valor: '${estado.totalLitrosValidos.toStringAsFixed(0)} L',
                ),
              ),
              Expanded(
                child: _buildMetricaHero(
                  label: 'CPU Isolate',
                  valor: '${estado.tiempoCpuMs} ms',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: enCurso && estado.progreso <= 0.06
                  ? null
                  : estado.progreso.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  estado.resumenEstadistico.isEmpty
                      ? 'Main Isolate libre (60 FPS) · Listo para lote masivo.'
                      : estado.resumenEstadistico,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 11.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ActionChip(
                key: const Key('chip_fluidez_ui'),
                avatar: const Icon(
                  Icons.touch_app_rounded,
                  size: 16,
                  color: LactoColors.verdeProfundo,
                ),
                label: Text(
                  'UI 60fps: $_toquesFluidezUi',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.verdeProfundo,
                  ),
                ),
                backgroundColor: Colors.white,
                onPressed: () {
                  setState(() => _toquesFluidezUi++);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricaHero({required String label, required String valor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildBotonPrincipal(bool enCurso) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        key: const Key('btn_simular_lotes_5000'),
        onPressed: enCurso ? null : _iniciarProcesamiento,
        style: FilledButton.styleFrom(
          backgroundColor: LactoColors.verdeProfundo,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: enCurso
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.memory_rounded),
        label: Text(
          enCurso
              ? 'Procesando lote en Isolate + SQLite...'
              : 'Simular Procesamiento Masivo de Lotes (5.000)',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildBannerErrorRed(String mensaje) {
    return Container(
      key: const Key('banner_error_red'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LactoColors.errorSuave,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LactoColors.error.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.wifi_off_rounded, color: LactoColors.error, size: 22),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Control 1: Fallo de red / Timeout capturado',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: LactoColors.error,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            mensaje,
            style: const TextStyle(
              color: LactoColors.textoPrincipal,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              key: const Key('btn_reintentar_red'),
              onPressed: _reintentarSinFalloRed,
              style: FilledButton.styleFrom(
                backgroundColor: LactoColors.error,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reintentar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelControlesError(bool enCurso) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LactoColors.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LactoColors.borde),
        boxShadow: LactoShadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Escenarios de Resiliencia (3 Controles Obligatorios)',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: LactoColors.textoPrincipal,
            ),
          ),
          const SizedBox(height: 6),
          SwitchListTile.adaptive(
            key: const Key('switch_simular_red'),
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Simular fallo / timeout de red',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              _usarSocketException
                  ? 'Dispara SocketException controlada (sin señal 4G)'
                  : 'Dispara TimeoutException tras 2 s con recuperación',
              style: const TextStyle(fontSize: 12),
            ),
            value: _simularFalloRed,
            activeTrackColor: LactoColors.error.withValues(alpha: 0.45),
            onChanged: enCurso
                ? null
                : (v) => setState(() => _simularFalloRed = v),
          ),
          if (_simularFalloRed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SegmentedButton<bool>(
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
          const Divider(height: 12),
          SwitchListTile.adaptive(
            key: const Key('switch_inyectar_corruptos'),
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Inyectar registros corruptos en lote (5.000)',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Inyecta ~3 % de anomalías (litros <= 0, productor vacío, temp > 35 °C) y las aísla sin detener la carga',
              style: TextStyle(fontSize: 12),
            ),
            value: _inyectarCorruptos,
            activeTrackColor: LactoColors.advertencia.withValues(alpha: 0.5),
            onChanged: enCurso
                ? null
                : (v) => setState(() => _inyectarCorruptos = v),
          ),
          if (!widget.esPantallaAislada) ...[
            const Divider(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 20,
                  color: LactoColors.azulInformativo,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Control 3 (mounted / dispose): inicia la carga en pantalla aislada y pulsa Atrás a mitad del proceso.',
                    style: TextStyle(
                      fontSize: 12,
                      color: LactoColors.textoSecundario,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const Key('btn_prueba_ciclo_vida'),
                  onPressed: _abrirPruebaCicloVida,
                  child: const Text('Probar'),
                ),
              ],
            ),
          ],
        ],
      ),
      ),
    );
  }

  Widget _buildTarjetaCorruptosAislados(EstadoCargaMasiva estado) {
    final muestra = estado.detalleCorruptos.take(4).toList();
    return Container(
      key: const Key('card_corruptos_aislados'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LactoColors.advertenciaSuave,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: LactoColors.advertencia.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: LactoColors.advertencia,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Control 2: ${estado.corruptosCount} corruptos aislados · '
                  '${estado.validosCount} válidos guardados',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final anomalia in muestra)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• #${anomalia.indiceOriginal} (${anomalia.codigoLote}): '
                '${anomalia.motivoRechazo}',
                style: const TextStyle(
                  fontSize: 12,
                  color: LactoColors.textoPrincipal,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEncabezadoListaReactiva(EstadoCargaMasiva estado) {
    return Row(
      children: [
        const Text(
          'Últimos lotes en flujo reactivo',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14.5,
            color: LactoColors.textoPrincipal,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: LactoColors.verdeSuave,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '${estado.totalPersistidosEnSqlite} en SQLite',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: LactoColors.verdeProfundo,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItemLoteReactivo(RegistroLoteProcesado item) {
    final esAlerta = item.temperaturaC > 6.0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: LactoColors.superficie,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LactoColors.borde),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: esAlerta
                  ? LactoColors.advertenciaSuave
                  : LactoColors.verdeSuave,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              esAlerta ? Icons.thermostat_rounded : Icons.check_circle_outline,
              color: esAlerta
                  ? LactoColors.advertencia
                  : LactoColors.verdePrincipal,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.codigoLote} · ${item.comunidad}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.codigoProductor} · ${item.clasificacionTermica}',
                  style: const TextStyle(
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
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: LactoColors.verdeProfundo,
                ),
              ),
              Text(
                '${item.temperaturaC.toStringAsFixed(1)} °C',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: LactoColors.textoSecundario,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
