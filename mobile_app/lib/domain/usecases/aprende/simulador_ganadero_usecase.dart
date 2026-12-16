import '../../models/guia_aprendizaje_models.dart';

/// Catálogo offline de 14 guías prácticas, glosario técnico y simulador financiero
/// para el Perfil 4 («Aprende y comienza» — sin requerir datos cargados).
class SimuladorGanaderoUseCase {
  const SimuladorGanaderoUseCase._();

  static const String avisoVeterinarioObligatorio =
      'Aviso importante: Las orientaciones sobre sanidad, vacunación, partos o mastitis son de carácter informativo y preventivo; no sustituyen el diagnóstico ni la atención de un médico veterinario habilitado.';

  static ResultadoSimuladorInicio simularEmprendimiento({
    required int numeroAnimales,
    required int vacasEnProduccion,
    required double litrosPorVacaDia,
    required double precioVentaBsLitro,
    required double costoAlimentacionVacaDiaBs,
    required double otrosGastosMensualesBs,
    double costoCompraPorAnimalBs = 9500.0,
    double inversionInstalacionesBs = 12000.0,
  }) {
    final animalesSeguros = numeroAnimales < 1 ? 1 : numeroAnimales;
    final vacasSeguras = vacasEnProduccion.clamp(0, animalesSeguros);
    final litrosDia = vacasSeguras * (litrosPorVacaDia < 0 ? 0 : litrosPorVacaDia);
    final litrosMes = litrosDia * 30.0;

    final inversionInicial =
        (animalesSeguros * costoCompraPorAnimalBs) + inversionInstalacionesBs;
    final ingresosMes = litrosMes * (precioVentaBsLitro < 0 ? 0 : precioVentaBsLitro);

    // Las vacas secas o recría también consumen forraje (~65 % de una vaca en producción)
    final vacasNoProduccion = animalesSeguros - vacasSeguras;
    final gastoAlimentacionMes =
        (vacasSeguras * costoAlimentacionVacaDiaBs * 30.0) +
            (vacasNoProduccion * costoAlimentacionVacaDiaBs * 0.65 * 30.0);
    final gastosMes = gastoAlimentacionMes +
        (otrosGastosMensualesBs < 0 ? 0 : otrosGastosMensualesBs);
    final resultadoMes = ingresosMes - gastosMes;

    final costoPorLitro = litrosMes > 0 ? gastosMes / litrosMes : 0.0;
    final double? mesesEquilibrio =
        resultadoMes > 0 ? inversionInicial / resultadoMes : null;

    return ResultadoSimuladorInicio(
      inversionInicialEstimadaBs:
          double.parse(inversionInicial.toStringAsFixed(2)),
      litrosMensualesEstimados: double.parse(litrosMes.toStringAsFixed(1)),
      ingresosMensualesEstimadosBs:
          double.parse(ingresosMes.toStringAsFixed(2)),
      gastosMensualesEstimadosBs: double.parse(gastosMes.toStringAsFixed(2)),
      resultadoMensualEstimadoBs: double.parse(resultadoMes.toStringAsFixed(2)),
      costoPorLitroEstimadoBs: double.parse(costoPorLitro.toStringAsFixed(2)),
      mesesPuntoEquilibrio: mesesEquilibrio == null
          ? null
          : double.parse(mesesEquilibrio.toStringAsFixed(1)),
    );
  }

