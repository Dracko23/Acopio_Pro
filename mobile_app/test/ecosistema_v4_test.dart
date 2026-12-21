import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/local/database_seeder.dart';
import 'package:lactoruta_tarija/data/repositories/ecosistema_rural_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/comunidad_rural_models.dart';
import 'package:lactoruta_tarija/domain/models/ecosistema_rural_models.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/usecases/asistente/asistente_rural_usecase.dart';

void main() {
  group('LactoRuta V4 — Comunidad Rural, Moderación y Procedencia', () {
    test(
        'Publicar, responder, votar útil, guardar favorito y ocultar por reporte de moderación',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = EcosistemaRuralRepositoryImpl(database: db);

      final creada = await repo.crearPublicacionComunidad(
        titulo: 'Riego por goteo casero para alfalfa en estiaje',
        municipio: 'San Lorenzo',
        comunidad: 'Coimata',
        categoria: CategoriaComunidad.aguaRiego,
        tipoExplotacion: 'Lechería familiar',
        especie: 'Bovino',
        raza: 'Holstein',
        temporada: 'Estiaje / Sequía',
        problema: 'Baja presión en acequia comunal.',
        solucionPropuesta: 'Instalar tanque elevado y cintas perforadas.',
        resultadoObservado: 'Ahorro del 40 % de agua en parcela de alfalfa.',
        autorAlias: 'Finca Coimata #09',
        procedencia: ProcedenciaPublicacion.experienciaPersonal,
      );

      await repo.responderPublicacion(
        publicacionId: creada.id,
        autorAlias: 'Vecino Erquis',
        procedencia: ProcedenciaPublicacion.consejoComunitario,
        contenido: 'Muy práctico, nosotros usamos filtro de malla fina.',
      );
      await repo.votarUtilPublicacion(creada.id);
      await repo.votarUtilPublicacion(creada.id);
      await repo.alternarFavoritoPublicacion(creada.id);

      var lista = await repo.getPublicacionesComunidad();
      final guardada = lista.firstWhere((p) => p.id == creada.id);
      expect(guardada.votosUtiles, 2);
      expect(guardada.esFavorito, isTrue);
      expect(guardada.respuestas.length, 1);
      expect(guardada.procedencia, ProcedenciaPublicacion.experienciaPersonal);
      // Regla ética: experiencia personal nunca califica como recomendación comunitaria oficial
      expect(guardada.procedencia.esAptaParaRecomendacionComunitaria, isFalse);

      // Moderación: reportar oculta preventivamente la publicación
      await repo.reportarPublicacion(
        publicacionId: creada.id,
        motivo: 'Requiere revisión técnica antes de difundir.',
      );
      lista = await repo.getPublicacionesComunidad();
      expect(lista.any((p) => p.id == creada.id), isFalse);
    });
  });

  group('LactoRuta V4 — Asistente Rural (3 Niveles + Opt-in / Opt-out)', () {
    test(
        'Genera Nivel 1 por costo/mora/sequía/documentos, excluye experiencia personal en Nivel 2 y respeta Opt-in/Opt-out en Nivel 3',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = EcosistemaRuralRepositoryImpl(database: db);

      // Consentimiento analítico desactivado por defecto (privacidad primero)
      expect(await repo.getConsentimientoAnalitica(), isFalse);

      final ahora = DateTime.utc(2026, 12, 16);
      const resumenCritico = ResumenEconomicoProductor(
        litrosProducidosHoy: 95,
        litrosEntregadosHoy: 80,
        litrosConservadosHoy: 15,
        litrosProducidosMes: 200,
        gastosRegistradosBs: 900,
        dineroEstimadoProduccionBs: 780,
        dineroPendienteCobroBs: 1216,
        diasMayorAntiguedadDeuda: 20,
        gananciaBrutaEstimadaBs: 780,
        resultadoNetoEstimadoBs: -120,
        costoRealPorLitroRegistradoBs: 4.50,
      );
      final recursoSequia = RegistroRecursoPredioModel(
        id: 'r1',
        productorId: DatabaseSeeder.prodJuanCarlosId,
        municipio: 'San Lorenzo',
        comunidad: 'Rancho Norte',
        areaProductivaHa: 4.0,
        fuenteAgua: 'Atajado',
        estadoAgua: EstadoRecursoHidrico.criticoSequia,
        diasReservaForraje: 10,
        cultivosForraje: 'Alfalfa',
        reservasAlimentoKg: 400,
        costoDieselTransporteBsMes: 500,
        fechaUtc: ahora,
      );
      final docPorVencer = DocumentoPredioModel(
        id: 'd1',
        productorId: DatabaseSeeder.prodJuanCarlosId,
        tipoDocumento: 'Vacunación Aftosa',
        codigoReferencia: 'VAC-01',
        autoridad: 'SENASAG',
        estadoDeclarado: EstadoDocumentoPredio.vigente,
        fechaEmisionUtc: ahora.subtract(const Duration(days: 165)),
        fechaVencimientoUtc: ahora.add(const Duration(days: 15)),
      );
      final soloExperienciaPersonal = PublicacionComunidadModel(
        id: 'exp-1',
        titulo: 'Remedio casero no verificado',
        municipio: 'San Lorenzo',
        comunidad: 'Erquis',
        categoria: CategoriaComunidad.sanidadAnimal,
        tipoExplotacion: 'Familiar',
        especie: 'Bovino',
        raza: 'Holstein',
        temporada: 'Todo el año',
        problema: 'Prueba',
        solucionPropuesta: 'Experiencia aislada',
        resultadoObservado: 'Variable',
        autorAlias: 'Anon',
        procedencia: ProcedenciaPublicacion.experienciaPersonal,
        votosUtiles: 99,
        esFavorito: false,
        reportadaModeracion: false,
        esOcultaPorModeracion: false,
        fechaUtc: ahora,
      );
      final validadoPro = PublicacionComunidadModel(
        id: 'pro-1',
        titulo: 'Enfriamiento rápido en agua limpia',
        municipio: 'San Lorenzo',
        comunidad: 'Canasmoro',
        categoria: CategoriaComunidad.calidadLeche,
        tipoExplotacion: 'Familiar',
        especie: 'Bovino',
        raza: 'Holstein',
        temporada: 'Verano',
        problema: 'Acidez alta',
        solucionPropuesta: 'Enfriar bidón inmediatamente tras ordeño.',
        resultadoObservado: 'Cero rechazos',
        autorAlias: 'Téc. Zoot. Tarija',
        procedencia: ProcedenciaPublicacion.validadoProfesional,
        votosUtiles: 5,
        esFavorito: false,
        reportadaModeracion: false,
        esOcultaPorModeracion: false,
        fechaUtc: ahora,
      );

      // Sin consentimiento -> Nivel 3 NO debe aparecer
      final sinConsentimiento = AsistenteRuralUseCase.generarRecomendaciones(
        resumen: resumenCritico,
        entregas: const [],
        elaboraciones: const [],
        recursoActual: recursoSequia,
        documentos: [docPorVencer],
        publicacionesComunidad: [soloExperienciaPersonal, validadoPro],
        municipioActivo: 'San Lorenzo',
        consentimientoAnalitica: false,
        ahoraUtc: ahora,
      );

      expect(
        sinConsentimiento.any((r) => r.id == 'regla-costo-litro'),
        isTrue,
      );
      expect(
        sinConsentimiento.any((r) => r.id == 'regla-mora-cobro'),
        isTrue,
      );
      expect(
        sinConsentimiento.any((r) => r.id == 'regla-sequia-forraje'),
        isTrue,
      );
      expect(
        sinConsentimiento.any((r) => r.id == 'regla-documentos'),
        isTrue,
      );
      // Nivel 2 eligió el validado profesional y descartó experiencia personal aunque tenía 99 votos
      expect(
        sinConsentimiento.any((r) => r.id == 'comunidad-pro-1'),
        isTrue,
      );
      expect(
        sinConsentimiento.any((r) => r.id == 'comunidad-exp-1'),
        isFalse,
      );
      expect(
        sinConsentimiento
            .any((r) => r.nivel == NivelRecomendacionRural.nivel3Analitica),
        isFalse,
      );

      // Activar Opt-in persistido en SQLite -> Nivel 3 aparece
      await repo.setConsentimientoAnalitica(true);
      expect(await repo.getConsentimientoAnalitica(), isTrue);

      final conConsentimiento = AsistenteRuralUseCase.generarRecomendaciones(
        resumen: resumenCritico,
        entregas: const [],
        elaboraciones: const [],
        recursoActual: recursoSequia,
        documentos: [docPorVencer],
        publicacionesComunidad: [validadoPro],
        municipioActivo: 'San Lorenzo',
        consentimientoAnalitica: true,
        ahoraUtc: ahora,
      );
      expect(
        conConsentimiento
            .any((r) => r.nivel == NivelRecomendacionRural.nivel3Analitica),
        isTrue,
      );

      // Opt-out persistido
      await repo.setConsentimientoAnalitica(false);
      expect(await repo.getConsentimientoAnalitica(), isFalse);
    });
  });

  group('LactoRuta V4 — Territorio, Mis Documentos y Separación Modo Real', () {
    test(
        'Calcula vencimientos documentales, separa orígenes climáticos y Modo Real conserva solo registros reales',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final ecoRepo = EcosistemaRuralRepositoryImpl(database: db);
      final gestionRepo = GestionGanaderaRepositoryImpl(database: db);
      final prodId = DatabaseSeeder.prodJuanCarlosId;

      // Verificar catálogo normativo oficial (incluye Ley 1715/3545, 830, RUNSA, GTLD y nota Ley 267)
      expect(AsistenteRuralUseCase.catalogoNormativoBolivia.length, 6);
      final notaLey267 = AsistenteRuralUseCase.catalogoNormativoBolivia
          .any((r) => r.notaAclaratoria.contains('267'));
      expect(notaLey267, isTrue);

      // Registrar recurso real, incidencia oficial real y documento vencido real
      await ecoRepo.guardarRecursoPredio(
        productorId: prodId,
        municipio: 'Cercado',
        comunidad: 'Santa Ana',
        areaProductivaHa: 3.2,
        fuenteAgua: 'Pozo profundo',
        estadoAgua: EstadoRecursoHidrico.criticoSequia,
        diasReservaForraje: 9,
        cultivosForraje: 'Alfalfa seca',
        reservasAlimentoKg: 350,
        costoDieselTransporteBsMes: 540,
      );
      await ecoRepo.registrarIncidenciaClimatica(
        productorId: prodId,
        municipio: 'Cercado',
        tipo: 'Sequía prolongada',
        origen: OrigenInformacionTerritorial.informacionOficial,
        descripcion: 'Reporte real de pérdidas por falta de lluvia.',
        perdidaEstimadaBs: 1200,
      );
      final docVencido = await ecoRepo.registrarDocumentoPredio(
        productorId: prodId,
        tipoDocumento: 'Certificado Vacunación',
        codigoReferencia: 'REAL-VAC-99',
        autoridad: 'SENASAG',
        estadoDeclarado: EstadoDocumentoPredio.vigente,
        fechaEmisionUtc: DateTime.now().toUtc().subtract(const Duration(days: 200)),
        fechaVencimientoUtc:
            DateTime.now().toUtc().subtract(const Duration(days: 5)),
      );
      expect(docVencido.estadoCalculado, EstadoDocumentoPredio.vencido);

      // Activar Modo Real retira los datos DEMO de V4 y conserva los reales
      await gestionRepo.activarModoRealLimpio();
      final pubsReales = await ecoRepo.getPublicacionesComunidad();
      final docsReales = await ecoRepo.getDocumentosPredio(productorId: prodId);
      final incsReales =
          await ecoRepo.getIncidenciasClimaticas(productorId: prodId);

      expect(pubsReales.where((p) => p.esDemo), isEmpty);
      expect(docsReales.length, 1);
      expect(docsReales.first.codigoReferencia, 'REAL-VAC-99');
      expect(incsReales.length, 1);
      expect(
        incsReales.first.origen,
        OrigenInformacionTerritorial.informacionOficial,
      );
    });
  });
}
