import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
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
                  municipioActivo: ecoState.recursoActual?.municipio ?? 'San Lorenzo',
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
                      fondo: LactoColors.terracotaSuave,
                      acento: LactoColors.terracota,
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.science_outlined,
                          size: 16,
                          color: LactoColors.terracota,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Modo DEMO activo: datos ilustrativos de Tarija. Toca "DEMO" arriba para iniciar en Modo Real.',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: LactoColors.textoPrincipal,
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
                          const Text(
                            'Mi finca lechera',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: LactoColors.textoPrincipal,
                            ),
                          ),
                          Text(
                            prodActual != null
                                ? '${prodActual.nombreCompleto} · ${prodActual.comunidad}'
                                : 'Valle Central de Tarija · Offline-First',
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12.5,
                              color: LactoColors.grisNeutro,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Tarjeta principal: ¿Cuánto gané este mes? (Estimado vs Registrado)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: LactoDecor.heroValle(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '¿Cuánto gané este mes? (Resultado neto estimado)',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFE7DFCF),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bs ${resumen.resultadoNetoEstimadoBs.toStringAsFixed(2)}',
                        key: const Key('prod_inicio_resultado_neto'),
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFeatures: AppTheme.cifras,
                        ),
                      ),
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
                              color: Colors.white.withValues(alpha: 0.2),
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
                              color: Colors.white.withValues(alpha: 0.2),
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
                  decoration: LactoDecor.card(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Leche de hoy (ordeño diario)',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: LactoColors.textoPrincipal,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _bloqueLeche(
                              'Producida',
                              '${resumen.litrosProducidosHoy.toStringAsFixed(1)} L',
                              LactoColors.verdeOscuro,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _bloqueLeche(
                              'Entregada',
                              '${resumen.litrosEntregadosHoy.toStringAsFixed(1)} L',
                              LactoColors.verdeProductivo,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _bloqueLeche(
                              'En finca',
                              '${resumen.litrosConservadosHoy.toStringAsFixed(1)} L',
                              LactoColors.terracota,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Tarjeta: ¿Cuánto me deben?
                InkWell(
                  onTap: onIrAPagos,
                  borderRadius: BorderRadius.circular(LactoRadius.card),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: LactoDecor.card(
                      borderColor: resumen.dineroPendienteCobroBs > 0
                          ? LactoColors.terracota.withValues(alpha: 0.45)
                          : LactoColors.borde,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: resumen.dineroPendienteCobroBs > 0
                                ? LactoColors.terracotaSuave
                                : LactoColors.verdeSuave,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_outlined,
                            color: resumen.dineroPendienteCobroBs > 0
                                ? LactoColors.terracota
                                : LactoColors.verdeProductivo,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '¿Cuánto me deben por leche?',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12.5,
                                  color: LactoColors.grisNeutro,
                                ),
                              ),
                              Text(
                                'Bs ${resumen.dineroPendienteCobroBs.toStringAsFixed(2)}',
                                key: const Key('prod_inicio_pendiente_cobro'),
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: resumen.dineroPendienteCobroBs > 0
                                      ? LactoColors.terracota
                                      : LactoColors.verdeProductivo,
                                  fontFeatures: AppTheme.cifras,
                                ),
                              ),
                              Text(
                                resumen.dineroPendienteCobroBs > 0
                                    ? 'Deuda más antigua: hace ${resumen.diasMayorAntiguedadDeuda} días · Toca para ver detalle'
                                    : 'Sin saldos pendientes de cobro registrados',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 11.5,
                                  color: LactoColors.grisNeutro,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: LactoColors.grisNeutro,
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
                        icon: const Icon(Icons.water_drop_outlined, size: 18),
                        label: const Text('Anotar ordeño'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('btn_prod_ir_gastos'),
                        onPressed: onIrAGastos,
                        icon: const Icon(Icons.receipt_long_outlined, size: 18),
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
                        fondo: LactoColors.maizSuave,
                        acento: LactoColors.maizTexto,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.tips_and_updates_outlined,
                            size: 18,
                            color: LactoColors.maizTexto,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  alertaPrincipal.titulo,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: LactoColors.textoPrincipal,
                                  ),
                                ),
                                Text(
                                  '${alertaPrincipal.nivel.etiqueta} · Toca para ver detalle',
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 11,
                                    color: LactoColors.grisNeutro,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: LactoColors.maizTexto,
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
                    decoration: LactoDecor.card(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Comunidad, clima y documentos',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: LactoColors.azulTinta,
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
                    const Expanded(
                      child: Text(
                        'Próximas actividades del hato',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: LactoColors.textoPrincipal,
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
                    decoration: LactoDecor.card(),
                    child: const Text(
                      'No hay vacunaciones, controles CMT ni partos programados todavía.',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        color: LactoColors.grisNeutro,
                      ),
                    ),
                  )
                else
                  for (final ev in actividades)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: LactoDecor.card(),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: LactoColors.verdeSuave,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.vaccines_outlined,
                              size: 18,
                              color: LactoColors.verdeOscuro,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${ev.tipo.etiqueta} · ${ev.animalNombre}',
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: LactoColors.textoPrincipal,
                                  ),
                                ),
                                Text(
                                  ev.descripcion,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 12,
                                    color: LactoColors.grisNeutro,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('dd/MM').format(
                              (ev.proximoEventoUtc ?? ev.fechaUtc).toLocal(),
                            ),
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: LactoColors.terracota,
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
