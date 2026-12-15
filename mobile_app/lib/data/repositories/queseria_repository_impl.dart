import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/queseria_costos_models.dart';
import '../../domain/repositories/queseria_repository.dart';
import '../local/app_database.dart';

/// Implementación SQLite offline para la bitácora de transformación a queso
/// criollo/chaqueño y yogurt artesanal.
class QueseriaRepositoryImpl implements QueseriaRepository {
  QueseriaRepositoryImpl({required AppDatabase database}) : _db = database;

  final AppDatabase _db;
  static const _uuid = Uuid();

  @override
  Future<List<LoteTransformacionModel>> getBitacoraTransformacion() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM bitacora_queseria ORDER BY fecha_utc DESC LIMIT 20',
        )
        .get();

    return rows
        .map(
          (r) => LoteTransformacionModel(
            id: r.read<String>('id'),
            fechaUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_utc'),
              isUtc: true,
            ),
            productoNombre: r.read<String>('producto_nombre'),
            litrosUsados: r.read<double>('litros_usados'),
            cantidadObtenida: r.read<double>('cantidad_obtenida'),
            unidad: r.read<String>('unidad'),
            ingresoBrutoBs: r.read<double>('ingreso_bruto_bs'),
            costoInsumosBs: r.read<double>('costo_insumos_bs'),
            gananciaNetaBs: r.read<double>('ganancia_neta_bs'),
            gananciaExtraVsCrudaBs: r.read<double>('ganancia_extra_bs'),
            estadoSync: r.read<String>('estado_sync'),
          ),
        )
        .toList();
  }

  @override
  Future<LoteTransformacionModel> guardarLoteTransformacion(
    ResultadoCalculoQueseria calculo,
  ) async {
    final id = _uuid.v4();
    final nowUtc = DateTime.now().toUtc();

    await _db.customInsert(
      'INSERT INTO bitacora_queseria '
      '(id, fecha_utc, producto_nombre, litros_usados, cantidad_obtenida, unidad, '
      'ingreso_bruto_bs, costo_insumos_bs, ganancia_neta_bs, ganancia_extra_bs, estado_sync) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withInt(nowUtc.millisecondsSinceEpoch),
        Variable.withString(calculo.producto.nombre),
        Variable.withReal(calculo.litrosEntrada),
        Variable.withReal(calculo.cantidadObtenida),
        Variable.withString(calculo.unidad),
        Variable.withReal(calculo.ingresoBrutoBs),
        Variable.withReal(calculo.costoInsumosBs),
        Variable.withReal(calculo.gananciaNetaBs),
        Variable.withReal(calculo.gananciaExtraVsCrudaBs),
        const Variable<String>('PENDIENTE'),
      ],
    );

    return LoteTransformacionModel(
      id: id,
      fechaUtc: nowUtc,
      productoNombre: calculo.producto.nombre,
      litrosUsados: calculo.litrosEntrada,
      cantidadObtenida: calculo.cantidadObtenida,
      unidad: calculo.unidad,
      ingresoBrutoBs: calculo.ingresoBrutoBs,
      costoInsumosBs: calculo.costoInsumosBs,
      gananciaNetaBs: calculo.gananciaNetaBs,
      gananciaExtraVsCrudaBs: calculo.gananciaExtraVsCrudaBs,
    );
  }
}