  static const List<GuiaGanaderaModel> guiasPracticas = [
    GuiaGanaderaModel(
      numero: 1,
      titulo: 'Cómo comenzar una pequeña explotación lechera',
      categoria: 'Inicio y Planificación',
      resumen:
          'Antes de comprar vacas, asegure agua limpia, reserva de forraje para época seca en Tarija y un comprador o canal de venta confirmado.',
      pasosClave: [
        'Defina el tamaño inicial (3 a 6 vacas para aprender el manejo sin sobreendeudarse).',
        'Asegure al menos 6 meses de forraje (alfalfa, chala o ensilaje de maíz) antes de traer animales.',
        'Confirme si entregará a acopiador/planta (PIL, PROLAC, EBA) o transformará en quesería local.',
        'Lleve registro diario de litros y gastos desde el primer día para conocer su costo por litro.',
      ],
      fuenteReferencial: 'FAO — Manual de Buenas Prácticas en Explotaciones Lecheras / Contexto Tarija',
      fechaRevision: 'Dic 2026',
    ),
    GuiaGanaderaModel(
      numero: 2,
      titulo: 'Cómo elegir ganado lechero sano',
      categoria: 'Inicio y Planificación',
      resumen:
          'Revise ubre simétrica, pezones sanos, patas firmes, condición corporal y verifique antecedentes sanitarios antes de comprar.',
      pasosClave: [
        'Observe el ordeño en vivo y realice prueba rápida de mastitis (CMT) en los 4 cuartos.',
        'Revise certificados sanitarios locales (fiebre aftosa, brucelosis) y estado de dientes.',
        'Evite animales con ubres caídas, cuartos duros o historial desconocido de abortos.',
      ],
      fuenteReferencial: 'SENASAG Bolivia — Lineamientos de sanidad y movimiento animal',
      fechaRevision: 'Dic 2026',
      esContenidoSanitario: true,
    ),
    GuiaGanaderaModel(
      numero: 3,
      titulo: 'Diferencias entre razas lecheras en Tarija',
      categoria: 'Hato y Genética',
      resumen:
          'Cada raza aporta volumen o sólidos distintos según el clima, altitud y disponibilidad de forraje en el Valle Central.',
      pasosClave: [
        'Holstein: mayor volumen de litros diarios; exige buena alimentación, sombra y control de calor.',
        'Jersey: menor tamaño y mayor porcentaje de grasa/proteína; excelente rendimiento para quesería.',
        'Pardo Suizo: buena rusticidad, longevidad y calidad de caseína para queso criollo/maduro.',
        'Criollo Tarijeño y cruces: alta resistencia al clima y parásitos con menor costo de mantenimiento.',
      ],
      fuenteReferencial: 'INIAF / Manual Técnico Ganadería Lechera Boliviana',
      fechaRevision: 'Dic 2026',
    ),
    GuiaGanaderaModel(
      numero: 4,
      titulo: 'Alimentación y nutrición del hato',
      categoria: 'Nutrición',
      resumen:
          'La alimentación representa entre 55 % y 70 % del costo del litro de leche; equilibrar forraje y concentrado define la rentabilidad.',
      pasosClave: [
        'Base la dieta en forraje de calidad (alfalfa, avena forrajera, silo de maíz) y suplemente según producción.',
        'Provea sales minerales específicas para vacas lecheras a libre consumo.',
        'Divida la ración en al menos dos entregas diarias y evite cambios bruscos de alimento.',
      ],
      fuenteReferencial: 'FAO — Nutrición y alimentación de bovinos lecheros',
      fechaRevision: 'Dic 2026',
    ),
    GuiaGanaderaModel(
      numero: 5,
      titulo: 'Instalaciones básicas y bienestar animal',
      categoria: 'Infraestructura',
      resumen:
          'No necesita instalaciones costosas, pero sí un piso firme, techo contra sol/lluvia, comederos limpios y manga de manejo.',
      pasosClave: [
        'Separe el área de ordeño del corral de descanso para reducir contaminación de la ubre.',
        'Asegure sombra suficiente y ventilación, especialmente en tardes cálidas de San Lorenzo y Cercado.',
        'Mantenga un drenaje simple para evitar barro acumulado y problemas de pezuñas.',
      ],
      fuenteReferencial: 'FAO / IDF — Guía de Buenas Prácticas en Explotaciones Lecheras',
      fechaRevision: 'Dic 2026',
    ),
    GuiaGanaderaModel(
      numero: 6,
      titulo: 'Ordeño higiénico paso a paso',
      categoria: 'Calidad de Leche',
      resumen:
          'La calidad de la leche se protege en los 15 minutos del ordeño y enfriamiento inmediato.',
      pasosClave: [
        'Lávese manos y use ropa limpia; despunte los primeros chorros en taza de fondo oscuro.',
        'Limpie y seque cada pezón con toalla individual limpia (evite ordeñar con ubre mojada).',
        'Utilice baldes y bidones de acero inoxidable o aluminio sanitario; enfríe la leche cuanto antes.',
        'Aplique sellador de pezones al finalizar y mantenga a la vaca de pie 30 minutos comiendo.',
      ],
      fuenteReferencial: 'IBNORCA / Codex Alimentarius — Higiene de la leche cruda',
      fechaRevision: 'Dic 2026',
    ),
    GuiaGanaderaModel(
      numero: 7,
      titulo: 'Manejo del agua en la finca',
      categoria: 'Nutrición',
      resumen:
          'Una vaca en producción bebe entre 60 y 100 litros de agua limpia al día; sin agua suficiente baja inmediatamente la leche.',
      pasosClave: [
        'Garantice bebederos accesibles tras cada ordeño con agua fresca y sin algas ni estiércol.',
        'Limpie bebederos al menos dos veces por semana y use agua potable para lavar utensilios de ordeño.',
      ],
      fuenteReferencial: 'FAO — Manejo de agua en sistemas lecheros',
      fechaRevision: 'Dic 2026',
    ),
    GuiaGanaderaModel(
      numero: 8,
      titulo: 'Sanidad preventiva y calendario',
      categoria: 'Sanidad',
      resumen:
          'Prevenir enfermedades cuesta una fracción de tratar un brote y evita días de leche descartada por antibióticos.',
      pasosClave: [
        'Cumpla el calendario oficial local de vacunación (fiebre aftosa, rabia, clostridiosis según zona).',
        'Registre cada desparasitación y respete estrictamente los días de retiro de antibióticos antes de vender leche.',
        'Aísle todo animal recién comprado durante 15 a 21 días antes de juntarlo con el hato.',
      ],
      fuenteReferencial: 'SENASAG Bolivia — Programa Nacional de Sanidad Animal',
      fechaRevision: 'Dic 2026',
      esContenidoSanitario: true,
    ),
    GuiaGanaderaModel(
      numero: 9,
      titulo: 'Mastitis y señales de alerta temprana',
      categoria: 'Sanidad',
      resumen:
          'La mastitis subclínica reduce producción sin signos visibles y puede causar rechazo por prueba de alcohol o acidez.',
      pasosClave: [
        'Vigile grumos en el despunte, inflamación, calor en la ubre o dolor al tocar el pezón.',
        'Aplique prueba California Mastitis Test (CMT) periódicamente y registre el cuarto afectado.',
        'Ordeñe al final a las vacas sospechosas y consulte a un veterinario para el protocolo de tratamiento.',
      ],
      fuenteReferencial: 'FAO — Control de mastitis bovina en pequeños hatos',
      fechaRevision: 'Dic 2026',
      esContenidoSanitario: true,
    ),
    GuiaGanaderaModel(
      numero: 10,
      titulo: 'Reproducción, celo y manejo de partos',
      categoria: 'Reproducción',
      resumen:
          'Un parto por vaca al año mantiene el flujo constante de leche y la reposición de vaquillas.',
      pasosClave: [
        'Registre fechas de celo, servicio/inseminación y fecha probable de parto (aprox. 283 días).',
        'Seque la vaca 60 días antes del parto para que recupere condición y regenere la ubre.',
        'Asegure que el ternero tome calostro de buena calidad dentro de las primeras 4 horas de vida.',
      ],
      fuenteReferencial: 'Manual Técnico de Manejo Reproductivo Bovino — INIAF',
      fechaRevision: 'Dic 2026',
      esContenidoSanitario: true,
    ),
    GuiaGanaderaModel(
      numero: 11,
      titulo: 'Costos iniciales y capital de trabajo',
      categoria: 'Finanzas',
      resumen:
          'Además del precio de las vacas, reserve capital para 60 a 90 días de alimentación y posibles demoras en cobros.',
      pasosClave: [
        'Separe inversión fija (animales, bidones, corral) del gasto mensual operativo (forraje, balanceado, sanidad).',
        'Prevea liquidez ante demoras de liquidación de compradores institucionales o plantas.',
      ],
      fuenteReferencial: 'Análisis cadena lechera Tarija (2024–2026)',
      fechaRevision: 'Dic 2026',
    ),
    GuiaGanaderaModel(
      numero: 12,
      titulo: 'Cálculo de rentabilidad y costo por litro',
      categoria: 'Finanzas',
      resumen:
          'Divida el total de gastos registrados del mes entre los litros reales producidos para saber si gana o pierde por litro.',
      pasosClave: [
        'Incluya alimento, forraje, sanidad, mano de obra y transporte; no omita gastos pequeños frecuentes.',
        'Compare su costo real (Bs/L) contra la tarifa pactada por su comprador antes de comprometer volumen.',
      ],
      fuenteReferencial: 'Gestión económica agropecuaria — FAO',
      fechaRevision: 'Dic 2026',
    ),
    GuiaGanaderaModel(
      numero: 13,
      titulo: 'Comercialización de leche y control de cobros',
      categoria: 'Comercialización',
      resumen:
          'Exija comprobante de cada entrega, conozca las reglas de descuento de su comprador y registre cada abono recibido.',
      pasosClave: [
        'Verifique litros, temperatura y criterios de calidad en el momento de la entrega.',
        'Confirme precio pactado, periodicidad de liquidación y lleve control de antigüedad de saldos pendientes.',
        'Diversifique riesgo evaluando entrega a planta y venta o transformación local cuando convenga.',
      ],
      fuenteReferencial: 'Experiencia asociativa de productores de San Lorenzo y Cercado (Tarija)',
      fechaRevision: 'Dic 2026',
    ),
    GuiaGanaderaModel(
      numero: 14,
      titulo: 'Elaboración artesanal de derivados (queso, yogurt y dulce)',
      categoria: 'Quesería',
      resumen:
          'Transformar excedentes o leche apta permite capturar mayor margen, siempre midiendo rendimiento real, insumos y mermas.',
      pasosClave: [
        'Mida con exactitud los litros ingresados y los kilos/litros obtenidos en cada lote (el rendimiento varía por raza y estación).',
        'Incluya en el costo unitario la leche, cuajo/cultivos, sal, envases, gas/energía, mano de obra y mermas.',
        'Mantenga higiene estricta, pasteurización cuando aplique y cadena de frío del producto terminado.',
      ],
      fuenteReferencial: 'FAO — Procesamiento artesanal de lácteos para pequeños productores',
      fechaRevision: 'Dic 2026',
    ),
  ];

