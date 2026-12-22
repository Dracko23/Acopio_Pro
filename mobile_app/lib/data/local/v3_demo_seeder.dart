import 'dart:convert';

import 'package:drift/drift.dart';

import 'app_database.dart';
import 'database_seeder.dart';

/// Siembra datos demostrativos claramente marcados (`es_demo = 1`) para los
/// 4 perfiles de LactoRuta Tarija y el catálogo configurable de compradores.
class V3DemoSeeder {
  V3DemoSeeder._();

  static const compEbaId = 'comp-eba-san-lorenzo';
  static const compPilId = 'comp-pil-tarija';
  static const compProlacId = 'comp-prolac-tarija';
  static const compQueseriaId = 'comp-queseria-local';
  static const compVentaDirectaId = 'comp-venta-directa';

  static Future<void> seedSiVacio(AppDatabase db) async {
    await _asegurarPerfilPorDefecto(db);
    await _asegurarCompradores(db);

    final modoRow = await db
        .customSelect(
            "SELECT modo_operacion FROM perfiles_usuario WHERE id = 'default'")
        .getSingleOrNull();
    final modo = modoRow?.read<String>('modo_operacion') ?? 'demo';
    if (modo == 'real') return;

    final ordenosCount = await db
        .customSelect('SELECT COUNT(*) AS c FROM registros_ordeno')
        .getSingle();
    if (ordenosCount.read<int>('c') == 0) {
      await sembrarDatosDemoOperativos(db);
    } else {
      final comCount = await db
          .customSelect('SELECT COUNT(*) AS c FROM comunidad_publicaciones')
          .getSingle();
      if (comCount.read<int>('c') == 0) {
        await sembrarDatosDemoEcosistemaV4(db);
      }
    }
  }

  static Future<void> _asegurarPerfilPorDefecto(AppDatabase db) async {
    await db.customInsert(
      'INSERT OR IGNORE INTO perfiles_usuario '
      '(id, perfil_activo, modo_operacion, productor_activo_id, actualizado_ms) '
      'VALUES (?, ?, ?, ?, ?)',
      variables: [
        Variable.withString('default'),
        Variable.withString('productor'),
        Variable.withString('demo'),
        Variable.withString(DatabaseSeeder.prodJuanCarlosId),
        Variable.withInt(DateTime.now().toUtc().millisecondsSinceEpoch),
      ],
    );
  }

  static Future<void> _asegurarCompradores(AppDatabase db) async {
    final existentes = await db
        .customSelect('SELECT COUNT(*) AS c FROM catalogo_compradores_tarifas')
        .getSingle();
    if (existentes.read<int>('c') > 0) return;

    const nota =
        'Valor y criterios configurables de referencia. Validar precio vigente y reglamento directamente con el comprador.';

    final compradores = <(String, String, double, List<String>)>[
      (
        compEbaId,
        'EBA San Lorenzo',
        3.80,
        [
          'Temperatura verificada al recibo',
          'Prueba de alcohol 72° negativa',
          'Acidez y densidad dentro de rango',
          'Sin residuos de antibióticos',
          'Envase sanitario limpio',
        ],
      ),
      (
        compPilId,
        'PIL Tarija',
        3.95,
        [
          'Cadena de frío verificada',
          'Prueba de alcohol 72° negativa',
          'Control de densidad lactométrica',
          'Libre de antibióticos y contaminantes',
          'Higiene de bidón/tanque',
        ],
      ),
      (
        compProlacId,
        'PROLAC',
        3.90,
        [
          'Temperatura al recibo',
          'Prueba de alcohol 72° negativa',
          'Control organoléptico (olor/color)',
          'Envase grado alimentario',
        ],
      ),
      (
        compQueseriaId,
        'Quesería Local',
        3.70,
        [
          'Leche fresca del día sin cortes',
          'Prueba de alcohol / acidez apta para cuajo',
          'Libre de antibióticos (crítico para fermento)',
        ],
      ),
      (
        compVentaDirectaId,
        'Venta Directa / Otro',
        4.50,
        [
          'Ordeño higiénico del día',
          'Recipiente lavado y desinfectado',
        ],
      ),
    ];

    for (final c in compradores) {
      await db.customInsert(
        'INSERT OR IGNORE INTO catalogo_compradores_tarifas '
        '(id, nombre, tarifa_referencia_bs, criterios_calidad, nota_validacion, activo, es_demo) '
        'VALUES (?, ?, ?, ?, ?, 1, 0)',
        variables: [
          Variable.withString(c.$1),
          Variable.withString(c.$2),
          Variable.withReal(c.$3),
          Variable.withString(jsonEncode(c.$4)),
          Variable.withString(nota),
        ],
      );
    }
  }

