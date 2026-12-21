import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/ganaderia_models.dart';
import '../local/app_database.dart';

typedef Tarea = ({
  String id,
  String titulo,
  String tipo,
  DateTime fecha,
  int centavos,
  bool hecha,
  bool aviso,
  String? cuenta
});
typedef Salida = ({
  String id,
  String producto,
  String lote,
  DateTime fecha,
  int total,
  DateTime? cobrada,
  double cantidad,
  String unidad
});
typedef Cuaderno = ({List<Tarea> tareas, List<Salida> ventas});
typedef Medicion = ({DateTime dia, double litros});

/// Conserva la agenda y los cobros de quesería en la finca activa.
class CuadernoRepository {
  const CuadernoRepository(this.db);
  final AppDatabase db;
  Future<void> destinar(String finca, String ordeno, String tipo, double litros,
          String detalle,
          {int importeCent = 0}) =>
      db.transaction(() async {
        if (!['Venta directa', 'Consumo familiar', 'Descarte'].contains(tipo) ||
            detalle.trim().isEmpty ||
            !litros.isFinite ||
            litros <= 0 ||
            (tipo == 'Venta directa' ? importeCent <= 0 : importeCent != 0)) {
          throw const FormatException(
              'Revisa los litros, el detalle y el cobro.');
        }
        final libre = (await db.customSelect(
                'SELECT disponible FROM saldo_ordeno WHERE id=? AND productor_id=?',
                variables: [
              Variable.withString(ordeno),
              Variable.withString(finca)
            ]).getSingleOrNull())
            ?.read<double>('disponible');
        if (libre == null || litros - libre > 0.000001) {
          throw const FormatException('No hay suficientes litros disponibles.');
        }
        await db.customStatement(
            'INSERT INTO destinos_leche VALUES(?,?,?,?,?,?,?)', [
          const Uuid().v4(),
          ordeno,
          tipo,
          litros,
          detalle.trim(),
          importeCent,
          DateTime.now().millisecondsSinceEpoch
        ]);
      });
  Future<Cuaderno> cargar(String finca) async {
    final args = [Variable.withString(finca)];
    final tareas = await db
        .customSelect(
            'SELECT * FROM agenda_campo WHERE productor_id=? ORDER BY fecha_ms',
            variables: args)
        .get();
    final directas = await db
        .customSelect(
            "SELECT d.* FROM destinos_leche d JOIN registros_ordeno o ON o.id=d.ordeno_id WHERE o.productor_id=? ORDER BY fecha_ms DESC",
            variables: args)
        .get();
    final ventas = await db.customSelect(
        '''SELECT v.*, e.producto, e.unidad, c.fecha_ms cobrada FROM ventas_lote v
 JOIN elaboraciones_queseria e ON v.elaboracion_id=e.id JOIN finca_lote f ON e.id=f.elaboracion_id
 LEFT JOIN cobros_venta c ON v.id=c.venta_id WHERE f.productor_id=? ORDER BY v.fecha_ms DESC''',
        variables: args).get();
    return (
      tareas: [
        for (final r in tareas)
          (
            id: r.read<String>('id'),
            titulo: r.read<String>('titulo'),
            tipo: r.read<String>('tipo'),
            fecha: DateTime.fromMillisecondsSinceEpoch(r.read<int>('fecha_ms')),
            centavos: r.read<int>('importe_cent'),
            hecha: r.read<int>('hecho') == 1,
            aviso: r.read<int>('aviso') == 1,
            cuenta: r.readNullable<String>('liquidacion_id')
          )
      ],
      ventas: [
        for (final d in directas)
          (
            id: d.read<String>('id'),
            producto: "${d.data['tipo']} · ${d.data['detalle']}",
            lote: d.read<String>('ordeno_id'),
            fecha: DateTime.fromMillisecondsSinceEpoch(d.read<int>('fecha_ms')),
            total: d.read<int>('importe_cent'),
            cobrada:
                DateTime.fromMillisecondsSinceEpoch(d.read<int>('fecha_ms')),
            cantidad: d.read<double>('litros'),
            unidad: 'L'
          ),
        for (final r in ventas)
          (
            id: r.read<String>('id'),
            producto: TipoDerivadoLacteo.fromCodigo(r.read<String>('producto'))
                .etiqueta,
            lote: r.read<String>('elaboracion_id'),
            fecha: DateTime.fromMillisecondsSinceEpoch(r.read<int>('fecha_ms')),
            total: (r.read<double>('cantidad') *
                        r.read<double>('precio_bs') *
                        100 +
                    1e-8)
                .round(),
            cobrada: r.data['cobrada'] == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(r.read<int>('cobrada')),
            cantidad: r.read<double>('cantidad'),
            unidad: r.read<String>('unidad')
          )
      ]
    );
  }

