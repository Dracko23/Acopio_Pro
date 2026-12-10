import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/widgets.dart';

import '../../data/repositories/acopio_repository.dart';
import '../../presentation/bloc/acopio/acopio_bloc.dart';
import '../../presentation/bloc/acopio/acopio_event.dart';

/// Builds the acopio state provider at the application boundary.
class AcopioBlocModule {
  AcopioBlocModule._();

  static BlocProvider<AcopioBloc> provide({
    required AcopioRepository repository,
    required Widget child,
  }) =>
      BlocProvider<AcopioBloc>(
        create: (_) =>
            AcopioBloc(repository: repository)..add(const CargarAcopioEvent()),
        child: child,
      );
}
