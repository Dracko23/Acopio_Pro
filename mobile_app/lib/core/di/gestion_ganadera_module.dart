import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/gestion_ganadera_repository.dart';
import '../../presentation/bloc/ganaderia/gestion_ganadera_bloc.dart';

class GestionGanaderaModule {
  GestionGanaderaModule._();

  static Widget provide({
    required GestionGanaderaRepository repository,
    required Widget child,
  }) {
    return BlocProvider<GestionGanaderaBloc>(
      create: (_) => GestionGanaderaBloc(repository: repository)
        ..add(const CargarGestionGanaderaEvent()),
      child: child,
    );
  }
}
