import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/recall_repository.dart';
import '../../domain/usecases/active_recall/evaluar_recuerdo_usecase.dart';
import '../../domain/usecases/active_recall/obtener_tarjetas_recall_usecase.dart';
import '../../presentation/bloc/active_recall/active_recall_bloc.dart';
import '../../presentation/bloc/active_recall/active_recall_event.dart';

/// Construye el [ActiveRecallBloc] inyectando únicamente casos de uso del dominio.
class ActiveRecallModule {
  ActiveRecallModule._();

  static ActiveRecallBloc createBloc(RecallRepository repository) =>
      ActiveRecallBloc(
        obtenerTarjetasRecall: ObtenerTarjetasRecallUseCase(repository),
        evaluarRecuerdo: EvaluarRecuerdoUseCase(repository),
      );

  static BlocProvider<ActiveRecallBloc> provide({
    required RecallRepository repository,
    required Widget child,
  }) =>
      BlocProvider<ActiveRecallBloc>(
        create: (_) =>
            createBloc(repository)..add(const CargarTarjetasRecallEvent()),
        child: child,
      );
}
