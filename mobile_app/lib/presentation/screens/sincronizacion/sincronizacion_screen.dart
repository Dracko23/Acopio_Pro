import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/repositories/sincronizacion_repository.dart';
import '../../../domain/usecases/sincronizacion/sincronizar_pendientes_usecase.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';

/// Centro real de Sincronización Offline de LactoRuta Tarija.
///
/// Observa en tiempo real los registros de SQLite (`productores`,
/// `entregas_leche` y `controles_calidad`) con `estadoSync = 'PENDIENTE'`
/// mediante `Stream<EstadoSincronizacionCola>` y gestiona el envío seguro con
/// control explícito de `TimeoutException` y `SocketException`.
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

  @override
  void initState() {
    super.initState();
    _servicio = widget.crearServicio();
    _sincronizarUseCase = SincronizarPendientesUseCase(_servicio);
    _servicio.refrescarPendientes();
  }

  @override
  void dispose() {
    _servicio.dispose();
    super.dispose();
  }

  Future<void> _sincronizarAhora() async {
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
              'Cola offline local · SQLite',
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

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              _buildEstadoGeneral(estado, enCurso),
              const SizedBox(height: 12),
              _buildMetricasCola(p),
              const SizedBox(height: 14),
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
                    enCurso ? 'Sincronizando lotes...' : 'Sincronizar ahora',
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
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: LactoColors.acentoTexto,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _buildDetalleArquitecturaOffline(estado),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEstadoGeneral(EstadoSincronizacionCola estado, bool enCurso) {
    final ultima = estado.ultimaSincronizacionUtc != null
        ? DateFormat('dd/MM/yyyy HH:mm')
            .format(estado.ultimaSincronizacionUtc!.toLocal())
        : 'Aún sin sincronización remota';

    final esSinConexion = estado.fase == FaseSincronizacion.sinConexion ||
        estado.fase == FaseSincronizacion.error;
    final esAlDia = estado.pendientes.totalPendientes == 0;

    final Color colorEstado = esSinConexion
        ? LactoColors.advertencia
        : esAlDia
            ? LactoColors.acentoTexto
            : LactoColors.textoPrincipal;

    return Container(
      padding: const EdgeInsets.all(16),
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
                      : '${estado.pendientes.totalPendientes} registros pendientes de envío',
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
                      : LactoColors.neutroSuave,
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  estado.fase.etiqueta,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: esAlDia
                        ? LactoColors.acentoTexto
                        : LactoColors.textoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Último despacho: $ultima',
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              color: LactoColors.textoSecundario,
              fontFeatures: AppTheme.cifras,
            ),
          ),
          if (enCurso) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(LactoRadius.pill),
              child: const LinearProgressIndicator(minHeight: 6),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricasCola(ResumenPendientesLocales p) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _metricaCola(
                icono: Icons.local_shipping_outlined,
                titulo: 'Entregas',
                valor: '${p.entregasPendientes}',
                subtitulo: 'estadoSync: PENDIENTE',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricaCola(
                icono: Icons.science_outlined,
                titulo: 'Controles calidad',
                valor: '${p.controlesPendientes}',
                subtitulo: 'Evaluaciones en ruta',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _metricaCola(
                icono: Icons.people_outline_rounded,
                titulo: 'Productores',
                valor: '${p.productoresPendientes}',
                subtitulo: 'Altas locales',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricaCola(
                icono: Icons.storage_outlined,
                titulo: 'Total en cola',
                valor: '${p.totalPendientes}',
                subtitulo: 'Resguardo SQLite',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metricaCola({
    required IconData icono,
    required String titulo,
    required String valor,
    required String subtitulo,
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
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: LactoColors.textoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
          const SizedBox(height: 2),
          Text(
            subtitulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 11,
              color: LactoColors.textoSecundario,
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
                  'Sin conexión con el servidor de planta',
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

  Widget _buildDetalleArquitecturaOffline(EstadoSincronizacionCola estado) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resguardo local en campo',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: LactoColors.textoPrincipal,
            ),
          ),
          const SizedBox(height: 8),
          _filaDetalle(
            'Base de datos',
            'lactoruta_tarija.sqlite (10 tablas)',
          ),
          const Divider(height: 14),
          _filaDetalle(
            'Tiempo límite de red',
            '5 s (TimeoutException / SocketException)',
          ),
          const Divider(height: 14),
          _filaDetalle(
            'Enlace central',
            estado.servidorConfigurado
                ? 'Servidor de planta configurado'
                : 'Modo autónomo offline (pendiente de endpoint)',
          ),
        ],
      ),
    );
  }

  Widget _filaDetalle(String clave, String valor) {
    return Row(
      children: [
        Text(
          clave,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 12,
            color: LactoColors.textoSecundario,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            valor,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: LactoColors.textoPrincipal,
            ),
          ),
        ),
      ],
    );
  }
}