  Future<String> agendar(String finca, String tipo, String titulo, DateTime dia,
      {int centavos = 0, String? cuenta}) async {
    if (titulo.trim().isEmpty ||
        centavos < 0 ||
        tipo == 'Por pagar' && centavos == 0) {
      throw const FormatException();
    }
    final id = const Uuid().v4();
    if (cuenta != null &&
        await db.customSelect(
                'SELECT 1 FROM liquidaciones_entregas WHERE id=? AND productor_id=?',
                variables: [
                  Variable.withString(cuenta),
                  Variable.withString(finca)
                ]).getSingleOrNull() ==
            null) {
      throw const FormatException();
    }
    await db.customStatement(
        'INSERT INTO agenda_campo(id,productor_id,tipo,titulo,fecha_ms,importe_cent,liquidacion_id) VALUES(?,?,?,?,?,?,?)',
        [
          id,
          finca,
          tipo,
          titulo.trim(),
          dia.millisecondsSinceEpoch,
          centavos,
          cuenta
        ]);
    return id;
  }

  Future<void> aviso(String finca, String id, bool activo) =>
      db.customStatement(
          'UPDATE agenda_campo SET aviso=? WHERE id=? AND productor_id=?',
          [activo ? 1 : 0, id, finca]);
  Future<void> realizar(String finca, String id) => db.transaction(() async {
        final n = await db.customUpdate(
            'UPDATE agenda_campo SET hecho=1,aviso=0 WHERE id=? AND productor_id=? AND hecho=0',
            variables: [Variable.withString(id), Variable.withString(finca)]);
        if (n != 1) throw StateError('Actividad ya realizada');
        await db.customStatement(
            """INSERT INTO gastos_ganaderos (id,productor_id,fecha_utc,categoria,descripcion,monto_bs)
 SELECT id,productor_id,?,'OTROS',titulo,importe_cent/100.0 FROM agenda_campo WHERE id=? AND tipo='Por pagar'""",
            [DateTime.now().millisecondsSinceEpoch, id]);
      });
  Future<void> cobrar(String finca, String id) async {
    final venta = (await cargar(finca))
        .ventas
        .singleWhere((v) => v.id == id && v.cobrada == null);
    await db.customStatement('INSERT INTO cobros_venta VALUES(?,?,?)',
        [id, DateTime.now().millisecondsSinceEpoch, venta.total]);
  }

  Future<void> guardarNotaAnimal(
      String finca, String animal, String texto, Uint8List? imagen) async {
    if (texto.trim().isEmpty ||
        texto.length > 500 ||
        (imagen != null && (imagen.isEmpty || imagen.length > 6000000))) {
      throw const FormatException();
    }
    final n = await db.customUpdate(
        'INSERT INTO notas_privadas_hato SELECT ?,id,?,?,? FROM animales_hato WHERE id=? AND productor_id=?',
        variables: [
          Variable.withString(const Uuid().v4()),
          Variable.withInt(DateTime.now().millisecondsSinceEpoch),
          Variable.withString(texto.trim()),
          Variable<Uint8List>(imagen),
          Variable.withString(animal),
          Variable.withString(finca)
        ]);
    if (n != 1) throw const FormatException();
  }

  Future<List<({DateTime dia, String texto, Uint8List? imagen})>> notasAnimal(
          String finca, String animal) async =>
      [
        for (final r in await db.customSelect(
            'SELECT n.fecha_ms,n.texto,n.imagen FROM notas_privadas_hato n JOIN animales_hato a ON a.id=n.animal_id WHERE a.productor_id=? AND a.id=? ORDER BY n.fecha_ms DESC, n.rowid DESC LIMIT 12',
            variables: [
              Variable.withString(finca),
              Variable.withString(animal)
            ]).get())
          (
            dia: DateTime.fromMillisecondsSinceEpoch(r.read<int>('fecha_ms')),
            texto: r.read<String>('texto'),
            imagen: r.readNullable<Uint8List>('imagen')
          )
      ];

  Future<void> medir(
      String finca, String animal, DateTime dia, double litros) async {
    if (!litros.isFinite || litros < 0 || dia.isAfter(DateTime.now())) {
      throw const FormatException();
    }
    final id = const Uuid().v4();
    final n = await db.customUpdate(
        'INSERT INTO mediciones_hato SELECT ?,id,?,? FROM animales_hato WHERE id=? AND productor_id=?',
        variables: [
          Variable.withString(id),
          Variable.withInt(
              DateTime(dia.year, dia.month, dia.day).millisecondsSinceEpoch),
          Variable.withReal(litros),
          Variable.withString(animal),
          Variable.withString(finca)
        ]);
    if (n != 1) throw const FormatException();
  }

  Future<List<Medicion>> historial(String animal) async => [
        for (final r in await db.customSelect(
            'SELECT * FROM mediciones_hato WHERE animal_id=? ORDER BY fecha_ms DESC',
            variables: [Variable.withString(animal)]).get())
          (
            dia: DateTime.fromMillisecondsSinceEpoch(r.read<int>('fecha_ms')),
            litros: r.read<double>('litros')
          )
      ];
}
