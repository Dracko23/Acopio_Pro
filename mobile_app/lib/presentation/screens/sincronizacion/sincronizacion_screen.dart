import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/repositories/sincronizacion_repository.dart';
import '../../../domain/usecases/sincronizacion/sincronizar_pendientes_usecase.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';

/// Centro real de Sincronización Offline-First (Actividad 7 — 3 Nodos).
///
/// Permite configurar la URL de la Web API ASP.NET Core en Windows
/// (`http://10.0.2.2:5050/api/sync` o IP LAN), ejecutar `PUSH / PULL`
/// bidireccional con resolución LWW y observar en tiempo real el estado de
/// SQLite (`Sincronizado` vs `Pendiente`).
class SincronizacionScreen extends StatefulWidget {
  const SincronizacionScreen({
    super.key,
    required this.crearServicio,
  });

  final SincronizacionRepository Function() crearServicio;

  @override
  State<SincronizacionScreen> createState() => _SincronizacionScreenState();
}

class _SincronizacionScreenState extends State<SincronizacionScreen> {
  late final SincronizacionRepository _servicio;
  late final SincronizarPendientesUseCase _sincronizarUseCase;
  late final TextEditingController _urlCtrl;

  @override
  void initState() {
    super.initState();
    _servicio = widget.crearServicio();
    _sincronizarUseCase = SincronizarPendientesUseCase(_servicio);
    _urlCtrl = TextEditingController(text: _servicio.baseUrlActual);
    _servicio.refrescarPendientes();
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _servicio.dispose();
    super.dispose();
  }

  Future<void> _guardarUrl() async {
    final nueva = _urlCtrl.text.trim();
    if (nueva.isEmpty) return;
    await _servicio.actualizarBaseUrl(nueva);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
  }

