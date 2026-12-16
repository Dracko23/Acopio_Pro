import '../../models/comunidad_rural_models.dart';
import '../../models/ecosistema_rural_models.dart';
import '../../models/entrega_con_calidad.dart';
import '../../models/ganaderia_models.dart';

/// Motor Inteligente de Recomendaciones Rurales (3 niveles progresivos) +
/// Asistente de Cumplimiento Normativo de Bolivia (SENASAG / INRA).
///
/// Reglas éticas obligatorias:
/// - Nunca diagnostica enfermedades ni receta medicamentos.
/// - Toda recomendación declara nivel, fuente, explicación, confianza y fecha.
/// - Nivel 3 solo se activa con consentimiento explícito del productor.
/// - Las experiencias personales nunca se presentan como consejo veterinario oficial.
class AsistenteRuralUseCase {
  const AsistenteRuralUseCase._();

  static const String avisoEticoAsistente =
      'Las recomendaciones orientan la gestión productiva y económica. No emiten diagnósticos veterinarios, no recetan medicamentos ni sustituyen trámites ante SENASAG o INRA.';

  static List<RecomendacionRuralModel> generarRecomendaciones({
    required ResumenEconomicoProductor resumen,
    required List<EntregaConCalidad> entregas,
    required List<ElaboracionQueseriaModel> elaboraciones,
    required RegistroRecursoPredioModel? recursoActual,
    required List<DocumentoPredioModel> documentos,
    required List<PublicacionComunidadModel> publicacionesComunidad,
    required String municipioActivo,
    required bool consentimientoAnalitica,
    DateTime? ahoraUtc,
  }) {
    final ahora = (ahoraUtc ?? DateTime.now().toUtc()).toUtc();
    final salida = <RecomendacionRuralModel>[];

    // -------------------------------------------------------------------------
    // NIVEL 1: MOTOR DE REGLAS SOBRE DATOS REALES DEL PRODUCTOR
    // -------------------------------------------------------------------------
    if (resumen.tieneCostoRegistrado &&
        resumen.costoRealPorLitroRegistradoBs! > 3.85) {
      salida.add(
        RecomendacionRuralModel(
          id: 'regla-costo-litro',
          nivel: NivelRecomendacionRural.nivel1Reglas,
          titulo: 'Tu costo por litro supera la tarifa base referencial',
          mensaje:
              'El costo real registrado es Bs ${resumen.costoRealPorLitroRegistradoBs!.toStringAsFixed(2)}/L. Revisa raciones de balanceado, flete/diésel y evalúa destinar parte del volumen a quesería.',
          explicacion:
              'Detectado porque gastos registrados del mes (Bs ${resumen.gastosRegistradosBs.toStringAsFixed(0)}) divididos entre litros producidos (${resumen.litrosProducidosMes.toStringAsFixed(0)} L) superan Bs 3,85/L.',
          fuente: 'Registros locales de ordeño y gastos del predio',
          nivelConfianza: 'Alta (datos registrados)',
          fechaActualizacionUtc: ahora,
          esPrioritaria: true,
        ),
      );
    }

    if (resumen.dineroPendienteCobroBs > 0 &&
        resumen.diasMayorAntiguedadDeuda >= 15) {
      salida.add(
        RecomendacionRuralModel(
          id: 'regla-mora-cobro',
          nivel: NivelRecomendacionRural.nivel1Reglas,
          titulo: 'Tienes cobros atrasados hace ${resumen.diasMayorAntiguedadDeuda} días',
          mensaje:
              'Hay Bs ${resumen.dineroPendienteCobroBs.toStringAsFixed(2)} pendientes de cobro. Prepara tus comprobantes locales para seguimiento con el comprador y cuida liquidez para forraje.',
          explicacion:
              'Regla de liquidez activada por liquidación impaga con antigüedad >= 15 días.',
          fuente: 'Módulo de entregas y cuentas por cobrar',
          nivelConfianza: 'Alta (datos registrados)',
          fechaActualizacionUtc: ahora,
          esPrioritaria: true,
        ),
      );
    }

    if (recursoActual != null &&
        (recursoActual.estadoAgua == EstadoRecursoHidrico.criticoSequia ||
            recursoActual.diasReservaForraje <= 15)) {
      salida.add(
        RecomendacionRuralModel(
          id: 'regla-sequia-forraje',
          nivel: NivelRecomendacionRural.nivel1Reglas,
          titulo: 'Alerta de agua y reserva de forraje en ${recursoActual.municipio}',
          mensaje:
              'Disponibilidad hídrica: ${recursoActual.estadoAgua.etiqueta} · Reserva estimada: ${recursoActual.diasReservaForraje} días. Prioriza planificación de silo/heno y registra pérdidas productivas si ocurren.',
          explicacion:
              'Activado porque la reserva de forraje es <= 15 días o el estado hídrico declarado es Crítico / Sequía.',
          fuente: 'Registro de Territorio y Recursos del predio',
          nivelConfianza: 'Alta (reporte propio)',
          fechaActualizacionUtc: ahora,
          esPrioritaria: true,
        ),
      );
    }

    final rechazadas = entregas.where((e) => e.controlCalidad.esRechazada).length;
    if (rechazadas >= 1) {
      salida.add(
        RecomendacionRuralModel(
          id: 'regla-rechazos',
          nivel: NivelRecomendacionRural.nivel1Reglas,
          titulo: 'Se registraron entregas rechazadas ($rechazadas)',
          mensaje:
              'Revisa tiempos de enfriamiento tras el ordeño, lavado de bidones y control CMT antes de la llegada del recolector. Si sospechas mastitis, consulta a un médico veterinario.',
          explicacion:
              'Activado por detección de al menos una entrega marcada como Rechazada en tu historial.',
          fuente: 'Historial local de control de calidad',
          nivelConfianza: 'Alta (datos registrados)',
          fechaActualizacionUtc: ahora,
        ),
      );
    }

    final lotesAltaMerma = elaboraciones.where(
      (e) => e.cantidadObtenida > 0 && (e.mermasCantidad / e.cantidadObtenida) >= 0.05,
    );
    if (lotesAltaMerma.isNotEmpty) {
      salida.add(
        RecomendacionRuralModel(
          id: 'regla-mermas-queseria',
          nivel: NivelRecomendacionRural.nivel1Reglas,
          titulo: 'Mermas elevadas en quesería (>= 5 %)',
          mensaje:
              'Al menos ${lotesAltaMerma.length} lote(s) registraron merma significativa. Verifica prensado, corte de cuajada y almacenamiento para proteger tu costo unitario.',
          explicacion:
              'Calculado sobre la relación merma / cantidad obtenida en elaboraciones_queseria.',
          fuente: 'Bitácora local de quesería artesanal',
          nivelConfianza: 'Media (medición de taller)',
          fechaActualizacionUtc: ahora,
        ),
      );
    }

    final docsAlertas = documentos
        .where(
          (d) =>
              d.estadoCalculado == EstadoDocumentoPredio.vencido ||
              d.estadoCalculado == EstadoDocumentoPredio.porVencer,
        )
        .length;
    if (docsAlertas > 0) {
      salida.add(
        RecomendacionRuralModel(
          id: 'regla-documentos',
          nivel: NivelRecomendacionRural.nivel1Reglas,
          titulo: '$docsAlertas documento(s) sanitario(s) vencido(s) o por vencer',
          mensaje:
              'Revisa tu carpeta «Mis documentos» (RUNSA, vacunación o GTLD) para gestionar renovaciones oportunamente ante la autoridad competente.',
          explicacion:
              'Detectado por fecha de vencimiento menor a 30 días o vencida en documentos_cumplimiento.',
          fuente: 'Módulo Mis Documentos',
          nivelConfianza: 'Alta (fechas declaradas)',
          fechaActualizacionUtc: ahora,
        ),
      );
    }

    // -------------------------------------------------------------------------
    // NIVEL 2: INTELIGENCIA COMUNITARIA (SOLO PUBLICACIONES APROBADAS/UTILES)
    // -------------------------------------------------------------------------
    final consejosUtiles = publicacionesComunidad
        .where(
          (p) =>
              !p.esOcultaPorModeracion &&
              !p.reportadaModeracion &&
              p.procedencia.esAptaParaRecomendacionComunitaria &&
              p.votosUtiles >= 2,
        )
        .toList()
      ..sort((a, b) => b.votosUtiles.compareTo(a.votosUtiles));

    final mismoMunicipio = consejosUtiles
        .where((p) => p.municipio.toLowerCase() == municipioActivo.toLowerCase())
        .toList();
    final seleccionado =
        mismoMunicipio.isNotEmpty ? mismoMunicipio.first : consejosUtiles.firstOrNull;

    if (seleccionado != null) {
      salida.add(
        RecomendacionRuralModel(
          id: 'comunidad-${seleccionado.id}',
          nivel: NivelRecomendacionRural.nivel2Comunidad,
          titulo: 'Consejo destacado en ${seleccionado.municipio}: ${seleccionado.titulo}',
          mensaje: seleccionado.solucionPropuesta,
          explicacion:
              'Seleccionado de Comunidad Rural (${seleccionado.procedencia.etiqueta}, ${seleccionado.votosUtiles} votos útiles, temporada ${seleccionado.temporada}).',
          fuente: '${seleccionado.autorAlias} · ${seleccionado.procedencia.etiqueta}',
          nivelConfianza: seleccionado.procedencia ==
                  ProcedenciaPublicacion.validadoProfesional
              ? 'Alta (validado por profesional)'
              : 'Referencial (consejo comunitario)',
          fechaActualizacionUtc: seleccionado.fechaUtc,
        ),
      );
    }

    // -------------------------------------------------------------------------
    // NIVEL 3: ANALÍTICA CONTEXTUAL (ESTRICTAMENTE BAJO CONSENTIMIENTO OPT-IN)
    // -------------------------------------------------------------------------
    if (consentimientoAnalitica && recursoActual != null) {
      final impactoDieselPorLitro = resumen.litrosProducidosMes > 0
          ? recursoActual.costoDieselTransporteBsMes / resumen.litrosProducidosMes
          : 0.0;
      salida.add(
        RecomendacionRuralModel(
          id: 'analitica-forraje-diesel',
          nivel: NivelRecomendacionRural.nivel3Analitica,
          titulo: 'Proyección integrada de forraje y transporte/diésel',
          mensaje:
              'Con ${recursoActual.diasReservaForraje} días de forraje y Bs ${recursoActual.costoDieselTransporteBsMes.toStringAsFixed(0)}/mes en transporte/diésel (${impactoDieselPorLitro > 0 ? 'Bs ${impactoDieselPorLitro.toStringAsFixed(2)}/L' : 'sin litros del mes aún'}), planifica compras grupales para reducir flete.',
          explicacion:
              'Estimación generada localmente bajo tu consentimiento opt-in cruzando volumen mensual, reserva de forraje y gasto de diésel/transporte. No se envían datos privados a servidores externos.',
          fuente: 'Analítica local autorizada (anónima)',
          nivelConfianza: 'Estimación algorítmica',
          fechaActualizacionUtc: ahora,
        ),
      );
    }

    return salida;
  }

