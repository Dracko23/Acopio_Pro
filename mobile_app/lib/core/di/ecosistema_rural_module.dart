import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/ecosistema_rural_repository.dart';
import '../../presentation/bloc/ecosistema/ecosistema_rural_bloc.dart';

class EcosistemaRuralModule {
  EcosistemaRuralModule._();

  static Widget provide({
    required EcosistemaRuralRepository repository,
    required Widget child,
  }) {
    return BlocProvider<EcosistemaRuralBloc>(
      create: (_) => EcosistemaRuralBloc(repository: repository)
        ..add(const CargarEcosistemaRuralEvent()),
      child: child,
    );
  }
}