  static Future<void> sembrarDatosDemoOperativos(AppDatabase db) async {
    await _asegurarCompradores(db);
    final prodId = DatabaseSeeder.prodJuanCarlosId;
    final ahora = DateTime.now().toUtc();
    final hoyManana = DateTime.utc(ahora.year, ahora.month, ahora.day, 10, 0);
    final hoyTarde = DateTime.utc(ahora.year, ahora.month, ahora.day, 20, 0);
    final ayerManana = hoyManana.subtract(const Duration(days: 1));
    final hace18Dias = hoyManana.subtract(const Duration(days: 18));
    final hace5Dias = hoyManana.subtract(const Duration(days: 5));

    // 1) Animales del hato [DEMO]
    final animales =
        <(String, String, String, String, int, String, double?, int, String)>[
      (
        'demo-ani-001',
        'TJ-H-01',
        'Estrella',
        'Holstein',
        4 * 365,
        'EN_ORDENO',
        16.5,
        2,
        '[DEMO] Alta producción en ordeño de mañana y tarde',
      ),
      (
        'demo-ani-002',
        'TJ-H-02',
        'Canela',
        'Jersey',
        3 * 365 + 120,
        'EN_ORDENO',
        12.0,
        2,
        '[DEMO] Excelente rendimiento en sólidos para quesería',
      ),
      (
        'demo-ani-003',
        'TJ-H-03',
        'Paloma',
        'Pardo Suizo',
        5 * 365,
        'SECA',
        null,
        3,
        '[DEMO] En período seco previo al próximo parto',
      ),
      (
        'demo-ani-004',
        'TJ-H-04',
        'Churquita',
        'Criollo',
        14 * 30,
        'TERNERA_VAQUILLA',
        null,
        0,
        '[DEMO] Vaquilla de reposición en crecimiento',
      ),
    ];

    for (final a in animales) {
      await db.customInsert(
        'INSERT OR IGNORE INTO animales_hato '
        '(id, productor_id, codigo_identificacion, nombre, raza, fecha_nacimiento_utc, estado_productivo, produccion_individual_litros, total_partos, notas, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)',
        variables: [
          Variable.withString(a.$1),
          Variable.withString(prodId),
          Variable.withString(a.$2),
          Variable.withString(a.$3),
          Variable.withString(a.$4),
          Variable.withInt(
              ahora.subtract(Duration(days: a.$5)).millisecondsSinceEpoch),
          Variable.withString(a.$6),
          a.$7 == null
              ? const Variable<Object>(null)
              : Variable.withReal(a.$7!),
          Variable.withInt(a.$8),
          Variable.withString(a.$9),
        ],
      );
    }

    // 2) Eventos sanitarios y próximas actividades [DEMO]
    final eventos =
        <(String, String, String, DateTime, DateTime?, String, int)>[
      (
        'demo-ev-001',
        'demo-ani-001',
        'VACUNACION',
        ahora.subtract(const Duration(days: 20)),
        ahora.add(const Duration(days: 5)),
        '[DEMO] Refuerzo fiebre aftosa — confirmar lote con veterinario zonal',
        1,
      ),
      (
        'demo-ev-002',
        'demo-ani-002',
        'MASTITIS_CMT',
        ahora.subtract(const Duration(days: 4)),
        ahora.add(const Duration(days: 10)),
        '[DEMO] Control preventivo CMT en 4 cuartos: resultado negativo',
        1,
      ),
      (
        'demo-ev-003',
        'demo-ani-003',
        'PARTO',
        ahora.subtract(const Duration(days: 1)),
        ahora.add(const Duration(days: 14)),
        '[DEMO] Preparación de corral de parto para vaca seca Paloma',
        0,
      ),
    ];

    for (final ev in eventos) {
      await db.customInsert(
        'INSERT OR IGNORE INTO eventos_sanitarios '
        '(id, animal_id, productor_id, tipo, fecha_utc, proximo_evento_utc, descripcion, realizado, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1)',
        variables: [
          Variable.withString(ev.$1),
          Variable.withString(ev.$2),
          Variable.withString(prodId),
          Variable.withString(ev.$3),
          Variable.withInt(ev.$4.millisecondsSinceEpoch),
          ev.$5 == null
              ? const Variable<Object>(null)
              : Variable.withInt(ev.$5!.millisecondsSinceEpoch),
          Variable.withString(ev.$6),
          Variable.withInt(ev.$7),
        ],
      );
    }

    // 3) Registros de ordeño diario [DEMO]
    final ordenos = <(String, DateTime, String, double, int, String, String)>[
      (
        'demo-ord-001',
        hoyManana,
        'MANANA',
        86.0,
        12,
        'ENTREGA_PLANTA',
        '[DEMO] Ordeño madrugada entregado a ruta'
      ),
      (
        'demo-ord-002',
        hoyTarde,
        'TARDE',
        28.0,
        12,
        'QUESERIA_PROPIA',
        '[DEMO] Reservado para queso criollo familiar'
      ),
      (
        'demo-ord-003',
        hoyTarde,
        'TARDE',
        6.0,
        12,
        'CONSUMO_TERNEROS',
        '[DEMO] Leche para recría de terneros'
      ),
      (
        'demo-ord-004',
        ayerManana,
        'MANANA',
        92.0,
        12,
        'ENTREGA_PLANTA',
        '[DEMO] Ordeño día anterior'
      ),
    ];
    for (final o in ordenos) {
      await db.customInsert(
        'INSERT OR IGNORE INTO registros_ordeno '
        '(id, productor_id, fecha_utc, turno, litros, vacas_en_ordeno, destino, observaciones, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1)',
        variables: [
          Variable.withString(o.$1),
          Variable.withString(prodId),
          Variable.withInt(o.$2.millisecondsSinceEpoch),
          Variable.withString(o.$3),
          Variable.withReal(o.$4),
          Variable.withInt(o.$5),
          Variable.withString(o.$6),
          Variable.withString(o.$7),
        ],
      );
    }

    // 4) Gastos ganaderos registrados [DEMO]
    final gastos = <(String, DateTime, String, String, double)>[
      (
        'demo-gas-001',
        ahora.subtract(const Duration(days: 2)),
        'ALIMENTO_BALANCEADO',
        '[DEMO] 2 quintales balanceado lechero',
        340.0
      ),
      (
        'demo-gas-002',
        ahora.subtract(const Duration(days: 3)),
        'FORRAJE',
        '[DEMO] Carga de alfalfa verde / chala',
        220.0
      ),
      (
        'demo-gas-003',
        ahora.subtract(const Duration(days: 5)),
        'MEDICAMENTOS',
        '[DEMO] Sales minerales y sellador de pezones',
        95.0
      ),
      (
        'demo-gas-004',
        ahora.subtract(const Duration(days: 1)),
        'TRANSPORTE',
        '[DEMO] Flete de insumos desde San Lorenzo',
        65.0
      ),
    ];
    for (final g in gastos) {
      await db.customInsert(
        'INSERT OR IGNORE INTO gastos_ganaderos '
        '(id, productor_id, fecha_utc, categoria, descripcion, monto_bs, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, 1)',
        variables: [
          Variable.withString(g.$1),
          Variable.withString(prodId),
          Variable.withInt(g.$2.millisecondsSinceEpoch),
          Variable.withString(g.$3),
          Variable.withString(g.$4),
          Variable.withReal(g.$5),
        ],
      );
    }

    // 5) Liquidaciones y movimientos de pago auditables [DEMO]
    await db.customInsert(
      'INSERT OR IGNORE INTO liquidaciones_entregas '
      '(id, entrega_id, productor_id, comprador_id, comprador_nombre, fecha_entrega_utc, litros, precio_pactado_bs, descuentos_bs, total_esperado_bs, estado, comprobante_local, observaciones, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)',
      variables: [
        Variable.withString('demo-liq-001'),
        Variable.withString(DatabaseSeeder.entrega1Id),
        Variable.withString(prodId),
        Variable.withString(compEbaId),
        Variable.withString('EBA San Lorenzo'),
        Variable.withInt(hace18Dias.millisecondsSinceEpoch),
        Variable.withReal(320.0),
        Variable.withReal(3.80),
        Variable.withReal(0.0),
        Variable.withReal(1216.0),
        Variable.withString('LIQUIDADO'),
        Variable.withString('COMP-EBA-DEMO-01'),
        Variable.withString('[DEMO] Quincena anterior pendiente de desembolso'),
      ],
    );

    await db.customInsert(
      'INSERT OR IGNORE INTO liquidaciones_entregas '
      '(id, entrega_id, productor_id, comprador_id, comprador_nombre, fecha_entrega_utc, litros, precio_pactado_bs, descuentos_bs, total_esperado_bs, estado, comprobante_local, observaciones, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)',
      variables: [
        Variable.withString('demo-liq-002'),
        Variable.withString(DatabaseSeeder.entrega2Id),
        Variable.withString(prodId),
        Variable.withString(compPilId),
        Variable.withString('PIL Tarija'),
        Variable.withInt(hace5Dias.millisecondsSinceEpoch),
        Variable.withReal(210.0),
        Variable.withReal(3.95),
        Variable.withReal(15.0),
        Variable.withReal(814.5),
        Variable.withString('PAGADO_PARCIAL'),
        Variable.withString('COMP-PIL-DEMO-02'),
        Variable.withString(
            '[DEMO] Entrega quincenal con adelanto parcial registrado'),
      ],
    );

    await db.customInsert(
      'INSERT OR IGNORE INTO movimientos_pago '
      '(id, liquidacion_id, fecha_pago_utc, monto_bs, metodo_pago, referencia_comprobante, registrado_por_perfil, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, 1)',
      variables: [
        Variable.withString('demo-mov-001'),
        Variable.withString('demo-liq-002'),
        Variable.withInt(
            ahora.subtract(const Duration(days: 2)).millisecondsSinceEpoch),
        Variable.withReal(450.0),
        Variable.withString('Transferencia bancaria'),
        Variable.withString('REC-PIL-4402'),
        Variable.withString('planta_queseria'),
      ],
    );

    // 6) Elaboración artesanal de quesería con mermas e inventario [DEMO]
    await db.customInsert(
      'INSERT OR IGNORE INTO elaboraciones_queseria '
      '(id, fecha_utc, producto, litros_leche_usados, cantidad_obtenida, unidad, costo_leche_bs, costo_cuajo_cultivos_bs, costo_sal_ingredientes_bs, costo_envases_bs, costo_mano_obra_bs, costo_energia_gas_bs, mermas_cantidad, inventario_disponible, precio_venta_unitario_bs, rendimiento_configurado, notas, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)',
      variables: [
        Variable.withString('demo-elab-001'),
        Variable.withInt(
            ahora.subtract(const Duration(days: 1)).millisecondsSinceEpoch),
        Variable.withString('QUESO_CRIOLLO'),
        Variable.withReal(90.0),
        Variable.withReal(10.2),
        Variable.withString('kg'),
        Variable.withReal(333.0),
        Variable.withReal(14.0),
        Variable.withReal(11.0),
        Variable.withReal(15.0),
        Variable.withReal(45.0),
        Variable.withReal(18.0),
        Variable.withReal(0.4),
        Variable.withReal(7.8),
        Variable.withReal(44.0),
        Variable.withReal(8.8),
        Variable.withString(
            '[DEMO] Lote queso criollo prensado — leche de fincas Erquis/Canasmoro'),
      ],
    );

    await sembrarDatosDemoEcosistemaV4(db);
  }