  Future<void> _sincronizarAhora() async {
    final urlIngresada = _urlCtrl.text.trim();
    if (urlIngresada.isNotEmpty && urlIngresada != _servicio.baseUrlActual) {
      await _servicio.actualizarBaseUrl(urlIngresada);
      if (!mounted) return;
    }
    final resultado = await _sincronizarUseCase();
    if (!mounted) return;
    if (resultado.fase == FaseSincronizacion.sincronizado) {
      context.read<AcopioBloc>().add(const CargarAcopioEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Sincronización'),
            SizedBox(height: 2),
            Text(
              'PUSH / PULL · LWW Epoch UTC',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: LactoColors.textoSecundario,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar conteo local',
            onPressed: () => _servicio.refrescarPendientes(),
            icon: const Icon(Icons.refresh_rounded, size: 20),
          ),
        ],
      ),
      body: StreamBuilder<EstadoSincronizacionCola>(
        stream: _servicio.stream,
        initialData: _servicio.estadoActual,
        builder: (context, snapshot) {
          final estado = snapshot.data ?? const EstadoSincronizacionCola();
          final p = estado.pendientes;
          final enCurso = estado.estaSincronizando;

          if (_urlCtrl.text.isEmpty && estado.baseUrl.isNotEmpty) {
            _urlCtrl.text = estado.baseUrl;
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              _buildEstadoGeneral(estado, enCurso),
              const SizedBox(height: 12),
              _buildConfiguracionServidor(enCurso),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('btn_sincronizar_ahora'),
                  onPressed: enCurso ? null : _sincronizarAhora,
                  icon: enCurso
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: LactoColors.textoSecundario,
                          ),
                        )
                      : const Icon(Icons.sync_rounded, size: 18),
                  label: Text(
                    enCurso
                        ? 'Ejecutando PUSH / PULL...'
                        : 'Sincronizar ahora (PUSH / PULL)',
                  ),
                ),
              ),
              if (estado.mensajeError != null) ...[
                const SizedBox(height: 12),
                _buildBannerConectividad(estado.mensajeError!, enCurso),
              ],
              if (estado.mensajeEstado != null &&
                  estado.mensajeError == null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: LactoDecor.banner(
                    fondo: LactoColors.verdeSuave,
                    acento: LactoColors.acento,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18,
                        color: LactoColors.acentoTexto,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          estado.mensajeEstado!,
                          style: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: LactoColors.acentoTexto,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _buildMetricasCola(p),
              const SizedBox(height: 12),
              _buildResultadosUltimoCiclo(estado),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEstadoGeneral(EstadoSincronizacionCola estado, bool enCurso) {
    final ultima = estado.ultimaSincronizacionUtc != null
        ? '${DateFormat('dd/MM/yyyy HH:mm:ss').format(estado.ultimaSincronizacionUtc!)} UTC'
        : 'Sin sincronización registrada';

    final esSinConexion = estado.fase == FaseSincronizacion.sinConexion ||
        estado.fase == FaseSincronizacion.error;
    final esAlDia = estado.pendientes.totalPendientes == 0;

    final Color colorEstado = esSinConexion
        ? LactoColors.advertencia
        : esAlDia
            ? LactoColors.acentoTexto
            : LactoColors.textoPrincipal;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                esSinConexion
                    ? Icons.cloud_off_outlined
                    : esAlDia
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_upload_outlined,
                size: 20,
                color: colorEstado,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  esAlDia
                      ? 'Base local sincronizada'
                      : '${estado.pendientes.totalPendientes} pendientes en SQLite',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colorEstado,
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: esAlDia
                      ? LactoColors.verdeSuave
                      : LactoColors.advertenciaSuave,
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  esAlDia ? 'Sincronizado' : 'Pendiente',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: esAlDia
                        ? LactoColors.acentoTexto
                        : LactoColors.advertencia,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Última sincronización UTC: $ultima',
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              color: LactoColors.textoSecundario,
              fontFeatures: AppTheme.cifras,
            ),
          ),
          if (enCurso) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(LactoRadius.pill),
              child: const LinearProgressIndicator(minHeight: 6),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConfiguracionServidor(bool enCurso) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.dns_outlined,
                size: 17,
                color: LactoColors.textoSecundario,
              ),
              SizedBox(width: 6),
              Text(
                'Web API Windows (ASP.NET Core)',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: LactoColors.textoPrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('input_sync_base_url'),
                  controller: _urlCtrl,
                  enabled: !enCurso,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: LactoColors.textoPrincipal,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'http://10.0.2.2:5050/api/sync',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                key: const Key('btn_guardar_sync_url'),
                onPressed: enCurso ? null : _guardarUrl,
                child: const Text('Guardar'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Emulador Android: 10.0.2.2:5050 · Teléfono en LAN: 192.168.x.x:5050',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 11,
              color: LactoColors.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricasCola(ResumenPendientesLocales p) {
    return Row(
      children: [
        Expanded(
          child: _metricaCola(
            icono: Icons.local_shipping_outlined,
            titulo: 'Entregas pendientes',
            valor: '${p.entregasPendientes}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metricaCola(
            icono: Icons.people_outline_rounded,
            titulo: 'Productores pendientes',
            valor: '${p.productoresPendientes}',
          ),
        ),
      ],
    );
  }

  Widget _buildResultadosUltimoCiclo(EstadoSincronizacionCola estado) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Métricas del último ciclo PUSH / PULL',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: LactoColors.textoPrincipal,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _datoCiclo('Insertados', '${estado.insertados}'),
              ),
              Expanded(
                child: _datoCiclo('Actualizados', '${estado.actualizados}'),
              ),
              Expanded(
                child: _datoCiclo(
                  'Conflictos LWW',
                  '${estado.conflictosLwwResueltos}',
                ),
              ),
              Expanded(
                child: _datoCiclo('PULL', '${estado.descargadosPull}'),
              ),
            ],
          ),
          const Divider(height: 18),
          Row(
            children: [
              const Text(
                'Último marcador Epoch UTC',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 11.5,
                  color: LactoColors.textoSecundario,
                ),
              ),
              const Spacer(),
              Text(
                '${estado.lastSyncMs}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: LactoColors.textoPrincipal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datoCiclo(String etiqueta, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          valor,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: LactoColors.textoPrincipal,
            fontFeatures: AppTheme.cifras,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          etiqueta,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 11,
            color: LactoColors.textoSecundario,
          ),
        ),
      ],
    );
  }

  Widget _metricaCola({
    required IconData icono,
    required String titulo,
    required String valor,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: 17, color: LactoColors.textoSecundario),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: LactoColors.textoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            valor,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: LactoColors.textoPrincipal,
              fontFeatures: AppTheme.cifras,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerConectividad(String mensaje, bool enCurso) {
    return Container(
      key: const Key('banner_sync_sin_conexion'),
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
                  'Sin conexión con el servidor Windows',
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
              key: const Key('btn_reintentar_sincronizacion'),
              onPressed: enCurso ? null : _sincronizarAhora,
              style: TextButton.styleFrom(
                foregroundColor: LactoColors.error,
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reintentar sincronización'),
            ),
          ),
        ],
      ),
    );
  }
}
