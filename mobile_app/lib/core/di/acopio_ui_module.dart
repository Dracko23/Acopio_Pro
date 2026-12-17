import 'package:flutter/widgets.dart';

import '../../domain/repositories/importacion_repository.dart';
import '../../domain/repositories/acopio_repository.dart';
import '../../domain/repositories/gestion_ganadera_repository.dart';
import '../../domain/repositories/queseria_repository.dart';
import '../../domain/repositories/sincronizacion_repository.dart';
import '../../data/services/clima_service.dart';
import '../../data/services/comprobante_pdf_service.dart';
import '../../data/services/noticias_agro_service.dart';
import '../../presentation/screens/acopio/main_shell_screen.dart';

/// Expone el contenedor principal de LactoRuta Tarija inyectando contratos puros.
class AcopioUiModule {
  AcopioUiModule._();

  static Widget createHome({
    required AcopioRepository acopioRepository,
    required GestionGanaderaRepository gestionRepository,
    required ImportacionRepository importacionRepository,
    required QueseriaRepository queseriaRepository,
    required SincronizacionRepository Function() crearSincronizacionService,
    required ClimaService climaService,
    required NoticiasAgroService noticiasService,
    required ComprobantePdfService comprobanteService,
  }) =>
      MainShellScreen(
        acopioRepository: acopioRepository,
        gestionRepository: gestionRepository,
        importacionRepository: importacionRepository,
        queseriaRepository: queseriaRepository,
        crearSincronizacionService: crearSincronizacionService,
        climaService: climaService,
        noticiasService: noticiasService,
        comprobanteService: comprobanteService,
      );
}
