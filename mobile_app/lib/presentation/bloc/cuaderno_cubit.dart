import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/cuaderno_repository.dart';
import '../../data/services/captura_campo.dart';

/// Actualiza tareas y cobros una vez confirmada su escritura local.
class CuadernoCubit extends Cubit<Cuaderno> {
  CuadernoCubit(this.repo) : super((tareas: [], ventas: []));
  final CuadernoRepository repo;
  String finca = '';
  int _lectura = 0;
  Future<void> cargar(String id) async {
    final actual = ++_lectura;
    finca = id;
    final datos = await repo.cargar(id);
    if (!isClosed && _lectura == actual) emit(datos);
  }

  Future<bool> programar(String id, DateTime? fecha) async {
    try {
      final activo = await CapturaCampo.canal.invokeMethod<bool>('aviso',
              {'id': id, 'hora': fecha?.millisecondsSinceEpoch ?? 0}) ??
          false;
      if (activo) {
        await repo.aviso(finca, id, fecha != null);
        await cargar(finca);
      }
      return activo;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> agendar(String tipo, String titulo, DateTime fecha, bool aviso,
      {int centavos = 0, String? cuenta}) async {
    final id = await repo.agendar(finca, tipo, titulo, fecha,
        centavos: centavos, cuenta: cuenta);
    await cargar(finca);
    return !aviso || await programar(id, fecha);
  }

  Future<void> realizar(Tarea t) async {
    await repo.realizar(finca, t.id);
    if (t.aviso) await programar(t.id, null);
    await cargar(finca);
  }

  Future<void> cobrar(String id) async {
    await repo.cobrar(finca, id);
    await cargar(finca);
  }
}
