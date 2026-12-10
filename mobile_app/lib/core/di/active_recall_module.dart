import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/widgets.dart';

import '../../data/repositories/recall_repository.dart';
import '../../presentation/bloc/active_recall/active_recall_bloc.dart';
import '../../presentation/bloc/active_recall/active_recall_event.dart';

/// Builds the Active Recall state provider at the application boundary.
class ActiveRecallModule {
  ActiveRecallModule._();

  static BlocProvider<ActiveRecallBloc> provide({
    required RecallRepository repository,
    required Widget child,
  }) =>
      BlocProvider<ActiveRecallBloc>(
        create: (_) => ActiveRecallBloc(repository: repository)
          ..add(const CargarTarjetasRecallEvent()),
        child: child,
      );
}