  /// Catálogo normativo boliviano oficial (informativo, no sustituye SENASAG/INRA).
  static const List<RequisitoNormativoModel> catalogoNormativoBolivia = [
    RequisitoNormativoModel(
      documentoRequerido: 'Documentación de propiedad o tenencia agraria',
      autoridadCompetente: 'INRA (Instituto Nacional de Reforma Agraria)',
      fundamentoNormativo: 'Ley N.º 1715 y Ley N.º 3545 (Reconducción Agraria)',
      requisitosClave:
          'Título ejecutorial, certificado de saneamiento o documento de tenencia/función económico-social del predio productivo.',
      fechaConsulta: 'Dic 2026',
      enlaceOficial: 'https://gacetaoficialdebolivia.gob.bo/normas/vergratis_gob/21523',
      actividadesAplicables: [TipoActividadNormativa.productorPrimario],
    ),
    RequisitoNormativoModel(
      documentoRequerido: 'Registro Único Nacional de Sanidad Agropecuaria (RUNSA)',
      autoridadCompetente: 'SENASAG (Sistema Gran Paitití)',
      fundamentoNormativo: 'Ley N.º 830 y REGENSA (Capítulo 3.2)',
      requisitosClave:
          'Registro obligatorio del predio pecuario o establecimiento lechero vigente para habilitación sanitaria y movilización.',
      fechaConsulta: 'Dic 2026',
      enlaceOficial:
          'https://www.senasag.gob.bo/index.php/normativas-y-resoluciones/regensa-en-linea/465-capitulo-3-2-del-registro-unico-nacional-de-sanidad-agropecuaria-runsa',
      actividadesAplicables: [
        TipoActividadNormativa.productorPrimario,
        TipoActividadNormativa.centroAcopio,
        TipoActividadNormativa.establecimientoProcesamiento,
      ],
    ),
    RequisitoNormativoModel(
      documentoRequerido: 'Certificados de vacunación y trazabilidad animal',
      autoridadCompetente: 'SENASAG',
      fundamentoNormativo: 'Ley N.º 830 y REGENSA (Capítulo 3.16 Trazabilidad)',
      requisitosClave:
          'Registro vigente de campañas oficiales (fiebre aftosa u otras según zona) e identificación del ganado.',
      fechaConsulta: 'Dic 2026',
      enlaceOficial:
          'https://www.senasag.gob.bo/index.php/tramites-y-servicios/convocatorias/regensa-en-linea/479-capitulo-3-16-trazabilidad',
      actividadesAplicables: [TipoActividadNormativa.productorPrimario],
    ),
    RequisitoNormativoModel(
      documentoRequerido: 'Guía de Movimiento de Animales (GMA)',
      autoridadCompetente: 'SENASAG',
      fundamentoNormativo: 'Ley N.º 830 y REGENSA',
      requisitosClave:
          'RUNSA activo del predio de origen/destino y certificados de vacunación vigentes para traslado legal de ganado.',
      fechaConsulta: 'Dic 2026',
      enlaceOficial: 'https://www.senasag.gob.bo/images/areas_senasag/Ley_N_830.pdf',
      actividadesAplicables: [
        TipoActividadNormativa.productorPrimario,
        TipoActividadNormativa.transportista,
      ],
    ),
    RequisitoNormativoModel(
      documentoRequerido: 'Guía de Traslado de Leche y Derivados (GTLD)',
      autoridadCompetente: 'SENASAG — Jefatura Distrital',
      fundamentoNormativo: 'Ley N.º 830 (Tasas de servicios SENASAG) y normativa de inocuidad',
      requisitosClave:
          'Carta de solicitud, RUNSA/Registro Sanitario vigente del origen, placa de vehículo habilitado/isotérmico, detalle de lotes/volumen y depósito bancario de tasa oficial.',
      fechaConsulta: 'Dic 2026',
      enlaceOficial: 'https://www.senasag.gob.bo/images/areas_senasag/Ley_N_830.pdf',
      actividadesAplicables: [
        TipoActividadNormativa.centroAcopio,
        TipoActividadNormativa.transportista,
        TipoActividadNormativa.establecimientoProcesamiento,
      ],
      notaAclaratoria:
          'Aplica según jurisdicción y traslado interdepartamental/normativa vigente del SENASAG.',
    ),
    RequisitoNormativoModel(
      documentoRequerido: 'Registro Sanitario de Inocuidad Alimentaria (Centro de Acopio / Planta)',
      autoridadCompetente: 'SENASAG — Área de Inocuidad Alimentaria',
      fundamentoNormativo: 'Ley N.º 830 y Buenas Prácticas de Manufactura (BPM)',
      requisitosClave:
          'Habilitación de infraestructura, control de cadena de frío, higiene, etiquetado y trazabilidad de lotes para comercialización formal de lácteos.',
      fechaConsulta: 'Dic 2026',
      enlaceOficial: 'https://www.senasag.gob.bo/images/areas_senasag/Ley_N_830.pdf',
      actividadesAplicables: [
        TipoActividadNormativa.centroAcopio,
        TipoActividadNormativa.establecimientoProcesamiento,
      ],
      notaAclaratoria:
          'Nota sobre Proyecto de Ley N.º 267 «Mi Bolivia Lechera»: sancionado en la ALP y remitido al Órgano Ejecutivo en diciembre 2026; no se declara vigente ni reglamentado hasta su publicación oficial en Gaceta.',
    ),
  ];
}