  static const List<TerminoGlosarioModel> glosario = [
    TerminoGlosarioModel(
      termino: 'Acidez titulable (°Dornic)',
      definicion:
          'Medida de ácido láctico en la leche. Un aumento indica proliferación bacteriana por falta de frío o demora.',
      ejemploEnCampo:
          'La planta revisa acidez además de temperatura antes de aceptar una cisterna.',
    ),
    TerminoGlosarioModel(
      termino: 'Calostro',
      definicion:
          'Primera secreción tras el parto, rica en anticuerpos esenciales para el ternero. No debe mezclarse con leche de venta.',
      ejemploEnCampo:
          'Se ordeña aparte durante los primeros 4 a 5 días postparto.',
    ),
    TerminoGlosarioModel(
      termino: 'CMT (California Mastitis Test)',
      definicion:
          'Prueba rápida en paleta que detecta mastitis subclínica evaluando células somáticas mediante gelificación.',
      ejemploEnCampo:
          'Se realiza por cuarto para detectar infección antes de que haya grumos visibles.',
    ),
    TerminoGlosarioModel(
      termino: 'Costo por litro (Bs/L)',
      definicion:
          'Total de gastos de explotación en un período dividido entre los litros producidos en ese mismo período.',
      ejemploEnCampo:
          'Si gastó Bs 4.800 en el mes y produjo 1.200 L, su costo real es Bs 4,00/L.',
    ),
    TerminoGlosarioModel(
      termino: 'Cuajada',
      definicion:
          'Masa sólida formada al coagular la caseína de la leche con cuajo o fermentos para fabricar queso.',
      ejemploEnCampo:
          'El corte uniforme de la cuajada mejora el rendimiento y reduce pérdidas en el suero.',
    ),
    TerminoGlosarioModel(
      termino: 'Densidad lactométrica',
      definicion:
          'Relación masa/volumen de la leche (referencia habitual 1,028–1,033 g/mL a 15 °C) usada para detectar aguado.',
      ejemploEnCampo:
          'Una densidad baja alerta posible dilución con agua y puede motivar rechazo.',
    ),
    TerminoGlosarioModel(
      termino: 'Despunte',
      definicion:
          'Extracción manual de los primeros 2 o 3 chorros de cada pezón sobre taza oscura antes del ordeño.',
      ejemploEnCampo:
          'Permite detectar mastitis clínica a tiempo y reduce carga bacteriana inicial.',
    ),
    TerminoGlosarioModel(
      termino: 'Días de retiro',
      definicion:
          'Tiempo obligatorio tras aplicar antibióticos durante el cual la leche no puede enviarse a consumo ni planta.',
      ejemploEnCampo:
          'Un solo bidón con antibiótico puede arruinar toda la cisterna y impedir la fermentación del queso/yogurt.',
    ),
    TerminoGlosarioModel(
      termino: 'Ensilaje (Silo)',
      definicion:
          'Forraje picado (como maíz o sorgo) conservado por fermentación sin aire para alimentar vacas en época seca.',
      ejemploEnCampo:
          'Evita caídas bruscas de leche entre junio y septiembre en Tarija.',
    ),
    TerminoGlosarioModel(
      termino: 'Liquidación de leche',
      definicion:
          'Documento o cierre donde el comprador detalla litros recibidos, precio pactado, descuentos y monto final a pagar.',
      ejemploEnCampo:
          'Se registra primero como pendiente y cambia a pagada solo al confirmar el abono real.',
    ),
    TerminoGlosarioModel(
      termino: 'Mastitis',
      definicion:
          'Inflamación de la glándula mamaria (clínica o subclínica) que reduce volumen y deteriora calidad de la leche.',
      ejemploEnCampo:
          'Requiere seguimiento veterinario y registro por animal en el módulo de Hato.',
    ),
    TerminoGlosarioModel(
      termino: 'Merma de quesería',
      definicion:
          'Pérdida de peso o unidades durante prensado, maduración, corte o manipulación en taller.',
      ejemploEnCampo:
          'Restar la merma permite calcular el costo unitario real sobre producto vendible.',
    ),
    TerminoGlosarioModel(
      termino: 'Prueba de alcohol 72°',
      definicion:
          'Mezcla rápida de leche con alcohol etílico para evaluar estabilidad térmica de proteínas antes de pasteurizar.',
      ejemploEnCampo:
          'Si la muestra coagula (se corta), la leche no soporta tratamiento UHT en planta.',
    ),
    TerminoGlosarioModel(
      termino: 'Rendimiento quesero (L/kg)',
      definicion:
          'Cantidad de litros de leche necesarios para producir 1 kilogramo de queso.',
      ejemploEnCampo:
          'Varía según raza y época del año (ej. 8 a 10 L/kg); debe medirse en cada lote.',
    ),
    TerminoGlosarioModel(
      termino: 'Sólidos totales',
      definicion:
          'Suma de grasa, proteína, lactosa y minerales contenidos en la leche; determinan el rendimiento en quesería.',
      ejemploEnCampo:
          'Leche de vacas Jersey suele presentar mayores sólidos que Holstein pura.',
    ),
    TerminoGlosarioModel(
      termino: 'Suero (Lactosuero)',
      definicion:
          'Líquido remanente tras separar la cuajada; puede aprovecharse para ricota o alimentación porcina.',
      ejemploEnCampo:
          'De 100 L de leche para queso quedan aprox. 80–85 L de suero aprovechable.',
    ),
    TerminoGlosarioModel(
      termino: 'Vaca en ordeño',
      definicion:
          'Hembra bovina en etapa de lactancia produciendo leche actualmente.',
      ejemploEnCampo:
          'Dividir litros diarios entre vacas en ordeño muestra el promedio productivo del hato.',
    ),
    TerminoGlosarioModel(
      termino: 'Vaca seca',
      definicion:
          'Vaca gestante en descanso productivo (aprox. 60 días previos al parto) para recuperar ubre y reservas.',
      ejemploEnCampo:
          'Sigue generando gasto de alimento aunque no produzca litros durante esos dos meses.',
    ),
  ];
}
