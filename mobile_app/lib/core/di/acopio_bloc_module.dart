import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/acopio_repository.dart';
import '../../domain/usecases/acopio/actualizar_entrega_usecase.dart';
import '../../domain/usecases/acopio/eliminar_entrega_usecase.dart';
import '../../domain/usecases/acopio/gestionar_productores_usecase.dart';
import '../../domain/usecases/acopio/obtener_entregas_usecase.dart';
import '../../domain/usecases/acopio/registrar_control_calidad_usecase.dart';
import '../../domain/usecases/acopio/registrar_entrega_usecase.dart';
import '../../presentation/bloc/acopio/acopio_bloc.dart';
import '../../presentation/bloc/acopio/acopio_event.dart';

/// Construye el [AcopioBloc] inyectando únicamente casos de uso del dominio.
class AcopioBlocModule {
  AcopioBlocModule._();

  static AcopioBloc createBloc(AcopioRepository repository) => AcopioBloc(
        obtenerEntregas: ObtenerEntregasUseCase(repository),
        registrarEntrega: RegistrarEntregaUseCase(repository),
        actualizarEntrega: ActualizarEntregaUseCase(repository),
        eliminarEntrega: EliminarEntregaUseCase(repository),
        registrarControlCalidad: RegistrarControlCalidadUseCase(repository),
        gestionarProductores: GestionarProductoresUseCase(repository),
        crearJornada: CrearJornadaUseCase(repository),
      );

  static BlocProvider<AcopioBloc> provide({
    required AcopioRepository repository,
    required Widget child,
  }) =>
      BlocProvider<AcopioBloc>(
        create: (_) => createBloc(repository)..add(const CargarAcopioEvent()),
        child: child,
      );
}
