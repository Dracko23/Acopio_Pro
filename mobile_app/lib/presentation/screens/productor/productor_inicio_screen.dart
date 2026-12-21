import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../../domain/usecases/asistente/asistente_rural_usecase.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ecosistema/ecosistema_rural_bloc.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 1 (Tab 1): Inicio del Productor Ganadero en lenguaje claro y cotidiano.
class ProductorInicioScreen extends StatelessWidget {
  const ProductorInicioScreen({
    super.key,
    required this.onIrAOrdeno,
    required this.onIrAHato,
    required this.onIrAGastos,
    required this.onIrAPagos,
    this.onIrAEcosistema,
  });

  final VoidCallback onIrAOrdeno;
  final VoidCallback onIrAHato;
  final VoidCallback onIrAGastos;
  final VoidCallback onIrAPagos;
  final ValueChanged<int>? onIrAEcosistema;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
      builder: (context, gState) {
        return BlocBuilder<AcopioBloc, AcopioState>(
          builder: (context, aState) {
            return BlocBuilder<EcosistemaRuralBloc, EcosistemaRuralState>(
              builder: (context, ecoState) {
                final resumen = gState.resumenProductor;
                final actividades = gState.proximasActividadesSanitarias;
                final prodActual = aState.productores
                    .where((p) => p.id == gState.productorActivoId)
                    .firstOrNull;
                final recomendaciones =
                    AsistenteRuralUseCase.generarRecomendaciones(
                  resumen: resumen,
                  entregas: aState.entregas,
                  elaboraciones: gState.elaboraciones,
                  recursoActual: ecoState.recursoActual,
                  documentos: ecoState.documentos,
                  publicacionesComunidad: ecoState.publicaciones,
                  municipioActivo:
                      ecoState.recursoActual?.municipio ?? 'San Lorenzo',
                  consentimientoAnalitica: ecoState.consentimientoAnalitica,
                );
                final alertaPrincipal = recomendaciones.firstOrNull;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  children: [
                    if (gState.esModoDemo)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: LactoDecor.banner(
                          fondo: context.tono(LactoColors.terracotaSuave),
                          acento: context.tono(LactoColors.terracota),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.science_outlined,
                              size: 16,
                              color: context.tono(LactoColors.terracota),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Modo DEMO activo: datos ilustrativos de Tarija. Toca "DEMO" arriba para iniciar en Modo Real.',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color:
                                      context.tono(LactoColors.textoPrincipal),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Encabezado con finca activa
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mi finca lechera',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      context.tono(LactoColors.textoPrincipal),
                                ),
                              ),
                              Text(
                                prodActual != null
                                    ? '${prodActual.nombreCompleto} · ${prodActual.comunidad}'
                                    : 'Valle Central de Tarija · Offline-First',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12.5,
                                  color: context.tono(LactoColors.grisNeutro),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: context.tono(LactoColors.superficie),
                            borderRadius:
                                BorderRadius.circular(LactoRadius.pill),
                            border: Border.all(
                                color: context.tono(LactoColors.borde)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 13,
                                color: context.tono(LactoColors.azulTinta),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                DateFormat('dd/MM').format(DateTime.now()),
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.tono(LactoColors.azulTinta),
                                  fontFeatures: AppTheme.cifras,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Resultado estimado separado de los saldos reales.
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: LactoDecor.heroValle(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Resultado neto estimado · este mes',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: LactoColors.textoSobreOscuroSuave,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      LactoColors.maiz.withValues(alpha: 0.18),
                                  borderRadius:
                                      BorderRadius.circular(LactoRadius.pill),
                                  border: Border.all(
                                    color:
                                        LactoColors.maiz.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: const Text(
                                  'ESTIMADO',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 9,
                                    letterSpacing: 0.6,
                                    fontWeight: FontWeight.w700,
                                    color: LactoColors.maiz,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            resumen.litrosProducidosMes > 0 ||
                                    resumen.gastosRegistradosBs > 0
                                ? 'Bs ${resumen.resultadoNetoEstimadoBs.toStringAsFixed(2)}'
                                : '—',
                            key: const Key('prod_inicio_resultado_neto'),
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontFeatures: AppTheme.cifras,
                            ),
                          ),
                          if (resumen.litrosProducidosMes == 0 &&
                              resumen.gastosRegistradosBs == 0) ...[
                            const SizedBox(height: 3),
                            const Text(
                              'Registra ordeños y gastos para calcular tu estimación.',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 11.5,
                                color: LactoColors.textoSobreOscuroSuave,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _datoHero(
                                    'Producción est.',
                                    'Bs ${resumen.dineroEstimadoProduccionBs.toStringAsFixed(0)}',
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 28,
                                  color: context
                                      .tono(Colors.white)
                                      .withValues(alpha: 0.2),
                                ),
                                Expanded(
                                  child: _datoHero(
                                    'Gasto registrado',
                                    'Bs ${resumen.gastosRegistradosBs.toStringAsFixed(0)}',
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 28,
                                  color: context
                                      .tono(Colors.white)
                                      .withValues(alpha: 0.2),
                                ),
                                Expanded(
                                  child: _datoHero(
                                    'Costo real/L',
                                    resumen.tieneCostoRegistrado
                                        ? 'Bs ${resumen.costoRealPorLitroRegistradoBs!.toStringAsFixed(2)}'
                                        : 'Sin datos',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Producción de hoy: Producidos / Entregados / Conservados en finca
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: LactoDecor.card(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Leche de hoy (ordeño diario)',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: context.tono(LactoColors.textoPrincipal),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _bloqueLeche(
                                  'Producida',
                                  '${resumen.litrosProducidosHoy.toStringAsFixed(1)} L',
                                  context.tono(LactoColors.verdeOscuro),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _bloqueLeche(
                                  'Entregada',
                                  '${resumen.litrosEntregadosHoy.toStringAsFixed(1)} L',
                                  context.tono(LactoColors.verdeProductivo),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _bloqueLeche(
                                  'En finca',
                                  '${resumen.litrosConservadosHoy.toStringAsFixed(1)} L',
                                  context.tono(LactoColors.terracota),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    _TendenciaProduccion(
                        ordenos: gState.ordenosProductorActivo),
                    const SizedBox(height: 12),

                    // Tarjeta: ¿Cuánto me deben?
                    InkWell(
                      onTap: onIrAPagos,
                      borderRadius: BorderRadius.circular(LactoRadius.card),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: LactoDecor.card(
                          context,
                          borderColor: resumen.dineroPendienteCobroBs > 0
                              ? context
                                  .tono(LactoColors.terracota)
                                  .withValues(alpha: 0.45)
                              : context.tono(LactoColors.borde),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: resumen.dineroPendienteCobroBs > 0
                                    ? context.tono(LactoColors.terracotaSuave)
                                    : context.tono(LactoColors.verdeSuave),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.account_balance_wallet_outlined,
                                color: resumen.dineroPendienteCobroBs > 0
                                    ? context.tono(LactoColors.terracota)
                                    : context.tono(LactoColors.verdeProductivo),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '¿Cuánto me deben por leche?',
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 12.5,
                                      color:
                                          context.tono(LactoColors.grisNeutro),
                                    ),
                                  ),
                                  Text(
                                    'Bs ${resumen.dineroPendienteCobroBs.toStringAsFixed(2)}',
                                    key: const Key(
                                        'prod_inicio_pendiente_cobro'),
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: resumen.dineroPendienteCobroBs > 0
                                          ? context.tono(LactoColors.terracota)
                                          : context.tono(
                                              LactoColors.verdeProductivo),
                                      fontFeatures: AppTheme.cifras,
                                    ),
                                  ),
                                  Text(
                                    resumen.dineroPendienteCobroBs > 0
                                        ? 'Deuda más antigua: hace ${resumen.diasMayorAntiguedadDeuda} días · Toca para ver detalle'
                                        : 'Sin saldos pendientes de cobro registrados',
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 11.5,
                                      color:
                                          context.tono(LactoColors.grisNeutro),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: context.tono(LactoColors.grisNeutro),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Acciones rápidas de 1 toque (>= 48dp)
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            key: const Key('btn_prod_ir_ordeno'),
                            onPressed: onIrAOrdeno,
                            icon:
                                const Icon(Icons.water_drop_outlined, size: 18),
                            label: const Text('Anotar ordeño'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const Key('btn_prod_ir_gastos'),
                            onPressed: onIrAGastos,
                            icon: const Icon(Icons.receipt_long_outlined,
                                size: 18),
                            label: const Text('Anotar gasto'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Alerta prioritaria del Asistente Rural + accesos directos V4
                    if (alertaPrincipal != null) ...[
                      InkWell(
                        key: const Key('prod_inicio_alerta_asistente'),
                        borderRadius: BorderRadius.circular(LactoRadius.card),
                        onTap: () => onIrAEcosistema?.call(1),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: LactoDecor.banner(
                            fondo: context.tono(LactoColors.maizSuave),
                            acento: context.tono(LactoColors.maizTexto),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.tips_and_updates_outlined,
                                size: 18,
                                color: context.tono(LactoColors.maizTexto),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      alertaPrincipal.titulo,
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: context
                                            .tono(LactoColors.textoPrincipal),
                                      ),
                                    ),
                                    Text(
                                      '${alertaPrincipal.nivel.etiqueta} · Toca para ver detalle',
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: 11,
                                        color: context
                                            .tono(LactoColors.grisNeutro),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: context.tono(LactoColors.maizTexto),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Accesos directos al Ecosistema Rural V4 (Comunidad, Asistente, Territorio, Documentos)
                    if (onIrAEcosistema != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: LactoDecor.card(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Comunidad, clima y documentos',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: context.tono(LactoColors.azulTinta),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _accesoV4(
                                    key: const Key('btn_acceso_comunidad'),
                                    icono: Icons.groups_outlined,
                                    etiqueta: 'Comunidad',
                                    onTap: () => onIrAEcosistema!(0),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _accesoV4(
                                    key: const Key('btn_acceso_asistente'),
                                    icono: Icons.tips_and_updates_outlined,
                                    etiqueta: 'Asistente',
                                    onTap: () => onIrAEcosistema!(1),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _accesoV4(
                                    key: const Key('btn_acceso_territorio'),
                                    icono: Icons.terrain_outlined,
                                    etiqueta: 'Sequía',
                                    onTap: () => onIrAEcosistema!(2),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _accesoV4(
                                    key: const Key('btn_acceso_documentos'),
                                    icono: Icons.folder_shared_outlined,
                                    etiqueta: 'Papeles',
                                    onTap: () => onIrAEcosistema!(3),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Próximas actividades sanitarias y reproductivas
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Próximas actividades del hato',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: context.tono(LactoColors.textoPrincipal),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onIrAHato,
                          child: const Text('Ver hato'),
                        ),
                      ],
                    ),
                    if (actividades.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: LactoDecor.card(context),
                        child: Text(
                          'No hay vacunaciones, controles CMT ni partos programados todavía.',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13,
                            color: context.tono(LactoColors.grisNeutro),
                          ),
                        ),
                      )
                    else
                      for (final ev in actividades)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: LactoDecor.card(context),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: context.tono(LactoColors.verdeSuave),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.vaccines_outlined,
                                  size: 18,
                                  color: context.tono(LactoColors.verdeOscuro),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${ev.tipo.etiqueta} · ${ev.animalNombre}',
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: context
                                            .tono(LactoColors.textoPrincipal),
                                      ),
                                    ),
                                    Text(
                                      ev.descripcion,
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: 12,
                                        color: context
                                            .tono(LactoColors.grisNeutro),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat('dd/MM').format(
                                  (ev.proximoEventoUtc ?? ev.fechaUtc)
                                      .toLocal(),
                                ),
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: context.tono(LactoColors.terracota),
                                  fontFeatures: AppTheme.cifras,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _accesoV4({
    required Key key,
    required IconData icono,
    required String etiqueta,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: LactoColors.fondo,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: LactoColors.borde),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 18, color: LactoColors.azulTinta),
            const SizedBox(height: 3),
            Text(
              etiqueta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: LactoColors.azulTinta,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _datoHero(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 10.5,
              color: LactoColors.maiz,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFeatures: AppTheme.cifras,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bloqueLeche(String titulo, String valor, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: LactoColors.fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LactoColors.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 11,
              color: LactoColors.grisNeutro,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            valor,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: AppTheme.cifras,
            ),
          ),
        ],
      ),
    );
  }
}

class _TendenciaProduccion extends StatelessWidget {
  const _TendenciaProduccion({required this.ordenos});

  final List<RegistroOrdenoModel> ordenos;

  @override
  Widget build(BuildContext context) {
    final hoy = DateTime.now();
    final hoyLocal = DateTime(hoy.year, hoy.month, hoy.day);
    final inicio = hoyLocal.subtract(const Duration(days: 6));
    final litrosPorDia = <DateTime, double>{};
    var registrosSemana = 0;

    for (final ordeno in ordenos) {
      final fecha = ordeno.fechaUtc.toLocal();
      final dia = DateTime(fecha.year, fecha.month, fecha.day);
      if (!dia.isBefore(inicio) && !dia.isAfter(hoyLocal)) {
        registrosSemana++;
        litrosPorDia.update(
          dia,
          (litros) => litros + ordeno.litros,
          ifAbsent: () => ordeno.litros,
        );
      }
    }

    final dias = List.generate(
      7,
      (index) => inicio.add(Duration(days: index)),
    );
    final valores = dias.map((dia) => litrosPorDia[dia] ?? 0.0).toList();
    final total = valores.fold<double>(0, (sum, litros) => sum + litros);
    final maximo =
        valores.fold<double>(0, (max, litros) => litros > max ? litros : max);
    const diasCortos = ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sa', 'Do'];

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: LactoDecor.card(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: context.tono(LactoColors.azulTintaSuave),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.bar_chart_rounded,
                  size: 20,
                  color: context.tono(LactoColors.azulTinta),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Producción semanal',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.textoPrincipal),
                      ),
                    ),
                    Text(
                      'Litros registrados · últimos 7 días',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 11,
                        color: context.tono(LactoColors.grisNeutro),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${total.toStringAsFixed(0)} L',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.azulTinta),
                  fontFeatures: AppTheme.cifras,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (total == 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: context.tono(LactoColors.fondo),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 17,
                    color: context.tono(LactoColors.grisNeutro),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Aún no hay ordeños registrados en este período.',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        color: context.tono(LactoColors.grisNeutro),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            SizedBox(
              height: 112,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(dias.length, (index) {
                  final litros = valores[index];
                  final alto = maximo == 0 ? 0.0 : (litros / maximo) * 66;
                  final activo = _mismaFecha(dias[index], hoyLocal);
                  return Expanded(
                    child: Tooltip(
                      message:
                          '${DateFormat('dd/MM').format(dias[index])}: ${litros.toStringAsFixed(1)} L',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              litros == 0 ? '—' : litros.toStringAsFixed(0),
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: context.tono(LactoColors.grisNeutro),
                                fontFeatures: AppTheme.cifras,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: alto.clamp(4.0, 66.0).toDouble(),
                              decoration: BoxDecoration(
                                color: activo
                                    ? context.tono(LactoColors.terracota)
                                    : context.tono(LactoColors.azulTinta),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              diasCortos[dias[index].weekday - 1],
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 10,
                                fontWeight:
                                    activo ? FontWeight.w700 : FontWeight.w500,
                                color: activo
                                    ? context.tono(LactoColors.terracota)
                                    : context.tono(LactoColors.grisNeutro),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Promedio: ${(total / 7).toStringAsFixed(1)} L/día · $registrosSemana registro(s) esta semana',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 11,
                color: context.tono(LactoColors.grisNeutro),
                fontFeatures: AppTheme.cifras,
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _mismaFecha(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