  /// Siembra datos demostrativos (`es_demo = 1`) de los 4 pilares V4:
  /// Comunidad Rural, Territorio/Recursos/Sequía, Documentos Normativos y
  /// Preferencias del Asistente (Opt-in desactivado por defecto).
  static Future<void> sembrarDatosDemoEcosistemaV4(AppDatabase db) async {
    final prodId = DatabaseSeeder.prodJuanCarlosId;
    final ahora = DateTime.now().toUtc();

    await db.customInsert(
      'INSERT OR IGNORE INTO preferencias_asistente (id, consentimiento_analitica, actualizado_ms) '
      'VALUES (?, 0, ?)',
      variables: [
        Variable.withString('default'),
        Variable.withInt(ahora.millisecondsSinceEpoch),
      ],
    );

    // 1) Comunidad Rural [DEMO] con distintas procedencias
    final publicaciones = <(
      String,
      String,
      String,
      String,
      String,
      String,
      String,
      String,
      String,
      String,
      String,
      String,
      String,
      String,
      int,
      int,
    )>[
      (
        'demo-com-001',
        'Silo de bolsa de maíz forrajero para enfrentar estiaje en San Lorenzo',
        'San Lorenzo',
        'Rancho Norte',
        'PASTURAS_FORRAJE',
        'Lechería familiar',
        'Bovino',
        'Holstein',
        'Estiaje / Sequía',
        'Escasez de alfalfa verde y caída de caudal en atajados entre agosto y diciembre.',
        'Ensilar chala de maíz picada en bolsas gruesas compactadas y mezclar con ración mineral para mantener estabilidad en vacas de ordeño.',
        'Redujo la caída diaria de leche de 30 % a menos del 10 % durante 45 días sin lluvias.',
        'Productor San Lorenzo #14',
        'CONSEJO_COMUNITARIO',
        6,
        1,
      ),
      (
        'demo-com-002',
        'Enfriamiento rápido en batea de agua fresca antes de la ruta de madrugada',
        'Cercado',
        'Tolomosa',
        'CALIDAD_LECHE',
        'Lechería semi-intensiva',
        'Bovino',
        'Holstein / Jersey',
        'Verano / Calor',
        'Rechazos por acidez alta y prueba de alcohol 72° positiva cuando el camión tarda en llegar.',
        'Colar la leche al terminar el ordeño y sumergir el bidón limpio en batea con agua renovada bajo sombra antes de entregar al recolector.',
        'Cero rechazos por prueba de alcohol durante 3 semanas consecutivas.',
        'Téc. Zoot. Valle Central',
        'VALIDADO_PROFESIONAL',
        8,
        1,
      ),
      (
        'demo-com-003',
        'Compra grupal de balanceado para bajar el impacto del diésel en flete',
        'Padcaya',
        'Rosillas',
        'COSTOS_COMERCIALIZACION',
        'Lechería familiar',
        'Bovino',
        'Criollo / Cruce',
        'Todo el año',
        'El flete individual por cada quintal subió fuerte por la escasez de diésel.',
        'Nos organizamos entre 6 vecinos de la comunidad para traer balanceado y sal mineral en un solo camión quincenal.',
        'Bajamos Bs 18 por quintal en transporte respecto a viajes individuales.',
        'Finca Valle Sur #07',
        'EXPERIENCIA_PERSONAL',
        4,
        0,
      ),
      (
        'demo-com-004',
        'Pasos verificados para mantener RUNSA y solicitud de GTLD al día',
        'San Lorenzo',
        'Erquis',
        'TRAMITES_DOCUMENTACION',
        'Centro de acopio / Productor',
        'Bovino',
        'Mixto',
        'Todo el año',
        'Demoras en traslados de leche y derivados por documentos vencidos o incompletos.',
        'Mantener actualizado el RUNSA en el Sistema Gran Paitití del SENASAG, conservar boletas de vacunación vigentes y verificar placa habilitada antes de tramitar GTLD.',
        'Evita observaciones y demoras en controles sanitarios distritales.',
        'Guía Normativa SENASAG (Ref.)',
        'INFORMACION_OFICIAL',
        7,
        0,
      ),
    ];

    for (final p in publicaciones) {
      await db.customInsert(
        "INSERT OR IGNORE INTO comunidad_publicaciones "
        "(id, titulo, municipio, comunidad, categoria, tipo_explotacion, especie, raza, temporada, problema, solucion_propuesta, resultado_observado, autor_alias, procedencia, votos_utiles, es_favorito, reportada_moderacion, motivo_reporte, es_oculta_por_moderacion, fecha_utc, foto_referencia, es_demo) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, '', 0, ?, '', 1)",
        variables: [
          Variable.withString(p.$1),
          Variable.withString(p.$2),
          Variable.withString(p.$3),
          Variable.withString(p.$4),
          Variable.withString(p.$5),
          Variable.withString(p.$6),
          Variable.withString(p.$7),
          Variable.withString(p.$8),
          Variable.withString(p.$9),
          Variable.withString(p.$10),
          Variable.withString(p.$11),
          Variable.withString(p.$12),
          Variable.withString(p.$13),
          Variable.withString(p.$14),
          Variable.withInt(p.$15),
          Variable.withInt(p.$16),
          Variable.withInt(
            ahora.subtract(const Duration(days: 2)).millisecondsSinceEpoch,
          ),
        ],
      );
    }

    await db.customInsert(
      'INSERT OR IGNORE INTO comunidad_respuestas '
      '(id, publicacion_id, autor_alias, procedencia, contenido, fecha_utc, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, 1)',
      variables: [
        Variable.withString('demo-resp-001'),
        Variable.withString('demo-com-001'),
        Variable.withString('Ganadero Erquis #03'),
        Variable.withString('EXPERIENCIA_PERSONAL'),
        Variable.withString(
          '[DEMO] En Erquis sellamos bien las bolsas sin aire y duró más de 3 meses sin hongos.',
        ),
        Variable.withInt(
          ahora.subtract(const Duration(days: 1)).millisecondsSinceEpoch,
        ),
      ],
    );

    // 2) Territorio, Clima y Recursos del predio [DEMO]
    await db.customInsert(
      'INSERT OR IGNORE INTO recursos_predio '
      '(id, productor_id, municipio, comunidad, area_productiva_ha, fuente_agua, estado_agua, dias_reserva_forraje, cultivos_forraje, reservas_alimento_kg, costo_diesel_transporte_bs_mes, fecha_utc, notas, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)',
      variables: [
        Variable.withString('demo-rec-001'),
        Variable.withString(prodId),
        Variable.withString('San Lorenzo'),
        Variable.withString('Rancho Norte'),
        Variable.withReal(4.5),
        Variable.withString('Atajado comunitario + turno de riego'),
        Variable.withString('AJUSTADO'),
        Variable.withInt(14),
        Variable.withString('Alfalfa (2 ha), Maíz forrajero (1.5 ha)'),
        Variable.withReal(950.0),
        Variable.withReal(420.0),
        Variable.withInt(ahora.millisecondsSinceEpoch),
        Variable.withString(
          '[DEMO] Caudal bajo por retraso de lluvias; se requiere reponer forraje antes de 15 días.',
        ),
      ],
    );

    await db.customInsert(
      'INSERT OR IGNORE INTO incidencias_climaticas '
      '(id, productor_id, municipio, tipo, origen, descripcion, perdida_estimada_bs, fecha_evento_utc, vigente, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, 1)',
      variables: [
        Variable.withString('demo-inc-001'),
        Variable.withString(prodId),
        Variable.withString('El Puente / Cercado'),
        Variable.withString('Sequía severa'),
        Variable.withString('OFICIAL'),
        Variable.withString(
          '[DEMO] Contexto Dic 2026: declaratoria de desastre en El Puente y solicitud comunitaria de emergencia por sequía en Cercado (confirmar comunicados municipales).',
        ),
        Variable.withReal(0.0),
        Variable.withInt(
          ahora.subtract(const Duration(days: 3)).millisecondsSinceEpoch,
        ),
      ],
    );

    await db.customInsert(
      'INSERT OR IGNORE INTO incidencias_climaticas '
      '(id, productor_id, municipio, tipo, origen, descripcion, perdida_estimada_bs, fecha_evento_utc, vigente, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, 1)',
      variables: [
        Variable.withString('demo-inc-002'),
        Variable.withString(prodId),
        Variable.withString('San Lorenzo'),
        Variable.withString('Merma de forraje / Diésel'),
        Variable.withString('COMUNITARIO'),
        Variable.withString(
          '[DEMO] Retraso de corte de alfalfa y mayor costo de bombeo y transporte por falta de diésel.',
        ),
        Variable.withReal(680.0),
        Variable.withInt(
          ahora.subtract(const Duration(days: 1)).millisecondsSinceEpoch,
        ),
      ],
    );

    // 3) Mis Documentos y Cumplimiento Normativo [DEMO]
    final docs =
        <(String, String, String, String, String, DateTime, DateTime?, String)>[
      (
        'demo-doc-001',
        'Propiedad / Tenencia agraria (INRA)',
        'INRA-TJ-DEMO-102',
        'INRA',
        'VIGENTE',
        ahora.subtract(const Duration(days: 700)),
        null,
        '[DEMO] Carpeta personal de respaldo del predio (no sustituye título original).',
      ),
      (
        'demo-doc-002',
        'RUNSA (Registro Único Nacional de Sanidad Agropecuaria)',
        'RUNSA-TJ-DEMO-0418',
        'SENASAG',
        'VIGENTE',
        ahora.subtract(const Duration(days: 150)),
        ahora.add(const Duration(days: 215)),
        '[DEMO] Verificar vigencia periódica en Sistema Gran Paitití.',
      ),
      (
        'demo-doc-003',
        'Certificado de Vacunación Fiebre Aftosa',
        'VAC-AFT-DEMO-2026',
        'SENASAG',
        'POR_VENCER',
        ahora.subtract(const Duration(days: 162)),
        ahora.add(const Duration(days: 18)),
        '[DEMO] Próxima campaña de vacunación: coordinar con brigada sanitaria.',
      ),
      (
        'demo-doc-004',
        'Guía de Traslado de Leche y Derivados (GTLD)',
        'TRAMITE-GTLD-DEMO',
        'SENASAG — Jefatura Distrital',
        'EN_TRAMITE',
        ahora.subtract(const Duration(days: 4)),
        null,
        '[DEMO] Solicitud referencial para traslado formal de quesería.',
      ),
    ];

    for (final d in docs) {
      await db.customInsert(
        'INSERT OR IGNORE INTO documentos_cumplimiento '
        '(id, productor_id, tipo_documento, codigo_referencia, autoridad, estado_declarado, fecha_emision_utc, fecha_vencimiento_utc, observaciones, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1)',
        variables: [
          Variable.withString(d.$1),
          Variable.withString(prodId),
          Variable.withString(d.$2),
          Variable.withString(d.$3),
          Variable.withString(d.$4),
          Variable.withString(d.$5),
          Variable.withInt(d.$6.millisecondsSinceEpoch),
          d.$7 == null
              ? const Variable<Object>(null)
              : Variable.withInt(d.$7!.millisecondsSinceEpoch),
          Variable.withString(d.$8),
        ],
      );
    }
  }
}
