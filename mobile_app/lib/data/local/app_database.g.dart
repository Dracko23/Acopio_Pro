// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CentrosAcopioTable extends CentrosAcopio
    with TableInfo<$CentrosAcopioTable, CentroAcopioRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CentrosAcopioTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nombreCentroMeta =
      const VerificationMeta('nombreCentro');
  @override
  late final GeneratedColumn<String> nombreCentro = GeneratedColumn<String>(
      'nombre_centro', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ubicacionMeta =
      const VerificationMeta('ubicacion');
  @override
  late final GeneratedColumn<String> ubicacion = GeneratedColumn<String>(
      'ubicacion', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _capacidadLitrosMeta =
      const VerificationMeta('capacidadLitros');
  @override
  late final GeneratedColumn<double> capacidadLitros = GeneratedColumn<double>(
      'capacidad_litros', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _temperaturaObjetivoCMeta =
      const VerificationMeta('temperaturaObjetivoC');
  @override
  late final GeneratedColumn<double> temperaturaObjetivoC =
      GeneratedColumn<double>('temperatura_objetivo_c', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(4.0));
  static const VerificationMeta _estadoSyncMeta =
      const VerificationMeta('estadoSync');
  @override
  late final GeneratedColumn<String> estadoSync = GeneratedColumn<String>(
      'estado_sync', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDIENTE'));
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        nombreCentro,
        ubicacion,
        capacidadLitros,
        temperaturaObjetivoC,
        estadoSync,
        fechaCreacion,
        fechaActualizacion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'centros_acopio';
  @override
  VerificationContext validateIntegrity(Insertable<CentroAcopioRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre_centro')) {
      context.handle(
          _nombreCentroMeta,
          nombreCentro.isAcceptableOrUnknown(
              data['nombre_centro']!, _nombreCentroMeta));
    } else if (isInserting) {
      context.missing(_nombreCentroMeta);
    }
    if (data.containsKey('ubicacion')) {
      context.handle(_ubicacionMeta,
          ubicacion.isAcceptableOrUnknown(data['ubicacion']!, _ubicacionMeta));
    } else if (isInserting) {
      context.missing(_ubicacionMeta);
    }
    if (data.containsKey('capacidad_litros')) {
      context.handle(
          _capacidadLitrosMeta,
          capacidadLitros.isAcceptableOrUnknown(
              data['capacidad_litros']!, _capacidadLitrosMeta));
    } else if (isInserting) {
      context.missing(_capacidadLitrosMeta);
    }
    if (data.containsKey('temperatura_objetivo_c')) {
      context.handle(
          _temperaturaObjetivoCMeta,
          temperaturaObjetivoC.isAcceptableOrUnknown(
              data['temperatura_objetivo_c']!, _temperaturaObjetivoCMeta));
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
          _estadoSyncMeta,
          estadoSync.isAcceptableOrUnknown(
              data['estado_sync']!, _estadoSyncMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CentroAcopioRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CentroAcopioRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nombreCentro: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre_centro'])!,
      ubicacion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ubicacion'])!,
      capacidadLitros: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}capacidad_litros'])!,
      temperaturaObjetivoC: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}temperatura_objetivo_c'])!,
      estadoSync: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado_sync'])!,
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $CentrosAcopioTable createAlias(String alias) {
    return $CentrosAcopioTable(attachedDatabase, alias);
  }
}

class CentroAcopioRow extends DataClass implements Insertable<CentroAcopioRow> {
  final String id;
  final String nombreCentro;
  final String ubicacion;
  final double capacidadLitros;
  final double temperaturaObjetivoC;
  final String estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  const CentroAcopioRow(
      {required this.id,
      required this.nombreCentro,
      required this.ubicacion,
      required this.capacidadLitros,
      required this.temperaturaObjetivoC,
      required this.estadoSync,
      required this.fechaCreacion,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre_centro'] = Variable<String>(nombreCentro);
    map['ubicacion'] = Variable<String>(ubicacion);
    map['capacidad_litros'] = Variable<double>(capacidadLitros);
    map['temperatura_objetivo_c'] = Variable<double>(temperaturaObjetivoC);
    map['estado_sync'] = Variable<String>(estadoSync);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  CentrosAcopioCompanion toCompanion(bool nullToAbsent) {
    return CentrosAcopioCompanion(
      id: Value(id),
      nombreCentro: Value(nombreCentro),
      ubicacion: Value(ubicacion),
      capacidadLitros: Value(capacidadLitros),
      temperaturaObjetivoC: Value(temperaturaObjetivoC),
      estadoSync: Value(estadoSync),
      fechaCreacion: Value(fechaCreacion),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory CentroAcopioRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CentroAcopioRow(
      id: serializer.fromJson<String>(json['id']),
      nombreCentro: serializer.fromJson<String>(json['nombreCentro']),
      ubicacion: serializer.fromJson<String>(json['ubicacion']),
      capacidadLitros: serializer.fromJson<double>(json['capacidadLitros']),
      temperaturaObjetivoC:
          serializer.fromJson<double>(json['temperaturaObjetivoC']),
      estadoSync: serializer.fromJson<String>(json['estadoSync']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombreCentro': serializer.toJson<String>(nombreCentro),
      'ubicacion': serializer.toJson<String>(ubicacion),
      'capacidadLitros': serializer.toJson<double>(capacidadLitros),
      'temperaturaObjetivoC': serializer.toJson<double>(temperaturaObjetivoC),
      'estadoSync': serializer.toJson<String>(estadoSync),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  CentroAcopioRow copyWith(
          {String? id,
          String? nombreCentro,
          String? ubicacion,
          double? capacidadLitros,
          double? temperaturaObjetivoC,
          String? estadoSync,
          DateTime? fechaCreacion,
          DateTime? fechaActualizacion}) =>
      CentroAcopioRow(
        id: id ?? this.id,
        nombreCentro: nombreCentro ?? this.nombreCentro,
        ubicacion: ubicacion ?? this.ubicacion,
        capacidadLitros: capacidadLitros ?? this.capacidadLitros,
        temperaturaObjetivoC: temperaturaObjetivoC ?? this.temperaturaObjetivoC,
        estadoSync: estadoSync ?? this.estadoSync,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  CentroAcopioRow copyWithCompanion(CentrosAcopioCompanion data) {
    return CentroAcopioRow(
      id: data.id.present ? data.id.value : this.id,
      nombreCentro: data.nombreCentro.present
          ? data.nombreCentro.value
          : this.nombreCentro,
      ubicacion: data.ubicacion.present ? data.ubicacion.value : this.ubicacion,
      capacidadLitros: data.capacidadLitros.present
          ? data.capacidadLitros.value
          : this.capacidadLitros,
      temperaturaObjetivoC: data.temperaturaObjetivoC.present
          ? data.temperaturaObjetivoC.value
          : this.temperaturaObjetivoC,
      estadoSync:
          data.estadoSync.present ? data.estadoSync.value : this.estadoSync,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CentroAcopioRow(')
          ..write('id: $id, ')
          ..write('nombreCentro: $nombreCentro, ')
          ..write('ubicacion: $ubicacion, ')
          ..write('capacidadLitros: $capacidadLitros, ')
          ..write('temperaturaObjetivoC: $temperaturaObjetivoC, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombreCentro, ubicacion, capacidadLitros,
      temperaturaObjetivoC, estadoSync, fechaCreacion, fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CentroAcopioRow &&
          other.id == this.id &&
          other.nombreCentro == this.nombreCentro &&
          other.ubicacion == this.ubicacion &&
          other.capacidadLitros == this.capacidadLitros &&
          other.temperaturaObjetivoC == this.temperaturaObjetivoC &&
          other.estadoSync == this.estadoSync &&
          other.fechaCreacion == this.fechaCreacion &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class CentrosAcopioCompanion extends UpdateCompanion<CentroAcopioRow> {
  final Value<String> id;
  final Value<String> nombreCentro;
  final Value<String> ubicacion;
  final Value<double> capacidadLitros;
  final Value<double> temperaturaObjetivoC;
  final Value<String> estadoSync;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> fechaActualizacion;
  final Value<int> rowid;
  const CentrosAcopioCompanion({
    this.id = const Value.absent(),
    this.nombreCentro = const Value.absent(),
    this.ubicacion = const Value.absent(),
    this.capacidadLitros = const Value.absent(),
    this.temperaturaObjetivoC = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CentrosAcopioCompanion.insert({
    required String id,
    required String nombreCentro,
    required String ubicacion,
    required double capacidadLitros,
    this.temperaturaObjetivoC = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nombreCentro = Value(nombreCentro),
        ubicacion = Value(ubicacion),
        capacidadLitros = Value(capacidadLitros);
  static Insertable<CentroAcopioRow> custom({
    Expression<String>? id,
    Expression<String>? nombreCentro,
    Expression<String>? ubicacion,
    Expression<double>? capacidadLitros,
    Expression<double>? temperaturaObjetivoC,
    Expression<String>? estadoSync,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? fechaActualizacion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombreCentro != null) 'nombre_centro': nombreCentro,
      if (ubicacion != null) 'ubicacion': ubicacion,
      if (capacidadLitros != null) 'capacidad_litros': capacidadLitros,
      if (temperaturaObjetivoC != null)
        'temperatura_objetivo_c': temperaturaObjetivoC,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CentrosAcopioCompanion copyWith(
      {Value<String>? id,
      Value<String>? nombreCentro,
      Value<String>? ubicacion,
      Value<double>? capacidadLitros,
      Value<double>? temperaturaObjetivoC,
      Value<String>? estadoSync,
      Value<DateTime>? fechaCreacion,
      Value<DateTime>? fechaActualizacion,
      Value<int>? rowid}) {
    return CentrosAcopioCompanion(
      id: id ?? this.id,
      nombreCentro: nombreCentro ?? this.nombreCentro,
      ubicacion: ubicacion ?? this.ubicacion,
      capacidadLitros: capacidadLitros ?? this.capacidadLitros,
      temperaturaObjetivoC: temperaturaObjetivoC ?? this.temperaturaObjetivoC,
      estadoSync: estadoSync ?? this.estadoSync,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombreCentro.present) {
      map['nombre_centro'] = Variable<String>(nombreCentro.value);
    }
    if (ubicacion.present) {
      map['ubicacion'] = Variable<String>(ubicacion.value);
    }
    if (capacidadLitros.present) {
      map['capacidad_litros'] = Variable<double>(capacidadLitros.value);
    }
    if (temperaturaObjetivoC.present) {
      map['temperatura_objetivo_c'] =
          Variable<double>(temperaturaObjetivoC.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<String>(estadoSync.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CentrosAcopioCompanion(')
          ..write('id: $id, ')
          ..write('nombreCentro: $nombreCentro, ')
          ..write('ubicacion: $ubicacion, ')
          ..write('capacidadLitros: $capacidadLitros, ')
          ..write('temperaturaObjetivoC: $temperaturaObjetivoC, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RutasAcopioTable extends RutasAcopio
    with TableInfo<$RutasAcopioTable, RutaAcopioRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RutasAcopioTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _centroAcopioIdMeta =
      const VerificationMeta('centroAcopioId');
  @override
  late final GeneratedColumn<String> centroAcopioId = GeneratedColumn<String>(
      'centro_acopio_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES centros_acopio (id) ON DELETE RESTRICT'));
  static const VerificationMeta _nombreRutaMeta =
      const VerificationMeta('nombreRuta');
  @override
  late final GeneratedColumn<String> nombreRuta = GeneratedColumn<String>(
      'nombre_ruta', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _zonaCoberturaMeta =
      const VerificationMeta('zonaCobertura');
  @override
  late final GeneratedColumn<String> zonaCobertura = GeneratedColumn<String>(
      'zona_cobertura', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _diaRecoleccionMeta =
      const VerificationMeta('diaRecoleccion');
  @override
  late final GeneratedColumn<String> diaRecoleccion = GeneratedColumn<String>(
      'dia_recoleccion', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _activaMeta = const VerificationMeta('activa');
  @override
  late final GeneratedColumn<bool> activa = GeneratedColumn<bool>(
      'activa', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("activa" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _estadoSyncMeta =
      const VerificationMeta('estadoSync');
  @override
  late final GeneratedColumn<String> estadoSync = GeneratedColumn<String>(
      'estado_sync', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDIENTE'));
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        centroAcopioId,
        nombreRuta,
        zonaCobertura,
        diaRecoleccion,
        activa,
        estadoSync,
        fechaCreacion,
        fechaActualizacion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rutas_acopio';
  @override
  VerificationContext validateIntegrity(Insertable<RutaAcopioRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('centro_acopio_id')) {
      context.handle(
          _centroAcopioIdMeta,
          centroAcopioId.isAcceptableOrUnknown(
              data['centro_acopio_id']!, _centroAcopioIdMeta));
    } else if (isInserting) {
      context.missing(_centroAcopioIdMeta);
    }
    if (data.containsKey('nombre_ruta')) {
      context.handle(
          _nombreRutaMeta,
          nombreRuta.isAcceptableOrUnknown(
              data['nombre_ruta']!, _nombreRutaMeta));
    } else if (isInserting) {
      context.missing(_nombreRutaMeta);
    }
    if (data.containsKey('zona_cobertura')) {
      context.handle(
          _zonaCoberturaMeta,
          zonaCobertura.isAcceptableOrUnknown(
              data['zona_cobertura']!, _zonaCoberturaMeta));
    } else if (isInserting) {
      context.missing(_zonaCoberturaMeta);
    }
    if (data.containsKey('dia_recoleccion')) {
      context.handle(
          _diaRecoleccionMeta,
          diaRecoleccion.isAcceptableOrUnknown(
              data['dia_recoleccion']!, _diaRecoleccionMeta));
    } else if (isInserting) {
      context.missing(_diaRecoleccionMeta);
    }
    if (data.containsKey('activa')) {
      context.handle(_activaMeta,
          activa.isAcceptableOrUnknown(data['activa']!, _activaMeta));
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
          _estadoSyncMeta,
          estadoSync.isAcceptableOrUnknown(
              data['estado_sync']!, _estadoSyncMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RutaAcopioRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RutaAcopioRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      centroAcopioId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}centro_acopio_id'])!,
      nombreRuta: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre_ruta'])!,
      zonaCobertura: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}zona_cobertura'])!,
      diaRecoleccion: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}dia_recoleccion'])!,
      activa: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}activa'])!,
      estadoSync: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado_sync'])!,
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $RutasAcopioTable createAlias(String alias) {
    return $RutasAcopioTable(attachedDatabase, alias);
  }
}

class RutaAcopioRow extends DataClass implements Insertable<RutaAcopioRow> {
  final String id;
  final String centroAcopioId;
  final String nombreRuta;
  final String zonaCobertura;
  final String diaRecoleccion;
  final bool activa;
  final String estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  const RutaAcopioRow(
      {required this.id,
      required this.centroAcopioId,
      required this.nombreRuta,
      required this.zonaCobertura,
      required this.diaRecoleccion,
      required this.activa,
      required this.estadoSync,
      required this.fechaCreacion,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['centro_acopio_id'] = Variable<String>(centroAcopioId);
    map['nombre_ruta'] = Variable<String>(nombreRuta);
    map['zona_cobertura'] = Variable<String>(zonaCobertura);
    map['dia_recoleccion'] = Variable<String>(diaRecoleccion);
    map['activa'] = Variable<bool>(activa);
    map['estado_sync'] = Variable<String>(estadoSync);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  RutasAcopioCompanion toCompanion(bool nullToAbsent) {
    return RutasAcopioCompanion(
      id: Value(id),
      centroAcopioId: Value(centroAcopioId),
      nombreRuta: Value(nombreRuta),
      zonaCobertura: Value(zonaCobertura),
      diaRecoleccion: Value(diaRecoleccion),
      activa: Value(activa),
      estadoSync: Value(estadoSync),
      fechaCreacion: Value(fechaCreacion),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory RutaAcopioRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RutaAcopioRow(
      id: serializer.fromJson<String>(json['id']),
      centroAcopioId: serializer.fromJson<String>(json['centroAcopioId']),
      nombreRuta: serializer.fromJson<String>(json['nombreRuta']),
      zonaCobertura: serializer.fromJson<String>(json['zonaCobertura']),
      diaRecoleccion: serializer.fromJson<String>(json['diaRecoleccion']),
      activa: serializer.fromJson<bool>(json['activa']),
      estadoSync: serializer.fromJson<String>(json['estadoSync']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'centroAcopioId': serializer.toJson<String>(centroAcopioId),
      'nombreRuta': serializer.toJson<String>(nombreRuta),
      'zonaCobertura': serializer.toJson<String>(zonaCobertura),
      'diaRecoleccion': serializer.toJson<String>(diaRecoleccion),
      'activa': serializer.toJson<bool>(activa),
      'estadoSync': serializer.toJson<String>(estadoSync),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  RutaAcopioRow copyWith(
          {String? id,
          String? centroAcopioId,
          String? nombreRuta,
          String? zonaCobertura,
          String? diaRecoleccion,
          bool? activa,
          String? estadoSync,
          DateTime? fechaCreacion,
          DateTime? fechaActualizacion}) =>
      RutaAcopioRow(
        id: id ?? this.id,
        centroAcopioId: centroAcopioId ?? this.centroAcopioId,
        nombreRuta: nombreRuta ?? this.nombreRuta,
        zonaCobertura: zonaCobertura ?? this.zonaCobertura,
        diaRecoleccion: diaRecoleccion ?? this.diaRecoleccion,
        activa: activa ?? this.activa,
        estadoSync: estadoSync ?? this.estadoSync,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  RutaAcopioRow copyWithCompanion(RutasAcopioCompanion data) {
    return RutaAcopioRow(
      id: data.id.present ? data.id.value : this.id,
      centroAcopioId: data.centroAcopioId.present
          ? data.centroAcopioId.value
          : this.centroAcopioId,
      nombreRuta:
          data.nombreRuta.present ? data.nombreRuta.value : this.nombreRuta,
      zonaCobertura: data.zonaCobertura.present
          ? data.zonaCobertura.value
          : this.zonaCobertura,
      diaRecoleccion: data.diaRecoleccion.present
          ? data.diaRecoleccion.value
          : this.diaRecoleccion,
      activa: data.activa.present ? data.activa.value : this.activa,
      estadoSync:
          data.estadoSync.present ? data.estadoSync.value : this.estadoSync,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RutaAcopioRow(')
          ..write('id: $id, ')
          ..write('centroAcopioId: $centroAcopioId, ')
          ..write('nombreRuta: $nombreRuta, ')
          ..write('zonaCobertura: $zonaCobertura, ')
          ..write('diaRecoleccion: $diaRecoleccion, ')
          ..write('activa: $activa, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, centroAcopioId, nombreRuta, zonaCobertura,
      diaRecoleccion, activa, estadoSync, fechaCreacion, fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RutaAcopioRow &&
          other.id == this.id &&
          other.centroAcopioId == this.centroAcopioId &&
          other.nombreRuta == this.nombreRuta &&
          other.zonaCobertura == this.zonaCobertura &&
          other.diaRecoleccion == this.diaRecoleccion &&
          other.activa == this.activa &&
          other.estadoSync == this.estadoSync &&
          other.fechaCreacion == this.fechaCreacion &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class RutasAcopioCompanion extends UpdateCompanion<RutaAcopioRow> {
  final Value<String> id;
  final Value<String> centroAcopioId;
  final Value<String> nombreRuta;
  final Value<String> zonaCobertura;
  final Value<String> diaRecoleccion;
  final Value<bool> activa;
  final Value<String> estadoSync;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> fechaActualizacion;
  final Value<int> rowid;
  const RutasAcopioCompanion({
    this.id = const Value.absent(),
    this.centroAcopioId = const Value.absent(),
    this.nombreRuta = const Value.absent(),
    this.zonaCobertura = const Value.absent(),
    this.diaRecoleccion = const Value.absent(),
    this.activa = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RutasAcopioCompanion.insert({
    required String id,
    required String centroAcopioId,
    required String nombreRuta,
    required String zonaCobertura,
    required String diaRecoleccion,
    this.activa = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        centroAcopioId = Value(centroAcopioId),
        nombreRuta = Value(nombreRuta),
        zonaCobertura = Value(zonaCobertura),
        diaRecoleccion = Value(diaRecoleccion);
  static Insertable<RutaAcopioRow> custom({
    Expression<String>? id,
    Expression<String>? centroAcopioId,
    Expression<String>? nombreRuta,
    Expression<String>? zonaCobertura,
    Expression<String>? diaRecoleccion,
    Expression<bool>? activa,
    Expression<String>? estadoSync,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? fechaActualizacion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (centroAcopioId != null) 'centro_acopio_id': centroAcopioId,
      if (nombreRuta != null) 'nombre_ruta': nombreRuta,
      if (zonaCobertura != null) 'zona_cobertura': zonaCobertura,
      if (diaRecoleccion != null) 'dia_recoleccion': diaRecoleccion,
      if (activa != null) 'activa': activa,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RutasAcopioCompanion copyWith(
      {Value<String>? id,
      Value<String>? centroAcopioId,
      Value<String>? nombreRuta,
      Value<String>? zonaCobertura,
      Value<String>? diaRecoleccion,
      Value<bool>? activa,
      Value<String>? estadoSync,
      Value<DateTime>? fechaCreacion,
      Value<DateTime>? fechaActualizacion,
      Value<int>? rowid}) {
    return RutasAcopioCompanion(
      id: id ?? this.id,
      centroAcopioId: centroAcopioId ?? this.centroAcopioId,
      nombreRuta: nombreRuta ?? this.nombreRuta,
      zonaCobertura: zonaCobertura ?? this.zonaCobertura,
      diaRecoleccion: diaRecoleccion ?? this.diaRecoleccion,
      activa: activa ?? this.activa,
      estadoSync: estadoSync ?? this.estadoSync,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (centroAcopioId.present) {
      map['centro_acopio_id'] = Variable<String>(centroAcopioId.value);
    }
    if (nombreRuta.present) {
      map['nombre_ruta'] = Variable<String>(nombreRuta.value);
    }
    if (zonaCobertura.present) {
      map['zona_cobertura'] = Variable<String>(zonaCobertura.value);
    }
    if (diaRecoleccion.present) {
      map['dia_recoleccion'] = Variable<String>(diaRecoleccion.value);
    }
    if (activa.present) {
      map['activa'] = Variable<bool>(activa.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<String>(estadoSync.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RutasAcopioCompanion(')
          ..write('id: $id, ')
          ..write('centroAcopioId: $centroAcopioId, ')
          ..write('nombreRuta: $nombreRuta, ')
          ..write('zonaCobertura: $zonaCobertura, ')
          ..write('diaRecoleccion: $diaRecoleccion, ')
          ..write('activa: $activa, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecolectoresTable extends Recolectores
    with TableInfo<$RecolectoresTable, RecolectorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecolectoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nombreCompletoMeta =
      const VerificationMeta('nombreCompleto');
  @override
  late final GeneratedColumn<String> nombreCompleto = GeneratedColumn<String>(
      'nombre_completo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _documentoIdentidadMeta =
      const VerificationMeta('documentoIdentidad');
  @override
  late final GeneratedColumn<String> documentoIdentidad =
      GeneratedColumn<String>('documento_identidad', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: true,
          defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _codigoVehiculoRutaMeta =
      const VerificationMeta('codigoVehiculoRuta');
  @override
  late final GeneratedColumn<String> codigoVehiculoRuta =
      GeneratedColumn<String>('codigo_vehiculo_ruta', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rolMeta = const VerificationMeta('rol');
  @override
  late final GeneratedColumn<String> rol = GeneratedColumn<String>(
      'rol', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Recolector'));
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
      'activo', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("activo" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _estadoSyncMeta =
      const VerificationMeta('estadoSync');
  @override
  late final GeneratedColumn<String> estadoSync = GeneratedColumn<String>(
      'estado_sync', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDIENTE'));
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        nombreCompleto,
        documentoIdentidad,
        codigoVehiculoRuta,
        rol,
        activo,
        estadoSync,
        fechaCreacion,
        fechaActualizacion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recolectores';
  @override
  VerificationContext validateIntegrity(Insertable<RecolectorRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre_completo')) {
      context.handle(
          _nombreCompletoMeta,
          nombreCompleto.isAcceptableOrUnknown(
              data['nombre_completo']!, _nombreCompletoMeta));
    } else if (isInserting) {
      context.missing(_nombreCompletoMeta);
    }
    if (data.containsKey('documento_identidad')) {
      context.handle(
          _documentoIdentidadMeta,
          documentoIdentidad.isAcceptableOrUnknown(
              data['documento_identidad']!, _documentoIdentidadMeta));
    } else if (isInserting) {
      context.missing(_documentoIdentidadMeta);
    }
    if (data.containsKey('codigo_vehiculo_ruta')) {
      context.handle(
          _codigoVehiculoRutaMeta,
          codigoVehiculoRuta.isAcceptableOrUnknown(
              data['codigo_vehiculo_ruta']!, _codigoVehiculoRutaMeta));
    } else if (isInserting) {
      context.missing(_codigoVehiculoRutaMeta);
    }
    if (data.containsKey('rol')) {
      context.handle(
          _rolMeta, rol.isAcceptableOrUnknown(data['rol']!, _rolMeta));
    }
    if (data.containsKey('activo')) {
      context.handle(_activoMeta,
          activo.isAcceptableOrUnknown(data['activo']!, _activoMeta));
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
          _estadoSyncMeta,
          estadoSync.isAcceptableOrUnknown(
              data['estado_sync']!, _estadoSyncMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecolectorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecolectorRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nombreCompleto: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}nombre_completo'])!,
      documentoIdentidad: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}documento_identidad'])!,
      codigoVehiculoRuta: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}codigo_vehiculo_ruta'])!,
      rol: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rol'])!,
      activo: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}activo'])!,
      estadoSync: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado_sync'])!,
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $RecolectoresTable createAlias(String alias) {
    return $RecolectoresTable(attachedDatabase, alias);
  }
}

class RecolectorRow extends DataClass implements Insertable<RecolectorRow> {
  final String id;
  final String nombreCompleto;
  final String documentoIdentidad;
  final String codigoVehiculoRuta;
  final String rol;
  final bool activo;
  final String estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  const RecolectorRow(
      {required this.id,
      required this.nombreCompleto,
      required this.documentoIdentidad,
      required this.codigoVehiculoRuta,
      required this.rol,
      required this.activo,
      required this.estadoSync,
      required this.fechaCreacion,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre_completo'] = Variable<String>(nombreCompleto);
    map['documento_identidad'] = Variable<String>(documentoIdentidad);
    map['codigo_vehiculo_ruta'] = Variable<String>(codigoVehiculoRuta);
    map['rol'] = Variable<String>(rol);
    map['activo'] = Variable<bool>(activo);
    map['estado_sync'] = Variable<String>(estadoSync);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  RecolectoresCompanion toCompanion(bool nullToAbsent) {
    return RecolectoresCompanion(
      id: Value(id),
      nombreCompleto: Value(nombreCompleto),
      documentoIdentidad: Value(documentoIdentidad),
      codigoVehiculoRuta: Value(codigoVehiculoRuta),
      rol: Value(rol),
      activo: Value(activo),
      estadoSync: Value(estadoSync),
      fechaCreacion: Value(fechaCreacion),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory RecolectorRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecolectorRow(
      id: serializer.fromJson<String>(json['id']),
      nombreCompleto: serializer.fromJson<String>(json['nombreCompleto']),
      documentoIdentidad:
          serializer.fromJson<String>(json['documentoIdentidad']),
      codigoVehiculoRuta:
          serializer.fromJson<String>(json['codigoVehiculoRuta']),
      rol: serializer.fromJson<String>(json['rol']),
      activo: serializer.fromJson<bool>(json['activo']),
      estadoSync: serializer.fromJson<String>(json['estadoSync']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombreCompleto': serializer.toJson<String>(nombreCompleto),
      'documentoIdentidad': serializer.toJson<String>(documentoIdentidad),
      'codigoVehiculoRuta': serializer.toJson<String>(codigoVehiculoRuta),
      'rol': serializer.toJson<String>(rol),
      'activo': serializer.toJson<bool>(activo),
      'estadoSync': serializer.toJson<String>(estadoSync),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  RecolectorRow copyWith(
          {String? id,
          String? nombreCompleto,
          String? documentoIdentidad,
          String? codigoVehiculoRuta,
          String? rol,
          bool? activo,
          String? estadoSync,
          DateTime? fechaCreacion,
          DateTime? fechaActualizacion}) =>
      RecolectorRow(
        id: id ?? this.id,
        nombreCompleto: nombreCompleto ?? this.nombreCompleto,
        documentoIdentidad: documentoIdentidad ?? this.documentoIdentidad,
        codigoVehiculoRuta: codigoVehiculoRuta ?? this.codigoVehiculoRuta,
        rol: rol ?? this.rol,
        activo: activo ?? this.activo,
        estadoSync: estadoSync ?? this.estadoSync,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  RecolectorRow copyWithCompanion(RecolectoresCompanion data) {
    return RecolectorRow(
      id: data.id.present ? data.id.value : this.id,
      nombreCompleto: data.nombreCompleto.present
          ? data.nombreCompleto.value
          : this.nombreCompleto,
      documentoIdentidad: data.documentoIdentidad.present
          ? data.documentoIdentidad.value
          : this.documentoIdentidad,
      codigoVehiculoRuta: data.codigoVehiculoRuta.present
          ? data.codigoVehiculoRuta.value
          : this.codigoVehiculoRuta,
      rol: data.rol.present ? data.rol.value : this.rol,
      activo: data.activo.present ? data.activo.value : this.activo,
      estadoSync:
          data.estadoSync.present ? data.estadoSync.value : this.estadoSync,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecolectorRow(')
          ..write('id: $id, ')
          ..write('nombreCompleto: $nombreCompleto, ')
          ..write('documentoIdentidad: $documentoIdentidad, ')
          ..write('codigoVehiculoRuta: $codigoVehiculoRuta, ')
          ..write('rol: $rol, ')
          ..write('activo: $activo, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      nombreCompleto,
      documentoIdentidad,
      codigoVehiculoRuta,
      rol,
      activo,
      estadoSync,
      fechaCreacion,
      fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecolectorRow &&
          other.id == this.id &&
          other.nombreCompleto == this.nombreCompleto &&
          other.documentoIdentidad == this.documentoIdentidad &&
          other.codigoVehiculoRuta == this.codigoVehiculoRuta &&
          other.rol == this.rol &&
          other.activo == this.activo &&
          other.estadoSync == this.estadoSync &&
          other.fechaCreacion == this.fechaCreacion &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class RecolectoresCompanion extends UpdateCompanion<RecolectorRow> {
  final Value<String> id;
  final Value<String> nombreCompleto;
  final Value<String> documentoIdentidad;
  final Value<String> codigoVehiculoRuta;
  final Value<String> rol;
  final Value<bool> activo;
  final Value<String> estadoSync;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> fechaActualizacion;
  final Value<int> rowid;
  const RecolectoresCompanion({
    this.id = const Value.absent(),
    this.nombreCompleto = const Value.absent(),
    this.documentoIdentidad = const Value.absent(),
    this.codigoVehiculoRuta = const Value.absent(),
    this.rol = const Value.absent(),
    this.activo = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecolectoresCompanion.insert({
    required String id,
    required String nombreCompleto,
    required String documentoIdentidad,
    required String codigoVehiculoRuta,
    this.rol = const Value.absent(),
    this.activo = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nombreCompleto = Value(nombreCompleto),
        documentoIdentidad = Value(documentoIdentidad),
        codigoVehiculoRuta = Value(codigoVehiculoRuta);
  static Insertable<RecolectorRow> custom({
    Expression<String>? id,
    Expression<String>? nombreCompleto,
    Expression<String>? documentoIdentidad,
    Expression<String>? codigoVehiculoRuta,
    Expression<String>? rol,
    Expression<bool>? activo,
    Expression<String>? estadoSync,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? fechaActualizacion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombreCompleto != null) 'nombre_completo': nombreCompleto,
      if (documentoIdentidad != null) 'documento_identidad': documentoIdentidad,
      if (codigoVehiculoRuta != null)
        'codigo_vehiculo_ruta': codigoVehiculoRuta,
      if (rol != null) 'rol': rol,
      if (activo != null) 'activo': activo,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecolectoresCompanion copyWith(
      {Value<String>? id,
      Value<String>? nombreCompleto,
      Value<String>? documentoIdentidad,
      Value<String>? codigoVehiculoRuta,
      Value<String>? rol,
      Value<bool>? activo,
      Value<String>? estadoSync,
      Value<DateTime>? fechaCreacion,
      Value<DateTime>? fechaActualizacion,
      Value<int>? rowid}) {
    return RecolectoresCompanion(
      id: id ?? this.id,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      documentoIdentidad: documentoIdentidad ?? this.documentoIdentidad,
      codigoVehiculoRuta: codigoVehiculoRuta ?? this.codigoVehiculoRuta,
      rol: rol ?? this.rol,
      activo: activo ?? this.activo,
      estadoSync: estadoSync ?? this.estadoSync,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombreCompleto.present) {
      map['nombre_completo'] = Variable<String>(nombreCompleto.value);
    }
    if (documentoIdentidad.present) {
      map['documento_identidad'] = Variable<String>(documentoIdentidad.value);
    }
    if (codigoVehiculoRuta.present) {
      map['codigo_vehiculo_ruta'] = Variable<String>(codigoVehiculoRuta.value);
    }
    if (rol.present) {
      map['rol'] = Variable<String>(rol.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<String>(estadoSync.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecolectoresCompanion(')
          ..write('id: $id, ')
          ..write('nombreCompleto: $nombreCompleto, ')
          ..write('documentoIdentidad: $documentoIdentidad, ')
          ..write('codigoVehiculoRuta: $codigoVehiculoRuta, ')
          ..write('rol: $rol, ')
          ..write('activo: $activo, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JornadasTable extends Jornadas
    with TableInfo<$JornadasTable, JornadaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JornadasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rutaAcopioIdMeta =
      const VerificationMeta('rutaAcopioId');
  @override
  late final GeneratedColumn<String> rutaAcopioId = GeneratedColumn<String>(
      'ruta_acopio_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES rutas_acopio (id) ON DELETE RESTRICT'));
  static const VerificationMeta _centroAcopioIdMeta =
      const VerificationMeta('centroAcopioId');
  @override
  late final GeneratedColumn<String> centroAcopioId = GeneratedColumn<String>(
      'centro_acopio_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES centros_acopio (id) ON DELETE RESTRICT'));
  static const VerificationMeta _recolectorIdMeta =
      const VerificationMeta('recolectorId');
  @override
  late final GeneratedColumn<String> recolectorId = GeneratedColumn<String>(
      'recolector_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES recolectores (id) ON DELETE RESTRICT'));
  static const VerificationMeta _fechaJornadaMeta =
      const VerificationMeta('fechaJornada');
  @override
  late final GeneratedColumn<DateTime> fechaJornada = GeneratedColumn<DateTime>(
      'fecha_jornada', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _turnoMeta = const VerificationMeta('turno');
  @override
  late final GeneratedColumn<String> turno = GeneratedColumn<String>(
      'turno', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Madrugada'));
  static const VerificationMeta _estadoJornadaMeta =
      const VerificationMeta('estadoJornada');
  @override
  late final GeneratedColumn<String> estadoJornada = GeneratedColumn<String>(
      'estado_jornada', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('ABIERTA'));
  static const VerificationMeta _observacionesMeta =
      const VerificationMeta('observaciones');
  @override
  late final GeneratedColumn<String> observaciones = GeneratedColumn<String>(
      'observaciones', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _estadoSyncMeta =
      const VerificationMeta('estadoSync');
  @override
  late final GeneratedColumn<String> estadoSync = GeneratedColumn<String>(
      'estado_sync', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDIENTE'));
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        rutaAcopioId,
        centroAcopioId,
        recolectorId,
        fechaJornada,
        turno,
        estadoJornada,
        observaciones,
        estadoSync,
        fechaCreacion,
        fechaActualizacion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jornadas';
  @override
  VerificationContext validateIntegrity(Insertable<JornadaRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ruta_acopio_id')) {
      context.handle(
          _rutaAcopioIdMeta,
          rutaAcopioId.isAcceptableOrUnknown(
              data['ruta_acopio_id']!, _rutaAcopioIdMeta));
    } else if (isInserting) {
      context.missing(_rutaAcopioIdMeta);
    }
    if (data.containsKey('centro_acopio_id')) {
      context.handle(
          _centroAcopioIdMeta,
          centroAcopioId.isAcceptableOrUnknown(
              data['centro_acopio_id']!, _centroAcopioIdMeta));
    } else if (isInserting) {
      context.missing(_centroAcopioIdMeta);
    }
    if (data.containsKey('recolector_id')) {
      context.handle(
          _recolectorIdMeta,
          recolectorId.isAcceptableOrUnknown(
              data['recolector_id']!, _recolectorIdMeta));
    } else if (isInserting) {
      context.missing(_recolectorIdMeta);
    }
    if (data.containsKey('fecha_jornada')) {
      context.handle(
          _fechaJornadaMeta,
          fechaJornada.isAcceptableOrUnknown(
              data['fecha_jornada']!, _fechaJornadaMeta));
    } else if (isInserting) {
      context.missing(_fechaJornadaMeta);
    }
    if (data.containsKey('turno')) {
      context.handle(
          _turnoMeta, turno.isAcceptableOrUnknown(data['turno']!, _turnoMeta));
    }
    if (data.containsKey('estado_jornada')) {
      context.handle(
          _estadoJornadaMeta,
          estadoJornada.isAcceptableOrUnknown(
              data['estado_jornada']!, _estadoJornadaMeta));
    }
    if (data.containsKey('observaciones')) {
      context.handle(
          _observacionesMeta,
          observaciones.isAcceptableOrUnknown(
              data['observaciones']!, _observacionesMeta));
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
          _estadoSyncMeta,
          estadoSync.isAcceptableOrUnknown(
              data['estado_sync']!, _estadoSyncMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JornadaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JornadaRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      rutaAcopioId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ruta_acopio_id'])!,
      centroAcopioId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}centro_acopio_id'])!,
      recolectorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recolector_id'])!,
      fechaJornada: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_jornada'])!,
      turno: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}turno'])!,
      estadoJornada: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado_jornada'])!,
      observaciones: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}observaciones'])!,
      estadoSync: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado_sync'])!,
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $JornadasTable createAlias(String alias) {
    return $JornadasTable(attachedDatabase, alias);
  }
}

class JornadaRow extends DataClass implements Insertable<JornadaRow> {
  final String id;
  final String rutaAcopioId;
  final String centroAcopioId;
  final String recolectorId;
  final DateTime fechaJornada;
  final String turno;
  final String estadoJornada;
  final String observaciones;
  final String estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  const JornadaRow(
      {required this.id,
      required this.rutaAcopioId,
      required this.centroAcopioId,
      required this.recolectorId,
      required this.fechaJornada,
      required this.turno,
      required this.estadoJornada,
      required this.observaciones,
      required this.estadoSync,
      required this.fechaCreacion,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ruta_acopio_id'] = Variable<String>(rutaAcopioId);
    map['centro_acopio_id'] = Variable<String>(centroAcopioId);
    map['recolector_id'] = Variable<String>(recolectorId);
    map['fecha_jornada'] = Variable<DateTime>(fechaJornada);
    map['turno'] = Variable<String>(turno);
    map['estado_jornada'] = Variable<String>(estadoJornada);
    map['observaciones'] = Variable<String>(observaciones);
    map['estado_sync'] = Variable<String>(estadoSync);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  JornadasCompanion toCompanion(bool nullToAbsent) {
    return JornadasCompanion(
      id: Value(id),
      rutaAcopioId: Value(rutaAcopioId),
      centroAcopioId: Value(centroAcopioId),
      recolectorId: Value(recolectorId),
      fechaJornada: Value(fechaJornada),
      turno: Value(turno),
      estadoJornada: Value(estadoJornada),
      observaciones: Value(observaciones),
      estadoSync: Value(estadoSync),
      fechaCreacion: Value(fechaCreacion),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory JornadaRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JornadaRow(
      id: serializer.fromJson<String>(json['id']),
      rutaAcopioId: serializer.fromJson<String>(json['rutaAcopioId']),
      centroAcopioId: serializer.fromJson<String>(json['centroAcopioId']),
      recolectorId: serializer.fromJson<String>(json['recolectorId']),
      fechaJornada: serializer.fromJson<DateTime>(json['fechaJornada']),
      turno: serializer.fromJson<String>(json['turno']),
      estadoJornada: serializer.fromJson<String>(json['estadoJornada']),
      observaciones: serializer.fromJson<String>(json['observaciones']),
      estadoSync: serializer.fromJson<String>(json['estadoSync']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'rutaAcopioId': serializer.toJson<String>(rutaAcopioId),
      'centroAcopioId': serializer.toJson<String>(centroAcopioId),
      'recolectorId': serializer.toJson<String>(recolectorId),
      'fechaJornada': serializer.toJson<DateTime>(fechaJornada),
      'turno': serializer.toJson<String>(turno),
      'estadoJornada': serializer.toJson<String>(estadoJornada),
      'observaciones': serializer.toJson<String>(observaciones),
      'estadoSync': serializer.toJson<String>(estadoSync),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  JornadaRow copyWith(
          {String? id,
          String? rutaAcopioId,
          String? centroAcopioId,
          String? recolectorId,
          DateTime? fechaJornada,
          String? turno,
          String? estadoJornada,
          String? observaciones,
          String? estadoSync,
          DateTime? fechaCreacion,
          DateTime? fechaActualizacion}) =>
      JornadaRow(
        id: id ?? this.id,
        rutaAcopioId: rutaAcopioId ?? this.rutaAcopioId,
        centroAcopioId: centroAcopioId ?? this.centroAcopioId,
        recolectorId: recolectorId ?? this.recolectorId,
        fechaJornada: fechaJornada ?? this.fechaJornada,
        turno: turno ?? this.turno,
        estadoJornada: estadoJornada ?? this.estadoJornada,
        observaciones: observaciones ?? this.observaciones,
        estadoSync: estadoSync ?? this.estadoSync,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  JornadaRow copyWithCompanion(JornadasCompanion data) {
    return JornadaRow(
      id: data.id.present ? data.id.value : this.id,
      rutaAcopioId: data.rutaAcopioId.present
          ? data.rutaAcopioId.value
          : this.rutaAcopioId,
      centroAcopioId: data.centroAcopioId.present
          ? data.centroAcopioId.value
          : this.centroAcopioId,
      recolectorId: data.recolectorId.present
          ? data.recolectorId.value
          : this.recolectorId,
      fechaJornada: data.fechaJornada.present
          ? data.fechaJornada.value
          : this.fechaJornada,
      turno: data.turno.present ? data.turno.value : this.turno,
      estadoJornada: data.estadoJornada.present
          ? data.estadoJornada.value
          : this.estadoJornada,
      observaciones: data.observaciones.present
          ? data.observaciones.value
          : this.observaciones,
      estadoSync:
          data.estadoSync.present ? data.estadoSync.value : this.estadoSync,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JornadaRow(')
          ..write('id: $id, ')
          ..write('rutaAcopioId: $rutaAcopioId, ')
          ..write('centroAcopioId: $centroAcopioId, ')
          ..write('recolectorId: $recolectorId, ')
          ..write('fechaJornada: $fechaJornada, ')
          ..write('turno: $turno, ')
          ..write('estadoJornada: $estadoJornada, ')
          ..write('observaciones: $observaciones, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      rutaAcopioId,
      centroAcopioId,
      recolectorId,
      fechaJornada,
      turno,
      estadoJornada,
      observaciones,
      estadoSync,
      fechaCreacion,
      fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JornadaRow &&
          other.id == this.id &&
          other.rutaAcopioId == this.rutaAcopioId &&
          other.centroAcopioId == this.centroAcopioId &&
          other.recolectorId == this.recolectorId &&
          other.fechaJornada == this.fechaJornada &&
          other.turno == this.turno &&
          other.estadoJornada == this.estadoJornada &&
          other.observaciones == this.observaciones &&
          other.estadoSync == this.estadoSync &&
          other.fechaCreacion == this.fechaCreacion &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class JornadasCompanion extends UpdateCompanion<JornadaRow> {
  final Value<String> id;
  final Value<String> rutaAcopioId;
  final Value<String> centroAcopioId;
  final Value<String> recolectorId;
  final Value<DateTime> fechaJornada;
  final Value<String> turno;
  final Value<String> estadoJornada;
  final Value<String> observaciones;
  final Value<String> estadoSync;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> fechaActualizacion;
  final Value<int> rowid;
  const JornadasCompanion({
    this.id = const Value.absent(),
    this.rutaAcopioId = const Value.absent(),
    this.centroAcopioId = const Value.absent(),
    this.recolectorId = const Value.absent(),
    this.fechaJornada = const Value.absent(),
    this.turno = const Value.absent(),
    this.estadoJornada = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JornadasCompanion.insert({
    required String id,
    required String rutaAcopioId,
    required String centroAcopioId,
    required String recolectorId,
    required DateTime fechaJornada,
    this.turno = const Value.absent(),
    this.estadoJornada = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        rutaAcopioId = Value(rutaAcopioId),
        centroAcopioId = Value(centroAcopioId),
        recolectorId = Value(recolectorId),
        fechaJornada = Value(fechaJornada);
  static Insertable<JornadaRow> custom({
    Expression<String>? id,
    Expression<String>? rutaAcopioId,
    Expression<String>? centroAcopioId,
    Expression<String>? recolectorId,
    Expression<DateTime>? fechaJornada,
    Expression<String>? turno,
    Expression<String>? estadoJornada,
    Expression<String>? observaciones,
    Expression<String>? estadoSync,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? fechaActualizacion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rutaAcopioId != null) 'ruta_acopio_id': rutaAcopioId,
      if (centroAcopioId != null) 'centro_acopio_id': centroAcopioId,
      if (recolectorId != null) 'recolector_id': recolectorId,
      if (fechaJornada != null) 'fecha_jornada': fechaJornada,
      if (turno != null) 'turno': turno,
      if (estadoJornada != null) 'estado_jornada': estadoJornada,
      if (observaciones != null) 'observaciones': observaciones,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JornadasCompanion copyWith(
      {Value<String>? id,
      Value<String>? rutaAcopioId,
      Value<String>? centroAcopioId,
      Value<String>? recolectorId,
      Value<DateTime>? fechaJornada,
      Value<String>? turno,
      Value<String>? estadoJornada,
      Value<String>? observaciones,
      Value<String>? estadoSync,
      Value<DateTime>? fechaCreacion,
      Value<DateTime>? fechaActualizacion,
      Value<int>? rowid}) {
    return JornadasCompanion(
      id: id ?? this.id,
      rutaAcopioId: rutaAcopioId ?? this.rutaAcopioId,
      centroAcopioId: centroAcopioId ?? this.centroAcopioId,
      recolectorId: recolectorId ?? this.recolectorId,
      fechaJornada: fechaJornada ?? this.fechaJornada,
      turno: turno ?? this.turno,
      estadoJornada: estadoJornada ?? this.estadoJornada,
      observaciones: observaciones ?? this.observaciones,
      estadoSync: estadoSync ?? this.estadoSync,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (rutaAcopioId.present) {
      map['ruta_acopio_id'] = Variable<String>(rutaAcopioId.value);
    }
    if (centroAcopioId.present) {
      map['centro_acopio_id'] = Variable<String>(centroAcopioId.value);
    }
    if (recolectorId.present) {
      map['recolector_id'] = Variable<String>(recolectorId.value);
    }
    if (fechaJornada.present) {
      map['fecha_jornada'] = Variable<DateTime>(fechaJornada.value);
    }
    if (turno.present) {
      map['turno'] = Variable<String>(turno.value);
    }
    if (estadoJornada.present) {
      map['estado_jornada'] = Variable<String>(estadoJornada.value);
    }
    if (observaciones.present) {
      map['observaciones'] = Variable<String>(observaciones.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<String>(estadoSync.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JornadasCompanion(')
          ..write('id: $id, ')
          ..write('rutaAcopioId: $rutaAcopioId, ')
          ..write('centroAcopioId: $centroAcopioId, ')
          ..write('recolectorId: $recolectorId, ')
          ..write('fechaJornada: $fechaJornada, ')
          ..write('turno: $turno, ')
          ..write('estadoJornada: $estadoJornada, ')
          ..write('observaciones: $observaciones, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductoresTable extends Productores
    with TableInfo<$ProductoresTable, ProductorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rutaAcopioIdMeta =
      const VerificationMeta('rutaAcopioId');
  @override
  late final GeneratedColumn<String> rutaAcopioId = GeneratedColumn<String>(
      'ruta_acopio_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES rutas_acopio (id) ON DELETE RESTRICT'));
  static const VerificationMeta _codigoProductorMeta =
      const VerificationMeta('codigoProductor');
  @override
  late final GeneratedColumn<String> codigoProductor = GeneratedColumn<String>(
      'codigo_productor', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nombreCompletoMeta =
      const VerificationMeta('nombreCompleto');
  @override
  late final GeneratedColumn<String> nombreCompleto = GeneratedColumn<String>(
      'nombre_completo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _documentoIdentidadMeta =
      const VerificationMeta('documentoIdentidad');
  @override
  late final GeneratedColumn<String> documentoIdentidad =
      GeneratedColumn<String>('documento_identidad', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _telefonoMeta =
      const VerificationMeta('telefono');
  @override
  late final GeneratedColumn<String> telefono = GeneratedColumn<String>(
      'telefono', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _comunidadMeta =
      const VerificationMeta('comunidad');
  @override
  late final GeneratedColumn<String> comunidad = GeneratedColumn<String>(
      'comunidad', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _estadoSyncMeta =
      const VerificationMeta('estadoSync');
  @override
  late final GeneratedColumn<String> estadoSync = GeneratedColumn<String>(
      'estado_sync', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDIENTE'));
  static const VerificationMeta _remoteIdMeta =
      const VerificationMeta('remoteId');
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
      'remote_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, int> syncStatus =
      GeneratedColumn<int>('sync_status', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: false,
              defaultValue: const Constant(1))
          .withConverter<SyncStatus>($ProductoresTable.$convertersyncStatus);
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        rutaAcopioId,
        codigoProductor,
        nombreCompleto,
        documentoIdentidad,
        telefono,
        comunidad,
        estadoSync,
        remoteId,
        syncStatus,
        updatedAtMs,
        isDeleted,
        fechaCreacion,
        fechaActualizacion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productores';
  @override
  VerificationContext validateIntegrity(Insertable<ProductorRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ruta_acopio_id')) {
      context.handle(
          _rutaAcopioIdMeta,
          rutaAcopioId.isAcceptableOrUnknown(
              data['ruta_acopio_id']!, _rutaAcopioIdMeta));
    } else if (isInserting) {
      context.missing(_rutaAcopioIdMeta);
    }
    if (data.containsKey('codigo_productor')) {
      context.handle(
          _codigoProductorMeta,
          codigoProductor.isAcceptableOrUnknown(
              data['codigo_productor']!, _codigoProductorMeta));
    } else if (isInserting) {
      context.missing(_codigoProductorMeta);
    }
    if (data.containsKey('nombre_completo')) {
      context.handle(
          _nombreCompletoMeta,
          nombreCompleto.isAcceptableOrUnknown(
              data['nombre_completo']!, _nombreCompletoMeta));
    } else if (isInserting) {
      context.missing(_nombreCompletoMeta);
    }
    if (data.containsKey('documento_identidad')) {
      context.handle(
          _documentoIdentidadMeta,
          documentoIdentidad.isAcceptableOrUnknown(
              data['documento_identidad']!, _documentoIdentidadMeta));
    } else if (isInserting) {
      context.missing(_documentoIdentidadMeta);
    }
    if (data.containsKey('telefono')) {
      context.handle(_telefonoMeta,
          telefono.isAcceptableOrUnknown(data['telefono']!, _telefonoMeta));
    }
    if (data.containsKey('comunidad')) {
      context.handle(_comunidadMeta,
          comunidad.isAcceptableOrUnknown(data['comunidad']!, _comunidadMeta));
    } else if (isInserting) {
      context.missing(_comunidadMeta);
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
          _estadoSyncMeta,
          estadoSync.isAcceptableOrUnknown(
              data['estado_sync']!, _estadoSyncMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(_remoteIdMeta,
          remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta));
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductorRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      rutaAcopioId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ruta_acopio_id'])!,
      codigoProductor: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}codigo_productor'])!,
      nombreCompleto: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}nombre_completo'])!,
      documentoIdentidad: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}documento_identidad'])!,
      telefono: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}telefono'])!,
      comunidad: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}comunidad'])!,
      estadoSync: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado_sync'])!,
      remoteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remote_id']),
      syncStatus: $ProductoresTable.$convertersyncStatus.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.int, data['${effectivePrefix}sync_status'])!),
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $ProductoresTable createAlias(String alias) {
    return $ProductoresTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, int, int> $convertersyncStatus =
      const EnumIndexConverter<SyncStatus>(SyncStatus.values);
}

class ProductorRow extends DataClass implements Insertable<ProductorRow> {
  final String id;
  final String rutaAcopioId;
  final String codigoProductor;
  final String nombreCompleto;
  final String documentoIdentidad;
  final String telefono;
  final String comunidad;
  final String estadoSync;
  final String? remoteId;
  final SyncStatus syncStatus;
  final int updatedAtMs;
  final bool isDeleted;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  const ProductorRow(
      {required this.id,
      required this.rutaAcopioId,
      required this.codigoProductor,
      required this.nombreCompleto,
      required this.documentoIdentidad,
      required this.telefono,
      required this.comunidad,
      required this.estadoSync,
      this.remoteId,
      required this.syncStatus,
      required this.updatedAtMs,
      required this.isDeleted,
      required this.fechaCreacion,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ruta_acopio_id'] = Variable<String>(rutaAcopioId);
    map['codigo_productor'] = Variable<String>(codigoProductor);
    map['nombre_completo'] = Variable<String>(nombreCompleto);
    map['documento_identidad'] = Variable<String>(documentoIdentidad);
    map['telefono'] = Variable<String>(telefono);
    map['comunidad'] = Variable<String>(comunidad);
    map['estado_sync'] = Variable<String>(estadoSync);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    {
      map['sync_status'] = Variable<int>(
          $ProductoresTable.$convertersyncStatus.toSql(syncStatus));
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  ProductoresCompanion toCompanion(bool nullToAbsent) {
    return ProductoresCompanion(
      id: Value(id),
      rutaAcopioId: Value(rutaAcopioId),
      codigoProductor: Value(codigoProductor),
      nombreCompleto: Value(nombreCompleto),
      documentoIdentidad: Value(documentoIdentidad),
      telefono: Value(telefono),
      comunidad: Value(comunidad),
      estadoSync: Value(estadoSync),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      syncStatus: Value(syncStatus),
      updatedAtMs: Value(updatedAtMs),
      isDeleted: Value(isDeleted),
      fechaCreacion: Value(fechaCreacion),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory ProductorRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductorRow(
      id: serializer.fromJson<String>(json['id']),
      rutaAcopioId: serializer.fromJson<String>(json['rutaAcopioId']),
      codigoProductor: serializer.fromJson<String>(json['codigoProductor']),
      nombreCompleto: serializer.fromJson<String>(json['nombreCompleto']),
      documentoIdentidad:
          serializer.fromJson<String>(json['documentoIdentidad']),
      telefono: serializer.fromJson<String>(json['telefono']),
      comunidad: serializer.fromJson<String>(json['comunidad']),
      estadoSync: serializer.fromJson<String>(json['estadoSync']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      syncStatus: $ProductoresTable.$convertersyncStatus
          .fromJson(serializer.fromJson<int>(json['syncStatus'])),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'rutaAcopioId': serializer.toJson<String>(rutaAcopioId),
      'codigoProductor': serializer.toJson<String>(codigoProductor),
      'nombreCompleto': serializer.toJson<String>(nombreCompleto),
      'documentoIdentidad': serializer.toJson<String>(documentoIdentidad),
      'telefono': serializer.toJson<String>(telefono),
      'comunidad': serializer.toJson<String>(comunidad),
      'estadoSync': serializer.toJson<String>(estadoSync),
      'remoteId': serializer.toJson<String?>(remoteId),
      'syncStatus': serializer.toJson<int>(
          $ProductoresTable.$convertersyncStatus.toJson(syncStatus)),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  ProductorRow copyWith(
          {String? id,
          String? rutaAcopioId,
          String? codigoProductor,
          String? nombreCompleto,
          String? documentoIdentidad,
          String? telefono,
          String? comunidad,
          String? estadoSync,
          Value<String?> remoteId = const Value.absent(),
          SyncStatus? syncStatus,
          int? updatedAtMs,
          bool? isDeleted,
          DateTime? fechaCreacion,
          DateTime? fechaActualizacion}) =>
      ProductorRow(
        id: id ?? this.id,
        rutaAcopioId: rutaAcopioId ?? this.rutaAcopioId,
        codigoProductor: codigoProductor ?? this.codigoProductor,
        nombreCompleto: nombreCompleto ?? this.nombreCompleto,
        documentoIdentidad: documentoIdentidad ?? this.documentoIdentidad,
        telefono: telefono ?? this.telefono,
        comunidad: comunidad ?? this.comunidad,
        estadoSync: estadoSync ?? this.estadoSync,
        remoteId: remoteId.present ? remoteId.value : this.remoteId,
        syncStatus: syncStatus ?? this.syncStatus,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
        isDeleted: isDeleted ?? this.isDeleted,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  ProductorRow copyWithCompanion(ProductoresCompanion data) {
    return ProductorRow(
      id: data.id.present ? data.id.value : this.id,
      rutaAcopioId: data.rutaAcopioId.present
          ? data.rutaAcopioId.value
          : this.rutaAcopioId,
      codigoProductor: data.codigoProductor.present
          ? data.codigoProductor.value
          : this.codigoProductor,
      nombreCompleto: data.nombreCompleto.present
          ? data.nombreCompleto.value
          : this.nombreCompleto,
      documentoIdentidad: data.documentoIdentidad.present
          ? data.documentoIdentidad.value
          : this.documentoIdentidad,
      telefono: data.telefono.present ? data.telefono.value : this.telefono,
      comunidad: data.comunidad.present ? data.comunidad.value : this.comunidad,
      estadoSync:
          data.estadoSync.present ? data.estadoSync.value : this.estadoSync,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductorRow(')
          ..write('id: $id, ')
          ..write('rutaAcopioId: $rutaAcopioId, ')
          ..write('codigoProductor: $codigoProductor, ')
          ..write('nombreCompleto: $nombreCompleto, ')
          ..write('documentoIdentidad: $documentoIdentidad, ')
          ..write('telefono: $telefono, ')
          ..write('comunidad: $comunidad, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('remoteId: $remoteId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      rutaAcopioId,
      codigoProductor,
      nombreCompleto,
      documentoIdentidad,
      telefono,
      comunidad,
      estadoSync,
      remoteId,
      syncStatus,
      updatedAtMs,
      isDeleted,
      fechaCreacion,
      fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductorRow &&
          other.id == this.id &&
          other.rutaAcopioId == this.rutaAcopioId &&
          other.codigoProductor == this.codigoProductor &&
          other.nombreCompleto == this.nombreCompleto &&
          other.documentoIdentidad == this.documentoIdentidad &&
          other.telefono == this.telefono &&
          other.comunidad == this.comunidad &&
          other.estadoSync == this.estadoSync &&
          other.remoteId == this.remoteId &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtMs == this.updatedAtMs &&
          other.isDeleted == this.isDeleted &&
          other.fechaCreacion == this.fechaCreacion &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class ProductoresCompanion extends UpdateCompanion<ProductorRow> {
  final Value<String> id;
  final Value<String> rutaAcopioId;
  final Value<String> codigoProductor;
  final Value<String> nombreCompleto;
  final Value<String> documentoIdentidad;
  final Value<String> telefono;
  final Value<String> comunidad;
  final Value<String> estadoSync;
  final Value<String?> remoteId;
  final Value<SyncStatus> syncStatus;
  final Value<int> updatedAtMs;
  final Value<bool> isDeleted;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> fechaActualizacion;
  final Value<int> rowid;
  const ProductoresCompanion({
    this.id = const Value.absent(),
    this.rutaAcopioId = const Value.absent(),
    this.codigoProductor = const Value.absent(),
    this.nombreCompleto = const Value.absent(),
    this.documentoIdentidad = const Value.absent(),
    this.telefono = const Value.absent(),
    this.comunidad = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductoresCompanion.insert({
    required String id,
    required String rutaAcopioId,
    required String codigoProductor,
    required String nombreCompleto,
    required String documentoIdentidad,
    this.telefono = const Value.absent(),
    required String comunidad,
    this.estadoSync = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        rutaAcopioId = Value(rutaAcopioId),
        codigoProductor = Value(codigoProductor),
        nombreCompleto = Value(nombreCompleto),
        documentoIdentidad = Value(documentoIdentidad),
        comunidad = Value(comunidad);
  static Insertable<ProductorRow> custom({
    Expression<String>? id,
    Expression<String>? rutaAcopioId,
    Expression<String>? codigoProductor,
    Expression<String>? nombreCompleto,
    Expression<String>? documentoIdentidad,
    Expression<String>? telefono,
    Expression<String>? comunidad,
    Expression<String>? estadoSync,
    Expression<String>? remoteId,
    Expression<int>? syncStatus,
    Expression<int>? updatedAtMs,
    Expression<bool>? isDeleted,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? fechaActualizacion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rutaAcopioId != null) 'ruta_acopio_id': rutaAcopioId,
      if (codigoProductor != null) 'codigo_productor': codigoProductor,
      if (nombreCompleto != null) 'nombre_completo': nombreCompleto,
      if (documentoIdentidad != null) 'documento_identidad': documentoIdentidad,
      if (telefono != null) 'telefono': telefono,
      if (comunidad != null) 'comunidad': comunidad,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (remoteId != null) 'remote_id': remoteId,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductoresCompanion copyWith(
      {Value<String>? id,
      Value<String>? rutaAcopioId,
      Value<String>? codigoProductor,
      Value<String>? nombreCompleto,
      Value<String>? documentoIdentidad,
      Value<String>? telefono,
      Value<String>? comunidad,
      Value<String>? estadoSync,
      Value<String?>? remoteId,
      Value<SyncStatus>? syncStatus,
      Value<int>? updatedAtMs,
      Value<bool>? isDeleted,
      Value<DateTime>? fechaCreacion,
      Value<DateTime>? fechaActualizacion,
      Value<int>? rowid}) {
    return ProductoresCompanion(
      id: id ?? this.id,
      rutaAcopioId: rutaAcopioId ?? this.rutaAcopioId,
      codigoProductor: codigoProductor ?? this.codigoProductor,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      documentoIdentidad: documentoIdentidad ?? this.documentoIdentidad,
      telefono: telefono ?? this.telefono,
      comunidad: comunidad ?? this.comunidad,
      estadoSync: estadoSync ?? this.estadoSync,
      remoteId: remoteId ?? this.remoteId,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      isDeleted: isDeleted ?? this.isDeleted,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (rutaAcopioId.present) {
      map['ruta_acopio_id'] = Variable<String>(rutaAcopioId.value);
    }
    if (codigoProductor.present) {
      map['codigo_productor'] = Variable<String>(codigoProductor.value);
    }
    if (nombreCompleto.present) {
      map['nombre_completo'] = Variable<String>(nombreCompleto.value);
    }
    if (documentoIdentidad.present) {
      map['documento_identidad'] = Variable<String>(documentoIdentidad.value);
    }
    if (telefono.present) {
      map['telefono'] = Variable<String>(telefono.value);
    }
    if (comunidad.present) {
      map['comunidad'] = Variable<String>(comunidad.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<String>(estadoSync.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<int>(
          $ProductoresTable.$convertersyncStatus.toSql(syncStatus.value));
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductoresCompanion(')
          ..write('id: $id, ')
          ..write('rutaAcopioId: $rutaAcopioId, ')
          ..write('codigoProductor: $codigoProductor, ')
          ..write('nombreCompleto: $nombreCompleto, ')
          ..write('documentoIdentidad: $documentoIdentidad, ')
          ..write('telefono: $telefono, ')
          ..write('comunidad: $comunidad, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('remoteId: $remoteId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntregasLecheTable extends EntregasLeche
    with TableInfo<$EntregasLecheTable, EntregaLecheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntregasLecheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _jornadaIdMeta =
      const VerificationMeta('jornadaId');
  @override
  late final GeneratedColumn<String> jornadaId = GeneratedColumn<String>(
      'jornada_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES jornadas (id) ON DELETE RESTRICT'));
  static const VerificationMeta _productorIdMeta =
      const VerificationMeta('productorId');
  @override
  late final GeneratedColumn<String> productorId = GeneratedColumn<String>(
      'productor_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES productores (id) ON DELETE RESTRICT'));
  static const VerificationMeta _recolectorIdMeta =
      const VerificationMeta('recolectorId');
  @override
  late final GeneratedColumn<String> recolectorId = GeneratedColumn<String>(
      'recolector_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES recolectores (id) ON DELETE RESTRICT'));
  static const VerificationMeta _codigoLoteTrazabilidadMeta =
      const VerificationMeta('codigoLoteTrazabilidad');
  @override
  late final GeneratedColumn<String> codigoLoteTrazabilidad =
      GeneratedColumn<String>('codigo_lote_trazabilidad', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: true,
          defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _origenOrdenoIdMeta =
      const VerificationMeta('origenOrdenoId');
  @override
  late final GeneratedColumn<String> origenOrdenoId = GeneratedColumn<String>(
      'origen_ordeno_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fechaHoraEntregaMeta =
      const VerificationMeta('fechaHoraEntrega');
  @override
  late final GeneratedColumn<DateTime> fechaHoraEntrega =
      GeneratedColumn<DateTime>('fecha_hora_entrega', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _cantidadLitrosMeta =
      const VerificationMeta('cantidadLitros');
  @override
  late final GeneratedColumn<double> cantidadLitros = GeneratedColumn<double>(
      'cantidad_litros', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _tipoEnvaseMeta =
      const VerificationMeta('tipoEnvase');
  @override
  late final GeneratedColumn<String> tipoEnvase = GeneratedColumn<String>(
      'tipo_envase', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _estadoOperativoMeta =
      const VerificationMeta('estadoOperativo');
  @override
  late final GeneratedColumn<String> estadoOperativo = GeneratedColumn<String>(
      'estado_operativo', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('REGISTRADA'));
  static const VerificationMeta _observacionesMeta =
      const VerificationMeta('observaciones');
  @override
  late final GeneratedColumn<String> observaciones = GeneratedColumn<String>(
      'observaciones', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _estadoSyncMeta =
      const VerificationMeta('estadoSync');
  @override
  late final GeneratedColumn<String> estadoSync = GeneratedColumn<String>(
      'estado_sync', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDIENTE'));
  static const VerificationMeta _remoteIdMeta =
      const VerificationMeta('remoteId');
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
      'remote_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, int> syncStatus =
      GeneratedColumn<int>('sync_status', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: false,
              defaultValue: const Constant(1))
          .withConverter<SyncStatus>($EntregasLecheTable.$convertersyncStatus);
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        jornadaId,
        productorId,
        recolectorId,
        codigoLoteTrazabilidad,
        origenOrdenoId,
        fechaHoraEntrega,
        cantidadLitros,
        tipoEnvase,
        estadoOperativo,
        observaciones,
        estadoSync,
        remoteId,
        syncStatus,
        updatedAtMs,
        isDeleted,
        fechaCreacion,
        fechaActualizacion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entregas_leche';
  @override
  VerificationContext validateIntegrity(Insertable<EntregaLecheRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('jornada_id')) {
      context.handle(_jornadaIdMeta,
          jornadaId.isAcceptableOrUnknown(data['jornada_id']!, _jornadaIdMeta));
    } else if (isInserting) {
      context.missing(_jornadaIdMeta);
    }
    if (data.containsKey('productor_id')) {
      context.handle(
          _productorIdMeta,
          productorId.isAcceptableOrUnknown(
              data['productor_id']!, _productorIdMeta));
    } else if (isInserting) {
      context.missing(_productorIdMeta);
    }
    if (data.containsKey('recolector_id')) {
      context.handle(
          _recolectorIdMeta,
          recolectorId.isAcceptableOrUnknown(
              data['recolector_id']!, _recolectorIdMeta));
    } else if (isInserting) {
      context.missing(_recolectorIdMeta);
    }
    if (data.containsKey('codigo_lote_trazabilidad')) {
      context.handle(
          _codigoLoteTrazabilidadMeta,
          codigoLoteTrazabilidad.isAcceptableOrUnknown(
              data['codigo_lote_trazabilidad']!, _codigoLoteTrazabilidadMeta));
    } else if (isInserting) {
      context.missing(_codigoLoteTrazabilidadMeta);
    }
    if (data.containsKey('origen_ordeno_id')) {
      context.handle(
          _origenOrdenoIdMeta,
          origenOrdenoId.isAcceptableOrUnknown(
              data['origen_ordeno_id']!, _origenOrdenoIdMeta));
    }
    if (data.containsKey('fecha_hora_entrega')) {
      context.handle(
          _fechaHoraEntregaMeta,
          fechaHoraEntrega.isAcceptableOrUnknown(
              data['fecha_hora_entrega']!, _fechaHoraEntregaMeta));
    } else if (isInserting) {
      context.missing(_fechaHoraEntregaMeta);
    }
    if (data.containsKey('cantidad_litros')) {
      context.handle(
          _cantidadLitrosMeta,
          cantidadLitros.isAcceptableOrUnknown(
              data['cantidad_litros']!, _cantidadLitrosMeta));
    } else if (isInserting) {
      context.missing(_cantidadLitrosMeta);
    }
    if (data.containsKey('tipo_envase')) {
      context.handle(
          _tipoEnvaseMeta,
          tipoEnvase.isAcceptableOrUnknown(
              data['tipo_envase']!, _tipoEnvaseMeta));
    } else if (isInserting) {
      context.missing(_tipoEnvaseMeta);
    }
    if (data.containsKey('estado_operativo')) {
      context.handle(
          _estadoOperativoMeta,
          estadoOperativo.isAcceptableOrUnknown(
              data['estado_operativo']!, _estadoOperativoMeta));
    }
    if (data.containsKey('observaciones')) {
      context.handle(
          _observacionesMeta,
          observaciones.isAcceptableOrUnknown(
              data['observaciones']!, _observacionesMeta));
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
          _estadoSyncMeta,
          estadoSync.isAcceptableOrUnknown(
              data['estado_sync']!, _estadoSyncMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(_remoteIdMeta,
          remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta));
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntregaLecheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntregaLecheRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      jornadaId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}jornada_id'])!,
      productorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}productor_id'])!,
      recolectorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recolector_id'])!,
      codigoLoteTrazabilidad: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}codigo_lote_trazabilidad'])!,
      origenOrdenoId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}origen_ordeno_id']),
      fechaHoraEntrega: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_hora_entrega'])!,
      cantidadLitros: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}cantidad_litros'])!,
      tipoEnvase: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tipo_envase'])!,
      estadoOperativo: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}estado_operativo'])!,
      observaciones: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}observaciones'])!,
      estadoSync: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado_sync'])!,
      remoteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remote_id']),
      syncStatus: $EntregasLecheTable.$convertersyncStatus.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.int, data['${effectivePrefix}sync_status'])!),
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $EntregasLecheTable createAlias(String alias) {
    return $EntregasLecheTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, int, int> $convertersyncStatus =
      const EnumIndexConverter<SyncStatus>(SyncStatus.values);
}

class EntregaLecheRow extends DataClass implements Insertable<EntregaLecheRow> {
  final String id;
  final String jornadaId;
  final String productorId;
  final String recolectorId;
  final String codigoLoteTrazabilidad;
  final String? origenOrdenoId;
  final DateTime fechaHoraEntrega;
  final double cantidadLitros;
  final String tipoEnvase;
  final String estadoOperativo;
  final String observaciones;
  final String estadoSync;
  final String? remoteId;
  final SyncStatus syncStatus;
  final int updatedAtMs;
  final bool isDeleted;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  const EntregaLecheRow(
      {required this.id,
      required this.jornadaId,
      required this.productorId,
      required this.recolectorId,
      required this.codigoLoteTrazabilidad,
      this.origenOrdenoId,
      required this.fechaHoraEntrega,
      required this.cantidadLitros,
      required this.tipoEnvase,
      required this.estadoOperativo,
      required this.observaciones,
      required this.estadoSync,
      this.remoteId,
      required this.syncStatus,
      required this.updatedAtMs,
      required this.isDeleted,
      required this.fechaCreacion,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['jornada_id'] = Variable<String>(jornadaId);
    map['productor_id'] = Variable<String>(productorId);
    map['recolector_id'] = Variable<String>(recolectorId);
    map['codigo_lote_trazabilidad'] = Variable<String>(codigoLoteTrazabilidad);
    if (!nullToAbsent || origenOrdenoId != null) {
      map['origen_ordeno_id'] = Variable<String>(origenOrdenoId);
    }
    map['fecha_hora_entrega'] = Variable<DateTime>(fechaHoraEntrega);
    map['cantidad_litros'] = Variable<double>(cantidadLitros);
    map['tipo_envase'] = Variable<String>(tipoEnvase);
    map['estado_operativo'] = Variable<String>(estadoOperativo);
    map['observaciones'] = Variable<String>(observaciones);
    map['estado_sync'] = Variable<String>(estadoSync);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    {
      map['sync_status'] = Variable<int>(
          $EntregasLecheTable.$convertersyncStatus.toSql(syncStatus));
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  EntregasLecheCompanion toCompanion(bool nullToAbsent) {
    return EntregasLecheCompanion(
      id: Value(id),
      jornadaId: Value(jornadaId),
      productorId: Value(productorId),
      recolectorId: Value(recolectorId),
      codigoLoteTrazabilidad: Value(codigoLoteTrazabilidad),
      origenOrdenoId: origenOrdenoId == null && nullToAbsent
          ? const Value.absent()
          : Value(origenOrdenoId),
      fechaHoraEntrega: Value(fechaHoraEntrega),
      cantidadLitros: Value(cantidadLitros),
      tipoEnvase: Value(tipoEnvase),
      estadoOperativo: Value(estadoOperativo),
      observaciones: Value(observaciones),
      estadoSync: Value(estadoSync),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      syncStatus: Value(syncStatus),
      updatedAtMs: Value(updatedAtMs),
      isDeleted: Value(isDeleted),
      fechaCreacion: Value(fechaCreacion),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory EntregaLecheRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntregaLecheRow(
      id: serializer.fromJson<String>(json['id']),
      jornadaId: serializer.fromJson<String>(json['jornadaId']),
      productorId: serializer.fromJson<String>(json['productorId']),
      recolectorId: serializer.fromJson<String>(json['recolectorId']),
      codigoLoteTrazabilidad:
          serializer.fromJson<String>(json['codigoLoteTrazabilidad']),
      origenOrdenoId: serializer.fromJson<String?>(json['origenOrdenoId']),
      fechaHoraEntrega: serializer.fromJson<DateTime>(json['fechaHoraEntrega']),
      cantidadLitros: serializer.fromJson<double>(json['cantidadLitros']),
      tipoEnvase: serializer.fromJson<String>(json['tipoEnvase']),
      estadoOperativo: serializer.fromJson<String>(json['estadoOperativo']),
      observaciones: serializer.fromJson<String>(json['observaciones']),
      estadoSync: serializer.fromJson<String>(json['estadoSync']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      syncStatus: $EntregasLecheTable.$convertersyncStatus
          .fromJson(serializer.fromJson<int>(json['syncStatus'])),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'jornadaId': serializer.toJson<String>(jornadaId),
      'productorId': serializer.toJson<String>(productorId),
      'recolectorId': serializer.toJson<String>(recolectorId),
      'codigoLoteTrazabilidad':
          serializer.toJson<String>(codigoLoteTrazabilidad),
      'origenOrdenoId': serializer.toJson<String?>(origenOrdenoId),
      'fechaHoraEntrega': serializer.toJson<DateTime>(fechaHoraEntrega),
      'cantidadLitros': serializer.toJson<double>(cantidadLitros),
      'tipoEnvase': serializer.toJson<String>(tipoEnvase),
      'estadoOperativo': serializer.toJson<String>(estadoOperativo),
      'observaciones': serializer.toJson<String>(observaciones),
      'estadoSync': serializer.toJson<String>(estadoSync),
      'remoteId': serializer.toJson<String?>(remoteId),
      'syncStatus': serializer.toJson<int>(
          $EntregasLecheTable.$convertersyncStatus.toJson(syncStatus)),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  EntregaLecheRow copyWith(
          {String? id,
          String? jornadaId,
          String? productorId,
          String? recolectorId,
          String? codigoLoteTrazabilidad,
          Value<String?> origenOrdenoId = const Value.absent(),
          DateTime? fechaHoraEntrega,
          double? cantidadLitros,
          String? tipoEnvase,
          String? estadoOperativo,
          String? observaciones,
          String? estadoSync,
          Value<String?> remoteId = const Value.absent(),
          SyncStatus? syncStatus,
          int? updatedAtMs,
          bool? isDeleted,
          DateTime? fechaCreacion,
          DateTime? fechaActualizacion}) =>
      EntregaLecheRow(
        id: id ?? this.id,
        jornadaId: jornadaId ?? this.jornadaId,
        productorId: productorId ?? this.productorId,
        recolectorId: recolectorId ?? this.recolectorId,
        codigoLoteTrazabilidad:
            codigoLoteTrazabilidad ?? this.codigoLoteTrazabilidad,
        origenOrdenoId:
            origenOrdenoId.present ? origenOrdenoId.value : this.origenOrdenoId,
        fechaHoraEntrega: fechaHoraEntrega ?? this.fechaHoraEntrega,
        cantidadLitros: cantidadLitros ?? this.cantidadLitros,
        tipoEnvase: tipoEnvase ?? this.tipoEnvase,
        estadoOperativo: estadoOperativo ?? this.estadoOperativo,
        observaciones: observaciones ?? this.observaciones,
        estadoSync: estadoSync ?? this.estadoSync,
        remoteId: remoteId.present ? remoteId.value : this.remoteId,
        syncStatus: syncStatus ?? this.syncStatus,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
        isDeleted: isDeleted ?? this.isDeleted,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  EntregaLecheRow copyWithCompanion(EntregasLecheCompanion data) {
    return EntregaLecheRow(
      id: data.id.present ? data.id.value : this.id,
      jornadaId: data.jornadaId.present ? data.jornadaId.value : this.jornadaId,
      productorId:
          data.productorId.present ? data.productorId.value : this.productorId,
      recolectorId: data.recolectorId.present
          ? data.recolectorId.value
          : this.recolectorId,
      codigoLoteTrazabilidad: data.codigoLoteTrazabilidad.present
          ? data.codigoLoteTrazabilidad.value
          : this.codigoLoteTrazabilidad,
      origenOrdenoId: data.origenOrdenoId.present
          ? data.origenOrdenoId.value
          : this.origenOrdenoId,
      fechaHoraEntrega: data.fechaHoraEntrega.present
          ? data.fechaHoraEntrega.value
          : this.fechaHoraEntrega,
      cantidadLitros: data.cantidadLitros.present
          ? data.cantidadLitros.value
          : this.cantidadLitros,
      tipoEnvase:
          data.tipoEnvase.present ? data.tipoEnvase.value : this.tipoEnvase,
      estadoOperativo: data.estadoOperativo.present
          ? data.estadoOperativo.value
          : this.estadoOperativo,
      observaciones: data.observaciones.present
          ? data.observaciones.value
          : this.observaciones,
      estadoSync:
          data.estadoSync.present ? data.estadoSync.value : this.estadoSync,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntregaLecheRow(')
          ..write('id: $id, ')
          ..write('jornadaId: $jornadaId, ')
          ..write('productorId: $productorId, ')
          ..write('recolectorId: $recolectorId, ')
          ..write('codigoLoteTrazabilidad: $codigoLoteTrazabilidad, ')
          ..write('origenOrdenoId: $origenOrdenoId, ')
          ..write('fechaHoraEntrega: $fechaHoraEntrega, ')
          ..write('cantidadLitros: $cantidadLitros, ')
          ..write('tipoEnvase: $tipoEnvase, ')
          ..write('estadoOperativo: $estadoOperativo, ')
          ..write('observaciones: $observaciones, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('remoteId: $remoteId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      jornadaId,
      productorId,
      recolectorId,
      codigoLoteTrazabilidad,
      origenOrdenoId,
      fechaHoraEntrega,
      cantidadLitros,
      tipoEnvase,
      estadoOperativo,
      observaciones,
      estadoSync,
      remoteId,
      syncStatus,
      updatedAtMs,
      isDeleted,
      fechaCreacion,
      fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntregaLecheRow &&
          other.id == this.id &&
          other.jornadaId == this.jornadaId &&
          other.productorId == this.productorId &&
          other.recolectorId == this.recolectorId &&
          other.codigoLoteTrazabilidad == this.codigoLoteTrazabilidad &&
          other.origenOrdenoId == this.origenOrdenoId &&
          other.fechaHoraEntrega == this.fechaHoraEntrega &&
          other.cantidadLitros == this.cantidadLitros &&
          other.tipoEnvase == this.tipoEnvase &&
          other.estadoOperativo == this.estadoOperativo &&
          other.observaciones == this.observaciones &&
          other.estadoSync == this.estadoSync &&
          other.remoteId == this.remoteId &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtMs == this.updatedAtMs &&
          other.isDeleted == this.isDeleted &&
          other.fechaCreacion == this.fechaCreacion &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class EntregasLecheCompanion extends UpdateCompanion<EntregaLecheRow> {
  final Value<String> id;
  final Value<String> jornadaId;
  final Value<String> productorId;
  final Value<String> recolectorId;
  final Value<String> codigoLoteTrazabilidad;
  final Value<String?> origenOrdenoId;
  final Value<DateTime> fechaHoraEntrega;
  final Value<double> cantidadLitros;
  final Value<String> tipoEnvase;
  final Value<String> estadoOperativo;
  final Value<String> observaciones;
  final Value<String> estadoSync;
  final Value<String?> remoteId;
  final Value<SyncStatus> syncStatus;
  final Value<int> updatedAtMs;
  final Value<bool> isDeleted;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> fechaActualizacion;
  final Value<int> rowid;
  const EntregasLecheCompanion({
    this.id = const Value.absent(),
    this.jornadaId = const Value.absent(),
    this.productorId = const Value.absent(),
    this.recolectorId = const Value.absent(),
    this.codigoLoteTrazabilidad = const Value.absent(),
    this.origenOrdenoId = const Value.absent(),
    this.fechaHoraEntrega = const Value.absent(),
    this.cantidadLitros = const Value.absent(),
    this.tipoEnvase = const Value.absent(),
    this.estadoOperativo = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntregasLecheCompanion.insert({
    required String id,
    required String jornadaId,
    required String productorId,
    required String recolectorId,
    required String codigoLoteTrazabilidad,
    this.origenOrdenoId = const Value.absent(),
    required DateTime fechaHoraEntrega,
    required double cantidadLitros,
    required String tipoEnvase,
    this.estadoOperativo = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        jornadaId = Value(jornadaId),
        productorId = Value(productorId),
        recolectorId = Value(recolectorId),
        codigoLoteTrazabilidad = Value(codigoLoteTrazabilidad),
        fechaHoraEntrega = Value(fechaHoraEntrega),
        cantidadLitros = Value(cantidadLitros),
        tipoEnvase = Value(tipoEnvase);
  static Insertable<EntregaLecheRow> custom({
    Expression<String>? id,
    Expression<String>? jornadaId,
    Expression<String>? productorId,
    Expression<String>? recolectorId,
    Expression<String>? codigoLoteTrazabilidad,
    Expression<String>? origenOrdenoId,
    Expression<DateTime>? fechaHoraEntrega,
    Expression<double>? cantidadLitros,
    Expression<String>? tipoEnvase,
    Expression<String>? estadoOperativo,
    Expression<String>? observaciones,
    Expression<String>? estadoSync,
    Expression<String>? remoteId,
    Expression<int>? syncStatus,
    Expression<int>? updatedAtMs,
    Expression<bool>? isDeleted,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? fechaActualizacion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jornadaId != null) 'jornada_id': jornadaId,
      if (productorId != null) 'productor_id': productorId,
      if (recolectorId != null) 'recolector_id': recolectorId,
      if (codigoLoteTrazabilidad != null)
        'codigo_lote_trazabilidad': codigoLoteTrazabilidad,
      if (origenOrdenoId != null) 'origen_ordeno_id': origenOrdenoId,
      if (fechaHoraEntrega != null) 'fecha_hora_entrega': fechaHoraEntrega,
      if (cantidadLitros != null) 'cantidad_litros': cantidadLitros,
      if (tipoEnvase != null) 'tipo_envase': tipoEnvase,
      if (estadoOperativo != null) 'estado_operativo': estadoOperativo,
      if (observaciones != null) 'observaciones': observaciones,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (remoteId != null) 'remote_id': remoteId,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntregasLecheCompanion copyWith(
      {Value<String>? id,
      Value<String>? jornadaId,
      Value<String>? productorId,
      Value<String>? recolectorId,
      Value<String>? codigoLoteTrazabilidad,
      Value<String?>? origenOrdenoId,
      Value<DateTime>? fechaHoraEntrega,
      Value<double>? cantidadLitros,
      Value<String>? tipoEnvase,
      Value<String>? estadoOperativo,
      Value<String>? observaciones,
      Value<String>? estadoSync,
      Value<String?>? remoteId,
      Value<SyncStatus>? syncStatus,
      Value<int>? updatedAtMs,
      Value<bool>? isDeleted,
      Value<DateTime>? fechaCreacion,
      Value<DateTime>? fechaActualizacion,
      Value<int>? rowid}) {
    return EntregasLecheCompanion(
      id: id ?? this.id,
      jornadaId: jornadaId ?? this.jornadaId,
      productorId: productorId ?? this.productorId,
      recolectorId: recolectorId ?? this.recolectorId,
      codigoLoteTrazabilidad:
          codigoLoteTrazabilidad ?? this.codigoLoteTrazabilidad,
      origenOrdenoId: origenOrdenoId ?? this.origenOrdenoId,
      fechaHoraEntrega: fechaHoraEntrega ?? this.fechaHoraEntrega,
      cantidadLitros: cantidadLitros ?? this.cantidadLitros,
      tipoEnvase: tipoEnvase ?? this.tipoEnvase,
      estadoOperativo: estadoOperativo ?? this.estadoOperativo,
      observaciones: observaciones ?? this.observaciones,
      estadoSync: estadoSync ?? this.estadoSync,
      remoteId: remoteId ?? this.remoteId,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      isDeleted: isDeleted ?? this.isDeleted,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (jornadaId.present) {
      map['jornada_id'] = Variable<String>(jornadaId.value);
    }
    if (productorId.present) {
      map['productor_id'] = Variable<String>(productorId.value);
    }
    if (recolectorId.present) {
      map['recolector_id'] = Variable<String>(recolectorId.value);
    }
    if (codigoLoteTrazabilidad.present) {
      map['codigo_lote_trazabilidad'] =
          Variable<String>(codigoLoteTrazabilidad.value);
    }
    if (origenOrdenoId.present) {
      map['origen_ordeno_id'] = Variable<String>(origenOrdenoId.value);
    }
    if (fechaHoraEntrega.present) {
      map['fecha_hora_entrega'] = Variable<DateTime>(fechaHoraEntrega.value);
    }
    if (cantidadLitros.present) {
      map['cantidad_litros'] = Variable<double>(cantidadLitros.value);
    }
    if (tipoEnvase.present) {
      map['tipo_envase'] = Variable<String>(tipoEnvase.value);
    }
    if (estadoOperativo.present) {
      map['estado_operativo'] = Variable<String>(estadoOperativo.value);
    }
    if (observaciones.present) {
      map['observaciones'] = Variable<String>(observaciones.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<String>(estadoSync.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<int>(
          $EntregasLecheTable.$convertersyncStatus.toSql(syncStatus.value));
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntregasLecheCompanion(')
          ..write('id: $id, ')
          ..write('jornadaId: $jornadaId, ')
          ..write('productorId: $productorId, ')
          ..write('recolectorId: $recolectorId, ')
          ..write('codigoLoteTrazabilidad: $codigoLoteTrazabilidad, ')
          ..write('origenOrdenoId: $origenOrdenoId, ')
          ..write('fechaHoraEntrega: $fechaHoraEntrega, ')
          ..write('cantidadLitros: $cantidadLitros, ')
          ..write('tipoEnvase: $tipoEnvase, ')
          ..write('estadoOperativo: $estadoOperativo, ')
          ..write('observaciones: $observaciones, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('remoteId: $remoteId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntregasDeclaradasTable extends EntregasDeclaradas
    with TableInfo<$EntregasDeclaradasTable, EntregaDeclaradaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntregasDeclaradasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _productorIdMeta =
      const VerificationMeta('productorId');
  @override
  late final GeneratedColumn<String> productorId = GeneratedColumn<String>(
      'productor_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES productores (id) ON DELETE RESTRICT'));
  static const VerificationMeta _compradorNombreMeta =
      const VerificationMeta('compradorNombre');
  @override
  late final GeneratedColumn<String> compradorNombre = GeneratedColumn<String>(
      'comprador_nombre', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _origenOrdenoIdMeta =
      const VerificationMeta('origenOrdenoId');
  @override
  late final GeneratedColumn<String> origenOrdenoId = GeneratedColumn<String>(
      'origen_ordeno_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fechaHoraUtcMeta =
      const VerificationMeta('fechaHoraUtc');
  @override
  late final GeneratedColumn<DateTime> fechaHoraUtc = GeneratedColumn<DateTime>(
      'fecha_hora_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _litrosMeta = const VerificationMeta('litros');
  @override
  late final GeneratedColumn<double> litros = GeneratedColumn<double>(
      'litros', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _precioPactadoBsMeta =
      const VerificationMeta('precioPactadoBs');
  @override
  late final GeneratedColumn<double> precioPactadoBs = GeneratedColumn<double>(
      'precio_pactado_bs', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
      'estado', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('DECLARADA'));
  static const VerificationMeta _observacionesMeta =
      const VerificationMeta('observaciones');
  @override
  late final GeneratedColumn<String> observaciones = GeneratedColumn<String>(
      'observaciones', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _remoteIdMeta =
      const VerificationMeta('remoteId');
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
      'remote_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, int> syncStatus =
      GeneratedColumn<int>('sync_status', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: false,
              defaultValue: const Constant(1))
          .withConverter<SyncStatus>(
              $EntregasDeclaradasTable.$convertersyncStatus);
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        productorId,
        compradorNombre,
        origenOrdenoId,
        fechaHoraUtc,
        litros,
        precioPactadoBs,
        estado,
        observaciones,
        remoteId,
        syncStatus,
        updatedAtMs,
        isDeleted,
        fechaCreacion,
        fechaActualizacion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entregas_declaradas';
  @override
  VerificationContext validateIntegrity(
      Insertable<EntregaDeclaradaRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('productor_id')) {
      context.handle(
          _productorIdMeta,
          productorId.isAcceptableOrUnknown(
              data['productor_id']!, _productorIdMeta));
    } else if (isInserting) {
      context.missing(_productorIdMeta);
    }
    if (data.containsKey('comprador_nombre')) {
      context.handle(
          _compradorNombreMeta,
          compradorNombre.isAcceptableOrUnknown(
              data['comprador_nombre']!, _compradorNombreMeta));
    }
    if (data.containsKey('origen_ordeno_id')) {
      context.handle(
          _origenOrdenoIdMeta,
          origenOrdenoId.isAcceptableOrUnknown(
              data['origen_ordeno_id']!, _origenOrdenoIdMeta));
    }
    if (data.containsKey('fecha_hora_utc')) {
      context.handle(
          _fechaHoraUtcMeta,
          fechaHoraUtc.isAcceptableOrUnknown(
              data['fecha_hora_utc']!, _fechaHoraUtcMeta));
    } else if (isInserting) {
      context.missing(_fechaHoraUtcMeta);
    }
    if (data.containsKey('litros')) {
      context.handle(_litrosMeta,
          litros.isAcceptableOrUnknown(data['litros']!, _litrosMeta));
    } else if (isInserting) {
      context.missing(_litrosMeta);
    }
    if (data.containsKey('precio_pactado_bs')) {
      context.handle(
          _precioPactadoBsMeta,
          precioPactadoBs.isAcceptableOrUnknown(
              data['precio_pactado_bs']!, _precioPactadoBsMeta));
    }
    if (data.containsKey('estado')) {
      context.handle(_estadoMeta,
          estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta));
    }
    if (data.containsKey('observaciones')) {
      context.handle(
          _observacionesMeta,
          observaciones.isAcceptableOrUnknown(
              data['observaciones']!, _observacionesMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(_remoteIdMeta,
          remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta));
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntregaDeclaradaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntregaDeclaradaRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      productorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}productor_id'])!,
      compradorNombre: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}comprador_nombre']),
      origenOrdenoId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}origen_ordeno_id']),
      fechaHoraUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_hora_utc'])!,
      litros: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}litros'])!,
      precioPactadoBs: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}precio_pactado_bs']),
      estado: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado'])!,
      observaciones: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}observaciones'])!,
      remoteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remote_id']),
      syncStatus: $EntregasDeclaradasTable.$convertersyncStatus.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.int, data['${effectivePrefix}sync_status'])!),
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $EntregasDeclaradasTable createAlias(String alias) {
    return $EntregasDeclaradasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, int, int> $convertersyncStatus =
      const EnumIndexConverter<SyncStatus>(SyncStatus.values);
}

class EntregaDeclaradaRow extends DataClass
    implements Insertable<EntregaDeclaradaRow> {
  final String id;
  final String productorId;
  final String? compradorNombre;
  final String? origenOrdenoId;
  final DateTime fechaHoraUtc;
  final double litros;
  final double? precioPactadoBs;
  final String estado;
  final String observaciones;
  final String? remoteId;
  final SyncStatus syncStatus;
  final int updatedAtMs;
  final bool isDeleted;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  const EntregaDeclaradaRow(
      {required this.id,
      required this.productorId,
      this.compradorNombre,
      this.origenOrdenoId,
      required this.fechaHoraUtc,
      required this.litros,
      this.precioPactadoBs,
      required this.estado,
      required this.observaciones,
      this.remoteId,
      required this.syncStatus,
      required this.updatedAtMs,
      required this.isDeleted,
      required this.fechaCreacion,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['productor_id'] = Variable<String>(productorId);
    if (!nullToAbsent || compradorNombre != null) {
      map['comprador_nombre'] = Variable<String>(compradorNombre);
    }
    if (!nullToAbsent || origenOrdenoId != null) {
      map['origen_ordeno_id'] = Variable<String>(origenOrdenoId);
    }
    map['fecha_hora_utc'] = Variable<DateTime>(fechaHoraUtc);
    map['litros'] = Variable<double>(litros);
    if (!nullToAbsent || precioPactadoBs != null) {
      map['precio_pactado_bs'] = Variable<double>(precioPactadoBs);
    }
    map['estado'] = Variable<String>(estado);
    map['observaciones'] = Variable<String>(observaciones);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    {
      map['sync_status'] = Variable<int>(
          $EntregasDeclaradasTable.$convertersyncStatus.toSql(syncStatus));
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  EntregasDeclaradasCompanion toCompanion(bool nullToAbsent) {
    return EntregasDeclaradasCompanion(
      id: Value(id),
      productorId: Value(productorId),
      compradorNombre: compradorNombre == null && nullToAbsent
          ? const Value.absent()
          : Value(compradorNombre),
      origenOrdenoId: origenOrdenoId == null && nullToAbsent
          ? const Value.absent()
          : Value(origenOrdenoId),
      fechaHoraUtc: Value(fechaHoraUtc),
      litros: Value(litros),
      precioPactadoBs: precioPactadoBs == null && nullToAbsent
          ? const Value.absent()
          : Value(precioPactadoBs),
      estado: Value(estado),
      observaciones: Value(observaciones),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      syncStatus: Value(syncStatus),
      updatedAtMs: Value(updatedAtMs),
      isDeleted: Value(isDeleted),
      fechaCreacion: Value(fechaCreacion),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory EntregaDeclaradaRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntregaDeclaradaRow(
      id: serializer.fromJson<String>(json['id']),
      productorId: serializer.fromJson<String>(json['productorId']),
      compradorNombre: serializer.fromJson<String?>(json['compradorNombre']),
      origenOrdenoId: serializer.fromJson<String?>(json['origenOrdenoId']),
      fechaHoraUtc: serializer.fromJson<DateTime>(json['fechaHoraUtc']),
      litros: serializer.fromJson<double>(json['litros']),
      precioPactadoBs: serializer.fromJson<double?>(json['precioPactadoBs']),
      estado: serializer.fromJson<String>(json['estado']),
      observaciones: serializer.fromJson<String>(json['observaciones']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      syncStatus: $EntregasDeclaradasTable.$convertersyncStatus
          .fromJson(serializer.fromJson<int>(json['syncStatus'])),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productorId': serializer.toJson<String>(productorId),
      'compradorNombre': serializer.toJson<String?>(compradorNombre),
      'origenOrdenoId': serializer.toJson<String?>(origenOrdenoId),
      'fechaHoraUtc': serializer.toJson<DateTime>(fechaHoraUtc),
      'litros': serializer.toJson<double>(litros),
      'precioPactadoBs': serializer.toJson<double?>(precioPactadoBs),
      'estado': serializer.toJson<String>(estado),
      'observaciones': serializer.toJson<String>(observaciones),
      'remoteId': serializer.toJson<String?>(remoteId),
      'syncStatus': serializer.toJson<int>(
          $EntregasDeclaradasTable.$convertersyncStatus.toJson(syncStatus)),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  EntregaDeclaradaRow copyWith(
          {String? id,
          String? productorId,
          Value<String?> compradorNombre = const Value.absent(),
          Value<String?> origenOrdenoId = const Value.absent(),
          DateTime? fechaHoraUtc,
          double? litros,
          Value<double?> precioPactadoBs = const Value.absent(),
          String? estado,
          String? observaciones,
          Value<String?> remoteId = const Value.absent(),
          SyncStatus? syncStatus,
          int? updatedAtMs,
          bool? isDeleted,
          DateTime? fechaCreacion,
          DateTime? fechaActualizacion}) =>
      EntregaDeclaradaRow(
        id: id ?? this.id,
        productorId: productorId ?? this.productorId,
        compradorNombre: compradorNombre.present
            ? compradorNombre.value
            : this.compradorNombre,
        origenOrdenoId:
            origenOrdenoId.present ? origenOrdenoId.value : this.origenOrdenoId,
        fechaHoraUtc: fechaHoraUtc ?? this.fechaHoraUtc,
        litros: litros ?? this.litros,
        precioPactadoBs: precioPactadoBs.present
            ? precioPactadoBs.value
            : this.precioPactadoBs,
        estado: estado ?? this.estado,
        observaciones: observaciones ?? this.observaciones,
        remoteId: remoteId.present ? remoteId.value : this.remoteId,
        syncStatus: syncStatus ?? this.syncStatus,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
        isDeleted: isDeleted ?? this.isDeleted,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  EntregaDeclaradaRow copyWithCompanion(EntregasDeclaradasCompanion data) {
    return EntregaDeclaradaRow(
      id: data.id.present ? data.id.value : this.id,
      productorId:
          data.productorId.present ? data.productorId.value : this.productorId,
      compradorNombre: data.compradorNombre.present
          ? data.compradorNombre.value
          : this.compradorNombre,
      origenOrdenoId: data.origenOrdenoId.present
          ? data.origenOrdenoId.value
          : this.origenOrdenoId,
      fechaHoraUtc: data.fechaHoraUtc.present
          ? data.fechaHoraUtc.value
          : this.fechaHoraUtc,
      litros: data.litros.present ? data.litros.value : this.litros,
      precioPactadoBs: data.precioPactadoBs.present
          ? data.precioPactadoBs.value
          : this.precioPactadoBs,
      estado: data.estado.present ? data.estado.value : this.estado,
      observaciones: data.observaciones.present
          ? data.observaciones.value
          : this.observaciones,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntregaDeclaradaRow(')
          ..write('id: $id, ')
          ..write('productorId: $productorId, ')
          ..write('compradorNombre: $compradorNombre, ')
          ..write('origenOrdenoId: $origenOrdenoId, ')
          ..write('fechaHoraUtc: $fechaHoraUtc, ')
          ..write('litros: $litros, ')
          ..write('precioPactadoBs: $precioPactadoBs, ')
          ..write('estado: $estado, ')
          ..write('observaciones: $observaciones, ')
          ..write('remoteId: $remoteId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      productorId,
      compradorNombre,
      origenOrdenoId,
      fechaHoraUtc,
      litros,
      precioPactadoBs,
      estado,
      observaciones,
      remoteId,
      syncStatus,
      updatedAtMs,
      isDeleted,
      fechaCreacion,
      fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntregaDeclaradaRow &&
          other.id == this.id &&
          other.productorId == this.productorId &&
          other.compradorNombre == this.compradorNombre &&
          other.origenOrdenoId == this.origenOrdenoId &&
          other.fechaHoraUtc == this.fechaHoraUtc &&
          other.litros == this.litros &&
          other.precioPactadoBs == this.precioPactadoBs &&
          other.estado == this.estado &&
          other.observaciones == this.observaciones &&
          other.remoteId == this.remoteId &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtMs == this.updatedAtMs &&
          other.isDeleted == this.isDeleted &&
          other.fechaCreacion == this.fechaCreacion &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class EntregasDeclaradasCompanion extends UpdateCompanion<EntregaDeclaradaRow> {
  final Value<String> id;
  final Value<String> productorId;
  final Value<String?> compradorNombre;
  final Value<String?> origenOrdenoId;
  final Value<DateTime> fechaHoraUtc;
  final Value<double> litros;
  final Value<double?> precioPactadoBs;
  final Value<String> estado;
  final Value<String> observaciones;
  final Value<String?> remoteId;
  final Value<SyncStatus> syncStatus;
  final Value<int> updatedAtMs;
  final Value<bool> isDeleted;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> fechaActualizacion;
  final Value<int> rowid;
  const EntregasDeclaradasCompanion({
    this.id = const Value.absent(),
    this.productorId = const Value.absent(),
    this.compradorNombre = const Value.absent(),
    this.origenOrdenoId = const Value.absent(),
    this.fechaHoraUtc = const Value.absent(),
    this.litros = const Value.absent(),
    this.precioPactadoBs = const Value.absent(),
    this.estado = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntregasDeclaradasCompanion.insert({
    required String id,
    required String productorId,
    this.compradorNombre = const Value.absent(),
    this.origenOrdenoId = const Value.absent(),
    required DateTime fechaHoraUtc,
    required double litros,
    this.precioPactadoBs = const Value.absent(),
    this.estado = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        productorId = Value(productorId),
        fechaHoraUtc = Value(fechaHoraUtc),
        litros = Value(litros);
  static Insertable<EntregaDeclaradaRow> custom({
    Expression<String>? id,
    Expression<String>? productorId,
    Expression<String>? compradorNombre,
    Expression<String>? origenOrdenoId,
    Expression<DateTime>? fechaHoraUtc,
    Expression<double>? litros,
    Expression<double>? precioPactadoBs,
    Expression<String>? estado,
    Expression<String>? observaciones,
    Expression<String>? remoteId,
    Expression<int>? syncStatus,
    Expression<int>? updatedAtMs,
    Expression<bool>? isDeleted,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? fechaActualizacion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productorId != null) 'productor_id': productorId,
      if (compradorNombre != null) 'comprador_nombre': compradorNombre,
      if (origenOrdenoId != null) 'origen_ordeno_id': origenOrdenoId,
      if (fechaHoraUtc != null) 'fecha_hora_utc': fechaHoraUtc,
      if (litros != null) 'litros': litros,
      if (precioPactadoBs != null) 'precio_pactado_bs': precioPactadoBs,
      if (estado != null) 'estado': estado,
      if (observaciones != null) 'observaciones': observaciones,
      if (remoteId != null) 'remote_id': remoteId,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntregasDeclaradasCompanion copyWith(
      {Value<String>? id,
      Value<String>? productorId,
      Value<String?>? compradorNombre,
      Value<String?>? origenOrdenoId,
      Value<DateTime>? fechaHoraUtc,
      Value<double>? litros,
      Value<double?>? precioPactadoBs,
      Value<String>? estado,
      Value<String>? observaciones,
      Value<String?>? remoteId,
      Value<SyncStatus>? syncStatus,
      Value<int>? updatedAtMs,
      Value<bool>? isDeleted,
      Value<DateTime>? fechaCreacion,
      Value<DateTime>? fechaActualizacion,
      Value<int>? rowid}) {
    return EntregasDeclaradasCompanion(
      id: id ?? this.id,
      productorId: productorId ?? this.productorId,
      compradorNombre: compradorNombre ?? this.compradorNombre,
      origenOrdenoId: origenOrdenoId ?? this.origenOrdenoId,
      fechaHoraUtc: fechaHoraUtc ?? this.fechaHoraUtc,
      litros: litros ?? this.litros,
      precioPactadoBs: precioPactadoBs ?? this.precioPactadoBs,
      estado: estado ?? this.estado,
      observaciones: observaciones ?? this.observaciones,
      remoteId: remoteId ?? this.remoteId,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      isDeleted: isDeleted ?? this.isDeleted,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productorId.present) {
      map['productor_id'] = Variable<String>(productorId.value);
    }
    if (compradorNombre.present) {
      map['comprador_nombre'] = Variable<String>(compradorNombre.value);
    }
    if (origenOrdenoId.present) {
      map['origen_ordeno_id'] = Variable<String>(origenOrdenoId.value);
    }
    if (fechaHoraUtc.present) {
      map['fecha_hora_utc'] = Variable<DateTime>(fechaHoraUtc.value);
    }
    if (litros.present) {
      map['litros'] = Variable<double>(litros.value);
    }
    if (precioPactadoBs.present) {
      map['precio_pactado_bs'] = Variable<double>(precioPactadoBs.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (observaciones.present) {
      map['observaciones'] = Variable<String>(observaciones.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<int>($EntregasDeclaradasTable
          .$convertersyncStatus
          .toSql(syncStatus.value));
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntregasDeclaradasCompanion(')
          ..write('id: $id, ')
          ..write('productorId: $productorId, ')
          ..write('compradorNombre: $compradorNombre, ')
          ..write('origenOrdenoId: $origenOrdenoId, ')
          ..write('fechaHoraUtc: $fechaHoraUtc, ')
          ..write('litros: $litros, ')
          ..write('precioPactadoBs: $precioPactadoBs, ')
          ..write('estado: $estado, ')
          ..write('observaciones: $observaciones, ')
          ..write('remoteId: $remoteId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ControlesCalidadTable extends ControlesCalidad
    with TableInfo<$ControlesCalidadTable, ControlCalidadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ControlesCalidadTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entregaLecheIdMeta =
      const VerificationMeta('entregaLecheId');
  @override
  late final GeneratedColumn<String> entregaLecheId = GeneratedColumn<String>(
      'entrega_leche_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES entregas_leche (id) ON DELETE CASCADE'));
  static const VerificationMeta _temperaturaCelsiusMeta =
      const VerificationMeta('temperaturaCelsius');
  @override
  late final GeneratedColumn<double> temperaturaCelsius =
      GeneratedColumn<double>('temperatura_celsius', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _pruebaAlcoholAprobadaMeta =
      const VerificationMeta('pruebaAlcoholAprobada');
  @override
  late final GeneratedColumn<bool> pruebaAlcoholAprobada =
      GeneratedColumn<bool>('prueba_alcohol_aprobada', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: true,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("prueba_alcohol_aprobada" IN (0, 1))'));
  static const VerificationMeta _densidadMeta =
      const VerificationMeta('densidad');
  @override
  late final GeneratedColumn<double> densidad = GeneratedColumn<double>(
      'densidad', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _motivoRechazoMeta =
      const VerificationMeta('motivoRechazo');
  @override
  late final GeneratedColumn<String> motivoRechazo = GeneratedColumn<String>(
      'motivo_rechazo', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _observacionesMeta =
      const VerificationMeta('observaciones');
  @override
  late final GeneratedColumn<String> observaciones = GeneratedColumn<String>(
      'observaciones', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _fechaEvaluacionMeta =
      const VerificationMeta('fechaEvaluacion');
  @override
  late final GeneratedColumn<DateTime> fechaEvaluacion =
      GeneratedColumn<DateTime>('fecha_evaluacion', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _estadoSyncMeta =
      const VerificationMeta('estadoSync');
  @override
  late final GeneratedColumn<String> estadoSync = GeneratedColumn<String>(
      'estado_sync', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDIENTE'));
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entregaLecheId,
        temperaturaCelsius,
        pruebaAlcoholAprobada,
        densidad,
        motivoRechazo,
        observaciones,
        fechaEvaluacion,
        estadoSync,
        fechaCreacion,
        fechaActualizacion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'controles_calidad';
  @override
  VerificationContext validateIntegrity(Insertable<ControlCalidadRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entrega_leche_id')) {
      context.handle(
          _entregaLecheIdMeta,
          entregaLecheId.isAcceptableOrUnknown(
              data['entrega_leche_id']!, _entregaLecheIdMeta));
    } else if (isInserting) {
      context.missing(_entregaLecheIdMeta);
    }
    if (data.containsKey('temperatura_celsius')) {
      context.handle(
          _temperaturaCelsiusMeta,
          temperaturaCelsius.isAcceptableOrUnknown(
              data['temperatura_celsius']!, _temperaturaCelsiusMeta));
    } else if (isInserting) {
      context.missing(_temperaturaCelsiusMeta);
    }
    if (data.containsKey('prueba_alcohol_aprobada')) {
      context.handle(
          _pruebaAlcoholAprobadaMeta,
          pruebaAlcoholAprobada.isAcceptableOrUnknown(
              data['prueba_alcohol_aprobada']!, _pruebaAlcoholAprobadaMeta));
    } else if (isInserting) {
      context.missing(_pruebaAlcoholAprobadaMeta);
    }
    if (data.containsKey('densidad')) {
      context.handle(_densidadMeta,
          densidad.isAcceptableOrUnknown(data['densidad']!, _densidadMeta));
    } else if (isInserting) {
      context.missing(_densidadMeta);
    }
    if (data.containsKey('motivo_rechazo')) {
      context.handle(
          _motivoRechazoMeta,
          motivoRechazo.isAcceptableOrUnknown(
              data['motivo_rechazo']!, _motivoRechazoMeta));
    }
    if (data.containsKey('observaciones')) {
      context.handle(
          _observacionesMeta,
          observaciones.isAcceptableOrUnknown(
              data['observaciones']!, _observacionesMeta));
    }
    if (data.containsKey('fecha_evaluacion')) {
      context.handle(
          _fechaEvaluacionMeta,
          fechaEvaluacion.isAcceptableOrUnknown(
              data['fecha_evaluacion']!, _fechaEvaluacionMeta));
    } else if (isInserting) {
      context.missing(_fechaEvaluacionMeta);
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
          _estadoSyncMeta,
          estadoSync.isAcceptableOrUnknown(
              data['estado_sync']!, _estadoSyncMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ControlCalidadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ControlCalidadRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      entregaLecheId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}entrega_leche_id'])!,
      temperaturaCelsius: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}temperatura_celsius'])!,
      pruebaAlcoholAprobada: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}prueba_alcohol_aprobada'])!,
      densidad: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}densidad'])!,
      motivoRechazo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}motivo_rechazo']),
      observaciones: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}observaciones'])!,
      fechaEvaluacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_evaluacion'])!,
      estadoSync: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado_sync'])!,
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $ControlesCalidadTable createAlias(String alias) {
    return $ControlesCalidadTable(attachedDatabase, alias);
  }
}

class ControlCalidadRow extends DataClass
    implements Insertable<ControlCalidadRow> {
  final String id;
  final String entregaLecheId;
  final double temperaturaCelsius;
  final bool pruebaAlcoholAprobada;
  final double densidad;
  final String? motivoRechazo;
  final String observaciones;
  final DateTime fechaEvaluacion;
  final String estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  const ControlCalidadRow(
      {required this.id,
      required this.entregaLecheId,
      required this.temperaturaCelsius,
      required this.pruebaAlcoholAprobada,
      required this.densidad,
      this.motivoRechazo,
      required this.observaciones,
      required this.fechaEvaluacion,
      required this.estadoSync,
      required this.fechaCreacion,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entrega_leche_id'] = Variable<String>(entregaLecheId);
    map['temperatura_celsius'] = Variable<double>(temperaturaCelsius);
    map['prueba_alcohol_aprobada'] = Variable<bool>(pruebaAlcoholAprobada);
    map['densidad'] = Variable<double>(densidad);
    if (!nullToAbsent || motivoRechazo != null) {
      map['motivo_rechazo'] = Variable<String>(motivoRechazo);
    }
    map['observaciones'] = Variable<String>(observaciones);
    map['fecha_evaluacion'] = Variable<DateTime>(fechaEvaluacion);
    map['estado_sync'] = Variable<String>(estadoSync);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  ControlesCalidadCompanion toCompanion(bool nullToAbsent) {
    return ControlesCalidadCompanion(
      id: Value(id),
      entregaLecheId: Value(entregaLecheId),
      temperaturaCelsius: Value(temperaturaCelsius),
      pruebaAlcoholAprobada: Value(pruebaAlcoholAprobada),
      densidad: Value(densidad),
      motivoRechazo: motivoRechazo == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoRechazo),
      observaciones: Value(observaciones),
      fechaEvaluacion: Value(fechaEvaluacion),
      estadoSync: Value(estadoSync),
      fechaCreacion: Value(fechaCreacion),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory ControlCalidadRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ControlCalidadRow(
      id: serializer.fromJson<String>(json['id']),
      entregaLecheId: serializer.fromJson<String>(json['entregaLecheId']),
      temperaturaCelsius:
          serializer.fromJson<double>(json['temperaturaCelsius']),
      pruebaAlcoholAprobada:
          serializer.fromJson<bool>(json['pruebaAlcoholAprobada']),
      densidad: serializer.fromJson<double>(json['densidad']),
      motivoRechazo: serializer.fromJson<String?>(json['motivoRechazo']),
      observaciones: serializer.fromJson<String>(json['observaciones']),
      fechaEvaluacion: serializer.fromJson<DateTime>(json['fechaEvaluacion']),
      estadoSync: serializer.fromJson<String>(json['estadoSync']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entregaLecheId': serializer.toJson<String>(entregaLecheId),
      'temperaturaCelsius': serializer.toJson<double>(temperaturaCelsius),
      'pruebaAlcoholAprobada': serializer.toJson<bool>(pruebaAlcoholAprobada),
      'densidad': serializer.toJson<double>(densidad),
      'motivoRechazo': serializer.toJson<String?>(motivoRechazo),
      'observaciones': serializer.toJson<String>(observaciones),
      'fechaEvaluacion': serializer.toJson<DateTime>(fechaEvaluacion),
      'estadoSync': serializer.toJson<String>(estadoSync),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  ControlCalidadRow copyWith(
          {String? id,
          String? entregaLecheId,
          double? temperaturaCelsius,
          bool? pruebaAlcoholAprobada,
          double? densidad,
          Value<String?> motivoRechazo = const Value.absent(),
          String? observaciones,
          DateTime? fechaEvaluacion,
          String? estadoSync,
          DateTime? fechaCreacion,
          DateTime? fechaActualizacion}) =>
      ControlCalidadRow(
        id: id ?? this.id,
        entregaLecheId: entregaLecheId ?? this.entregaLecheId,
        temperaturaCelsius: temperaturaCelsius ?? this.temperaturaCelsius,
        pruebaAlcoholAprobada:
            pruebaAlcoholAprobada ?? this.pruebaAlcoholAprobada,
        densidad: densidad ?? this.densidad,
        motivoRechazo:
            motivoRechazo.present ? motivoRechazo.value : this.motivoRechazo,
        observaciones: observaciones ?? this.observaciones,
        fechaEvaluacion: fechaEvaluacion ?? this.fechaEvaluacion,
        estadoSync: estadoSync ?? this.estadoSync,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  ControlCalidadRow copyWithCompanion(ControlesCalidadCompanion data) {
    return ControlCalidadRow(
      id: data.id.present ? data.id.value : this.id,
      entregaLecheId: data.entregaLecheId.present
          ? data.entregaLecheId.value
          : this.entregaLecheId,
      temperaturaCelsius: data.temperaturaCelsius.present
          ? data.temperaturaCelsius.value
          : this.temperaturaCelsius,
      pruebaAlcoholAprobada: data.pruebaAlcoholAprobada.present
          ? data.pruebaAlcoholAprobada.value
          : this.pruebaAlcoholAprobada,
      densidad: data.densidad.present ? data.densidad.value : this.densidad,
      motivoRechazo: data.motivoRechazo.present
          ? data.motivoRechazo.value
          : this.motivoRechazo,
      observaciones: data.observaciones.present
          ? data.observaciones.value
          : this.observaciones,
      fechaEvaluacion: data.fechaEvaluacion.present
          ? data.fechaEvaluacion.value
          : this.fechaEvaluacion,
      estadoSync:
          data.estadoSync.present ? data.estadoSync.value : this.estadoSync,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ControlCalidadRow(')
          ..write('id: $id, ')
          ..write('entregaLecheId: $entregaLecheId, ')
          ..write('temperaturaCelsius: $temperaturaCelsius, ')
          ..write('pruebaAlcoholAprobada: $pruebaAlcoholAprobada, ')
          ..write('densidad: $densidad, ')
          ..write('motivoRechazo: $motivoRechazo, ')
          ..write('observaciones: $observaciones, ')
          ..write('fechaEvaluacion: $fechaEvaluacion, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      entregaLecheId,
      temperaturaCelsius,
      pruebaAlcoholAprobada,
      densidad,
      motivoRechazo,
      observaciones,
      fechaEvaluacion,
      estadoSync,
      fechaCreacion,
      fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ControlCalidadRow &&
          other.id == this.id &&
          other.entregaLecheId == this.entregaLecheId &&
          other.temperaturaCelsius == this.temperaturaCelsius &&
          other.pruebaAlcoholAprobada == this.pruebaAlcoholAprobada &&
          other.densidad == this.densidad &&
          other.motivoRechazo == this.motivoRechazo &&
          other.observaciones == this.observaciones &&
          other.fechaEvaluacion == this.fechaEvaluacion &&
          other.estadoSync == this.estadoSync &&
          other.fechaCreacion == this.fechaCreacion &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class ControlesCalidadCompanion extends UpdateCompanion<ControlCalidadRow> {
  final Value<String> id;
  final Value<String> entregaLecheId;
  final Value<double> temperaturaCelsius;
  final Value<bool> pruebaAlcoholAprobada;
  final Value<double> densidad;
  final Value<String?> motivoRechazo;
  final Value<String> observaciones;
  final Value<DateTime> fechaEvaluacion;
  final Value<String> estadoSync;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> fechaActualizacion;
  final Value<int> rowid;
  const ControlesCalidadCompanion({
    this.id = const Value.absent(),
    this.entregaLecheId = const Value.absent(),
    this.temperaturaCelsius = const Value.absent(),
    this.pruebaAlcoholAprobada = const Value.absent(),
    this.densidad = const Value.absent(),
    this.motivoRechazo = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.fechaEvaluacion = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ControlesCalidadCompanion.insert({
    required String id,
    required String entregaLecheId,
    required double temperaturaCelsius,
    required bool pruebaAlcoholAprobada,
    required double densidad,
    this.motivoRechazo = const Value.absent(),
    this.observaciones = const Value.absent(),
    required DateTime fechaEvaluacion,
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        entregaLecheId = Value(entregaLecheId),
        temperaturaCelsius = Value(temperaturaCelsius),
        pruebaAlcoholAprobada = Value(pruebaAlcoholAprobada),
        densidad = Value(densidad),
        fechaEvaluacion = Value(fechaEvaluacion);
  static Insertable<ControlCalidadRow> custom({
    Expression<String>? id,
    Expression<String>? entregaLecheId,
    Expression<double>? temperaturaCelsius,
    Expression<bool>? pruebaAlcoholAprobada,
    Expression<double>? densidad,
    Expression<String>? motivoRechazo,
    Expression<String>? observaciones,
    Expression<DateTime>? fechaEvaluacion,
    Expression<String>? estadoSync,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? fechaActualizacion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entregaLecheId != null) 'entrega_leche_id': entregaLecheId,
      if (temperaturaCelsius != null) 'temperatura_celsius': temperaturaCelsius,
      if (pruebaAlcoholAprobada != null)
        'prueba_alcohol_aprobada': pruebaAlcoholAprobada,
      if (densidad != null) 'densidad': densidad,
      if (motivoRechazo != null) 'motivo_rechazo': motivoRechazo,
      if (observaciones != null) 'observaciones': observaciones,
      if (fechaEvaluacion != null) 'fecha_evaluacion': fechaEvaluacion,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ControlesCalidadCompanion copyWith(
      {Value<String>? id,
      Value<String>? entregaLecheId,
      Value<double>? temperaturaCelsius,
      Value<bool>? pruebaAlcoholAprobada,
      Value<double>? densidad,
      Value<String?>? motivoRechazo,
      Value<String>? observaciones,
      Value<DateTime>? fechaEvaluacion,
      Value<String>? estadoSync,
      Value<DateTime>? fechaCreacion,
      Value<DateTime>? fechaActualizacion,
      Value<int>? rowid}) {
    return ControlesCalidadCompanion(
      id: id ?? this.id,
      entregaLecheId: entregaLecheId ?? this.entregaLecheId,
      temperaturaCelsius: temperaturaCelsius ?? this.temperaturaCelsius,
      pruebaAlcoholAprobada:
          pruebaAlcoholAprobada ?? this.pruebaAlcoholAprobada,
      densidad: densidad ?? this.densidad,
      motivoRechazo: motivoRechazo ?? this.motivoRechazo,
      observaciones: observaciones ?? this.observaciones,
      fechaEvaluacion: fechaEvaluacion ?? this.fechaEvaluacion,
      estadoSync: estadoSync ?? this.estadoSync,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entregaLecheId.present) {
      map['entrega_leche_id'] = Variable<String>(entregaLecheId.value);
    }
    if (temperaturaCelsius.present) {
      map['temperatura_celsius'] = Variable<double>(temperaturaCelsius.value);
    }
    if (pruebaAlcoholAprobada.present) {
      map['prueba_alcohol_aprobada'] =
          Variable<bool>(pruebaAlcoholAprobada.value);
    }
    if (densidad.present) {
      map['densidad'] = Variable<double>(densidad.value);
    }
    if (motivoRechazo.present) {
      map['motivo_rechazo'] = Variable<String>(motivoRechazo.value);
    }
    if (observaciones.present) {
      map['observaciones'] = Variable<String>(observaciones.value);
    }
    if (fechaEvaluacion.present) {
      map['fecha_evaluacion'] = Variable<DateTime>(fechaEvaluacion.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<String>(estadoSync.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ControlesCalidadCompanion(')
          ..write('id: $id, ')
          ..write('entregaLecheId: $entregaLecheId, ')
          ..write('temperaturaCelsius: $temperaturaCelsius, ')
          ..write('pruebaAlcoholAprobada: $pruebaAlcoholAprobada, ')
          ..write('densidad: $densidad, ')
          ..write('motivoRechazo: $motivoRechazo, ')
          ..write('observaciones: $observaciones, ')
          ..write('fechaEvaluacion: $fechaEvaluacion, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DetallesRecepcionPlantaTable extends DetallesRecepcionPlanta
    with TableInfo<$DetallesRecepcionPlantaTable, DetalleRecepcionPlantaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DetallesRecepcionPlantaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entregaLecheIdMeta =
      const VerificationMeta('entregaLecheId');
  @override
  late final GeneratedColumn<String> entregaLecheId = GeneratedColumn<String>(
      'entrega_leche_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES entregas_leche (id) ON DELETE CASCADE'));
  static const VerificationMeta _centroAcopioIdMeta =
      const VerificationMeta('centroAcopioId');
  @override
  late final GeneratedColumn<String> centroAcopioId = GeneratedColumn<String>(
      'centro_acopio_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES centros_acopio (id) ON DELETE RESTRICT'));
  static const VerificationMeta _fechaRecepcionMeta =
      const VerificationMeta('fechaRecepcion');
  @override
  late final GeneratedColumn<DateTime> fechaRecepcion =
      GeneratedColumn<DateTime>('fecha_recepcion', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _litrosConfirmadosMeta =
      const VerificationMeta('litrosConfirmados');
  @override
  late final GeneratedColumn<double> litrosConfirmados =
      GeneratedColumn<double>('litros_confirmados', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _temperaturaRecepcionCMeta =
      const VerificationMeta('temperaturaRecepcionC');
  @override
  late final GeneratedColumn<double> temperaturaRecepcionC =
      GeneratedColumn<double>('temperatura_recepcion_c', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _numeroTanqueDestinoMeta =
      const VerificationMeta('numeroTanqueDestino');
  @override
  late final GeneratedColumn<String> numeroTanqueDestino =
      GeneratedColumn<String>('numero_tanque_destino', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _estadoRecepcionMeta =
      const VerificationMeta('estadoRecepcion');
  @override
  late final GeneratedColumn<String> estadoRecepcion = GeneratedColumn<String>(
      'estado_recepcion', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Recibido'));
  static const VerificationMeta _estadoSyncMeta =
      const VerificationMeta('estadoSync');
  @override
  late final GeneratedColumn<String> estadoSync = GeneratedColumn<String>(
      'estado_sync', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDIENTE'));
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entregaLecheId,
        centroAcopioId,
        fechaRecepcion,
        litrosConfirmados,
        temperaturaRecepcionC,
        numeroTanqueDestino,
        estadoRecepcion,
        estadoSync,
        fechaCreacion,
        fechaActualizacion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'detalles_recepcion_planta';
  @override
  VerificationContext validateIntegrity(
      Insertable<DetalleRecepcionPlantaRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entrega_leche_id')) {
      context.handle(
          _entregaLecheIdMeta,
          entregaLecheId.isAcceptableOrUnknown(
              data['entrega_leche_id']!, _entregaLecheIdMeta));
    } else if (isInserting) {
      context.missing(_entregaLecheIdMeta);
    }
    if (data.containsKey('centro_acopio_id')) {
      context.handle(
          _centroAcopioIdMeta,
          centroAcopioId.isAcceptableOrUnknown(
              data['centro_acopio_id']!, _centroAcopioIdMeta));
    } else if (isInserting) {
      context.missing(_centroAcopioIdMeta);
    }
    if (data.containsKey('fecha_recepcion')) {
      context.handle(
          _fechaRecepcionMeta,
          fechaRecepcion.isAcceptableOrUnknown(
              data['fecha_recepcion']!, _fechaRecepcionMeta));
    } else if (isInserting) {
      context.missing(_fechaRecepcionMeta);
    }
    if (data.containsKey('litros_confirmados')) {
      context.handle(
          _litrosConfirmadosMeta,
          litrosConfirmados.isAcceptableOrUnknown(
              data['litros_confirmados']!, _litrosConfirmadosMeta));
    } else if (isInserting) {
      context.missing(_litrosConfirmadosMeta);
    }
    if (data.containsKey('temperatura_recepcion_c')) {
      context.handle(
          _temperaturaRecepcionCMeta,
          temperaturaRecepcionC.isAcceptableOrUnknown(
              data['temperatura_recepcion_c']!, _temperaturaRecepcionCMeta));
    } else if (isInserting) {
      context.missing(_temperaturaRecepcionCMeta);
    }
    if (data.containsKey('numero_tanque_destino')) {
      context.handle(
          _numeroTanqueDestinoMeta,
          numeroTanqueDestino.isAcceptableOrUnknown(
              data['numero_tanque_destino']!, _numeroTanqueDestinoMeta));
    } else if (isInserting) {
      context.missing(_numeroTanqueDestinoMeta);
    }
    if (data.containsKey('estado_recepcion')) {
      context.handle(
          _estadoRecepcionMeta,
          estadoRecepcion.isAcceptableOrUnknown(
              data['estado_recepcion']!, _estadoRecepcionMeta));
    }
    if (data.containsKey('estado_sync')) {
      context.handle(
          _estadoSyncMeta,
          estadoSync.isAcceptableOrUnknown(
              data['estado_sync']!, _estadoSyncMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DetalleRecepcionPlantaRow map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DetalleRecepcionPlantaRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      entregaLecheId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}entrega_leche_id'])!,
      centroAcopioId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}centro_acopio_id'])!,
      fechaRecepcion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_recepcion'])!,
      litrosConfirmados: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}litros_confirmados'])!,
      temperaturaRecepcionC: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}temperatura_recepcion_c'])!,
      numeroTanqueDestino: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}numero_tanque_destino'])!,
      estadoRecepcion: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}estado_recepcion'])!,
      estadoSync: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado_sync'])!,
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $DetallesRecepcionPlantaTable createAlias(String alias) {
    return $DetallesRecepcionPlantaTable(attachedDatabase, alias);
  }
}

class DetalleRecepcionPlantaRow extends DataClass
    implements Insertable<DetalleRecepcionPlantaRow> {
  final String id;
  final String entregaLecheId;
  final String centroAcopioId;
  final DateTime fechaRecepcion;
  final double litrosConfirmados;
  final double temperaturaRecepcionC;
  final String numeroTanqueDestino;
  final String estadoRecepcion;
  final String estadoSync;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  const DetalleRecepcionPlantaRow(
      {required this.id,
      required this.entregaLecheId,
      required this.centroAcopioId,
      required this.fechaRecepcion,
      required this.litrosConfirmados,
      required this.temperaturaRecepcionC,
      required this.numeroTanqueDestino,
      required this.estadoRecepcion,
      required this.estadoSync,
      required this.fechaCreacion,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entrega_leche_id'] = Variable<String>(entregaLecheId);
    map['centro_acopio_id'] = Variable<String>(centroAcopioId);
    map['fecha_recepcion'] = Variable<DateTime>(fechaRecepcion);
    map['litros_confirmados'] = Variable<double>(litrosConfirmados);
    map['temperatura_recepcion_c'] = Variable<double>(temperaturaRecepcionC);
    map['numero_tanque_destino'] = Variable<String>(numeroTanqueDestino);
    map['estado_recepcion'] = Variable<String>(estadoRecepcion);
    map['estado_sync'] = Variable<String>(estadoSync);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  DetallesRecepcionPlantaCompanion toCompanion(bool nullToAbsent) {
    return DetallesRecepcionPlantaCompanion(
      id: Value(id),
      entregaLecheId: Value(entregaLecheId),
      centroAcopioId: Value(centroAcopioId),
      fechaRecepcion: Value(fechaRecepcion),
      litrosConfirmados: Value(litrosConfirmados),
      temperaturaRecepcionC: Value(temperaturaRecepcionC),
      numeroTanqueDestino: Value(numeroTanqueDestino),
      estadoRecepcion: Value(estadoRecepcion),
      estadoSync: Value(estadoSync),
      fechaCreacion: Value(fechaCreacion),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory DetalleRecepcionPlantaRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DetalleRecepcionPlantaRow(
      id: serializer.fromJson<String>(json['id']),
      entregaLecheId: serializer.fromJson<String>(json['entregaLecheId']),
      centroAcopioId: serializer.fromJson<String>(json['centroAcopioId']),
      fechaRecepcion: serializer.fromJson<DateTime>(json['fechaRecepcion']),
      litrosConfirmados: serializer.fromJson<double>(json['litrosConfirmados']),
      temperaturaRecepcionC:
          serializer.fromJson<double>(json['temperaturaRecepcionC']),
      numeroTanqueDestino:
          serializer.fromJson<String>(json['numeroTanqueDestino']),
      estadoRecepcion: serializer.fromJson<String>(json['estadoRecepcion']),
      estadoSync: serializer.fromJson<String>(json['estadoSync']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entregaLecheId': serializer.toJson<String>(entregaLecheId),
      'centroAcopioId': serializer.toJson<String>(centroAcopioId),
      'fechaRecepcion': serializer.toJson<DateTime>(fechaRecepcion),
      'litrosConfirmados': serializer.toJson<double>(litrosConfirmados),
      'temperaturaRecepcionC': serializer.toJson<double>(temperaturaRecepcionC),
      'numeroTanqueDestino': serializer.toJson<String>(numeroTanqueDestino),
      'estadoRecepcion': serializer.toJson<String>(estadoRecepcion),
      'estadoSync': serializer.toJson<String>(estadoSync),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  DetalleRecepcionPlantaRow copyWith(
          {String? id,
          String? entregaLecheId,
          String? centroAcopioId,
          DateTime? fechaRecepcion,
          double? litrosConfirmados,
          double? temperaturaRecepcionC,
          String? numeroTanqueDestino,
          String? estadoRecepcion,
          String? estadoSync,
          DateTime? fechaCreacion,
          DateTime? fechaActualizacion}) =>
      DetalleRecepcionPlantaRow(
        id: id ?? this.id,
        entregaLecheId: entregaLecheId ?? this.entregaLecheId,
        centroAcopioId: centroAcopioId ?? this.centroAcopioId,
        fechaRecepcion: fechaRecepcion ?? this.fechaRecepcion,
        litrosConfirmados: litrosConfirmados ?? this.litrosConfirmados,
        temperaturaRecepcionC:
            temperaturaRecepcionC ?? this.temperaturaRecepcionC,
        numeroTanqueDestino: numeroTanqueDestino ?? this.numeroTanqueDestino,
        estadoRecepcion: estadoRecepcion ?? this.estadoRecepcion,
        estadoSync: estadoSync ?? this.estadoSync,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  DetalleRecepcionPlantaRow copyWithCompanion(
      DetallesRecepcionPlantaCompanion data) {
    return DetalleRecepcionPlantaRow(
      id: data.id.present ? data.id.value : this.id,
      entregaLecheId: data.entregaLecheId.present
          ? data.entregaLecheId.value
          : this.entregaLecheId,
      centroAcopioId: data.centroAcopioId.present
          ? data.centroAcopioId.value
          : this.centroAcopioId,
      fechaRecepcion: data.fechaRecepcion.present
          ? data.fechaRecepcion.value
          : this.fechaRecepcion,
      litrosConfirmados: data.litrosConfirmados.present
          ? data.litrosConfirmados.value
          : this.litrosConfirmados,
      temperaturaRecepcionC: data.temperaturaRecepcionC.present
          ? data.temperaturaRecepcionC.value
          : this.temperaturaRecepcionC,
      numeroTanqueDestino: data.numeroTanqueDestino.present
          ? data.numeroTanqueDestino.value
          : this.numeroTanqueDestino,
      estadoRecepcion: data.estadoRecepcion.present
          ? data.estadoRecepcion.value
          : this.estadoRecepcion,
      estadoSync:
          data.estadoSync.present ? data.estadoSync.value : this.estadoSync,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DetalleRecepcionPlantaRow(')
          ..write('id: $id, ')
          ..write('entregaLecheId: $entregaLecheId, ')
          ..write('centroAcopioId: $centroAcopioId, ')
          ..write('fechaRecepcion: $fechaRecepcion, ')
          ..write('litrosConfirmados: $litrosConfirmados, ')
          ..write('temperaturaRecepcionC: $temperaturaRecepcionC, ')
          ..write('numeroTanqueDestino: $numeroTanqueDestino, ')
          ..write('estadoRecepcion: $estadoRecepcion, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      entregaLecheId,
      centroAcopioId,
      fechaRecepcion,
      litrosConfirmados,
      temperaturaRecepcionC,
      numeroTanqueDestino,
      estadoRecepcion,
      estadoSync,
      fechaCreacion,
      fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DetalleRecepcionPlantaRow &&
          other.id == this.id &&
          other.entregaLecheId == this.entregaLecheId &&
          other.centroAcopioId == this.centroAcopioId &&
          other.fechaRecepcion == this.fechaRecepcion &&
          other.litrosConfirmados == this.litrosConfirmados &&
          other.temperaturaRecepcionC == this.temperaturaRecepcionC &&
          other.numeroTanqueDestino == this.numeroTanqueDestino &&
          other.estadoRecepcion == this.estadoRecepcion &&
          other.estadoSync == this.estadoSync &&
          other.fechaCreacion == this.fechaCreacion &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class DetallesRecepcionPlantaCompanion
    extends UpdateCompanion<DetalleRecepcionPlantaRow> {
  final Value<String> id;
  final Value<String> entregaLecheId;
  final Value<String> centroAcopioId;
  final Value<DateTime> fechaRecepcion;
  final Value<double> litrosConfirmados;
  final Value<double> temperaturaRecepcionC;
  final Value<String> numeroTanqueDestino;
  final Value<String> estadoRecepcion;
  final Value<String> estadoSync;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> fechaActualizacion;
  final Value<int> rowid;
  const DetallesRecepcionPlantaCompanion({
    this.id = const Value.absent(),
    this.entregaLecheId = const Value.absent(),
    this.centroAcopioId = const Value.absent(),
    this.fechaRecepcion = const Value.absent(),
    this.litrosConfirmados = const Value.absent(),
    this.temperaturaRecepcionC = const Value.absent(),
    this.numeroTanqueDestino = const Value.absent(),
    this.estadoRecepcion = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DetallesRecepcionPlantaCompanion.insert({
    required String id,
    required String entregaLecheId,
    required String centroAcopioId,
    required DateTime fechaRecepcion,
    required double litrosConfirmados,
    required double temperaturaRecepcionC,
    required String numeroTanqueDestino,
    this.estadoRecepcion = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        entregaLecheId = Value(entregaLecheId),
        centroAcopioId = Value(centroAcopioId),
        fechaRecepcion = Value(fechaRecepcion),
        litrosConfirmados = Value(litrosConfirmados),
        temperaturaRecepcionC = Value(temperaturaRecepcionC),
        numeroTanqueDestino = Value(numeroTanqueDestino);
  static Insertable<DetalleRecepcionPlantaRow> custom({
    Expression<String>? id,
    Expression<String>? entregaLecheId,
    Expression<String>? centroAcopioId,
    Expression<DateTime>? fechaRecepcion,
    Expression<double>? litrosConfirmados,
    Expression<double>? temperaturaRecepcionC,
    Expression<String>? numeroTanqueDestino,
    Expression<String>? estadoRecepcion,
    Expression<String>? estadoSync,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? fechaActualizacion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entregaLecheId != null) 'entrega_leche_id': entregaLecheId,
      if (centroAcopioId != null) 'centro_acopio_id': centroAcopioId,
      if (fechaRecepcion != null) 'fecha_recepcion': fechaRecepcion,
      if (litrosConfirmados != null) 'litros_confirmados': litrosConfirmados,
      if (temperaturaRecepcionC != null)
        'temperatura_recepcion_c': temperaturaRecepcionC,
      if (numeroTanqueDestino != null)
        'numero_tanque_destino': numeroTanqueDestino,
      if (estadoRecepcion != null) 'estado_recepcion': estadoRecepcion,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DetallesRecepcionPlantaCompanion copyWith(
      {Value<String>? id,
      Value<String>? entregaLecheId,
      Value<String>? centroAcopioId,
      Value<DateTime>? fechaRecepcion,
      Value<double>? litrosConfirmados,
      Value<double>? temperaturaRecepcionC,
      Value<String>? numeroTanqueDestino,
      Value<String>? estadoRecepcion,
      Value<String>? estadoSync,
      Value<DateTime>? fechaCreacion,
      Value<DateTime>? fechaActualizacion,
      Value<int>? rowid}) {
    return DetallesRecepcionPlantaCompanion(
      id: id ?? this.id,
      entregaLecheId: entregaLecheId ?? this.entregaLecheId,
      centroAcopioId: centroAcopioId ?? this.centroAcopioId,
      fechaRecepcion: fechaRecepcion ?? this.fechaRecepcion,
      litrosConfirmados: litrosConfirmados ?? this.litrosConfirmados,
      temperaturaRecepcionC:
          temperaturaRecepcionC ?? this.temperaturaRecepcionC,
      numeroTanqueDestino: numeroTanqueDestino ?? this.numeroTanqueDestino,
      estadoRecepcion: estadoRecepcion ?? this.estadoRecepcion,
      estadoSync: estadoSync ?? this.estadoSync,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entregaLecheId.present) {
      map['entrega_leche_id'] = Variable<String>(entregaLecheId.value);
    }
    if (centroAcopioId.present) {
      map['centro_acopio_id'] = Variable<String>(centroAcopioId.value);
    }
    if (fechaRecepcion.present) {
      map['fecha_recepcion'] = Variable<DateTime>(fechaRecepcion.value);
    }
    if (litrosConfirmados.present) {
      map['litros_confirmados'] = Variable<double>(litrosConfirmados.value);
    }
    if (temperaturaRecepcionC.present) {
      map['temperatura_recepcion_c'] =
          Variable<double>(temperaturaRecepcionC.value);
    }
    if (numeroTanqueDestino.present) {
      map['numero_tanque_destino'] =
          Variable<String>(numeroTanqueDestino.value);
    }
    if (estadoRecepcion.present) {
      map['estado_recepcion'] = Variable<String>(estadoRecepcion.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<String>(estadoSync.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DetallesRecepcionPlantaCompanion(')
          ..write('id: $id, ')
          ..write('entregaLecheId: $entregaLecheId, ')
          ..write('centroAcopioId: $centroAcopioId, ')
          ..write('fechaRecepcion: $fechaRecepcion, ')
          ..write('litrosConfirmados: $litrosConfirmados, ')
          ..write('temperaturaRecepcionC: $temperaturaRecepcionC, ')
          ..write('numeroTanqueDestino: $numeroTanqueDestino, ')
          ..write('estadoRecepcion: $estadoRecepcion, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TarjetasVerificacionCalidadTable extends TarjetasVerificacionCalidad
    with TableInfo<$TarjetasVerificacionCalidadTable, TarjetaVerificacionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TarjetasVerificacionCalidadTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoriaMeta =
      const VerificationMeta('categoria');
  @override
  late final GeneratedColumn<String> categoria = GeneratedColumn<String>(
      'categoria', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _preguntaMeta =
      const VerificationMeta('pregunta');
  @override
  late final GeneratedColumn<String> pregunta = GeneratedColumn<String>(
      'pregunta', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pistaMeta = const VerificationMeta('pista');
  @override
  late final GeneratedColumn<String> pista = GeneratedColumn<String>(
      'pista', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _respuestaOficialMeta =
      const VerificationMeta('respuestaOficial');
  @override
  late final GeneratedColumn<String> respuestaOficial = GeneratedColumn<String>(
      'respuesta_oficial', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _explicacionCampoMeta =
      const VerificationMeta('explicacionCampo');
  @override
  late final GeneratedColumn<String> explicacionCampo = GeneratedColumn<String>(
      'explicacion_campo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fuenteMeta = const VerificationMeta('fuente');
  @override
  late final GeneratedColumn<String> fuente = GeneratedColumn<String>(
      'fuente', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(
          'Ejemplo de demostración configurable (pendiente de validar con protocolo oficial del centro)'));
  static const VerificationMeta _esEjemploDemostracionMeta =
      const VerificationMeta('esEjemploDemostracion');
  @override
  late final GeneratedColumn<bool> esEjemploDemostracion =
      GeneratedColumn<bool>('es_ejemplo_demostracion', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("es_ejemplo_demostracion" IN (0, 1))'),
          defaultValue: const Constant(true));
  static const VerificationMeta _nivelDominioMeta =
      const VerificationMeta('nivelDominio');
  @override
  late final GeneratedColumn<int> nivelDominio = GeneratedColumn<int>(
      'nivel_dominio', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _vecesRepasadaMeta =
      const VerificationMeta('vecesRepasada');
  @override
  late final GeneratedColumn<int> vecesRepasada = GeneratedColumn<int>(
      'veces_repasada', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _vecesOlvidadaMeta =
      const VerificationMeta('vecesOlvidada');
  @override
  late final GeneratedColumn<int> vecesOlvidada = GeneratedColumn<int>(
      'veces_olvidada', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _ultimoRepasoUtcMeta =
      const VerificationMeta('ultimoRepasoUtc');
  @override
  late final GeneratedColumn<DateTime> ultimoRepasoUtc =
      GeneratedColumn<DateTime>('ultimo_repaso_utc', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        categoria,
        pregunta,
        pista,
        respuestaOficial,
        explicacionCampo,
        fuente,
        esEjemploDemostracion,
        nivelDominio,
        vecesRepasada,
        vecesOlvidada,
        ultimoRepasoUtc
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tarjetas_verificacion_calidad';
  @override
  VerificationContext validateIntegrity(
      Insertable<TarjetaVerificacionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('categoria')) {
      context.handle(_categoriaMeta,
          categoria.isAcceptableOrUnknown(data['categoria']!, _categoriaMeta));
    } else if (isInserting) {
      context.missing(_categoriaMeta);
    }
    if (data.containsKey('pregunta')) {
      context.handle(_preguntaMeta,
          pregunta.isAcceptableOrUnknown(data['pregunta']!, _preguntaMeta));
    } else if (isInserting) {
      context.missing(_preguntaMeta);
    }
    if (data.containsKey('pista')) {
      context.handle(
          _pistaMeta, pista.isAcceptableOrUnknown(data['pista']!, _pistaMeta));
    } else if (isInserting) {
      context.missing(_pistaMeta);
    }
    if (data.containsKey('respuesta_oficial')) {
      context.handle(
          _respuestaOficialMeta,
          respuestaOficial.isAcceptableOrUnknown(
              data['respuesta_oficial']!, _respuestaOficialMeta));
    } else if (isInserting) {
      context.missing(_respuestaOficialMeta);
    }
    if (data.containsKey('explicacion_campo')) {
      context.handle(
          _explicacionCampoMeta,
          explicacionCampo.isAcceptableOrUnknown(
              data['explicacion_campo']!, _explicacionCampoMeta));
    } else if (isInserting) {
      context.missing(_explicacionCampoMeta);
    }
    if (data.containsKey('fuente')) {
      context.handle(_fuenteMeta,
          fuente.isAcceptableOrUnknown(data['fuente']!, _fuenteMeta));
    }
    if (data.containsKey('es_ejemplo_demostracion')) {
      context.handle(
          _esEjemploDemostracionMeta,
          esEjemploDemostracion.isAcceptableOrUnknown(
              data['es_ejemplo_demostracion']!, _esEjemploDemostracionMeta));
    }
    if (data.containsKey('nivel_dominio')) {
      context.handle(
          _nivelDominioMeta,
          nivelDominio.isAcceptableOrUnknown(
              data['nivel_dominio']!, _nivelDominioMeta));
    }
    if (data.containsKey('veces_repasada')) {
      context.handle(
          _vecesRepasadaMeta,
          vecesRepasada.isAcceptableOrUnknown(
              data['veces_repasada']!, _vecesRepasadaMeta));
    }
    if (data.containsKey('veces_olvidada')) {
      context.handle(
          _vecesOlvidadaMeta,
          vecesOlvidada.isAcceptableOrUnknown(
              data['veces_olvidada']!, _vecesOlvidadaMeta));
    }
    if (data.containsKey('ultimo_repaso_utc')) {
      context.handle(
          _ultimoRepasoUtcMeta,
          ultimoRepasoUtc.isAcceptableOrUnknown(
              data['ultimo_repaso_utc']!, _ultimoRepasoUtcMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TarjetaVerificacionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TarjetaVerificacionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      categoria: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}categoria'])!,
      pregunta: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pregunta'])!,
      pista: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pista'])!,
      respuestaOficial: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}respuesta_oficial'])!,
      explicacionCampo: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}explicacion_campo'])!,
      fuente: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fuente'])!,
      esEjemploDemostracion: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}es_ejemplo_demostracion'])!,
      nivelDominio: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}nivel_dominio'])!,
      vecesRepasada: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}veces_repasada'])!,
      vecesOlvidada: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}veces_olvidada'])!,
      ultimoRepasoUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}ultimo_repaso_utc']),
    );
  }

  @override
  $TarjetasVerificacionCalidadTable createAlias(String alias) {
    return $TarjetasVerificacionCalidadTable(attachedDatabase, alias);
  }
}

class TarjetaVerificacionRow extends DataClass
    implements Insertable<TarjetaVerificacionRow> {
  final String id;
  final String categoria;
  final String pregunta;
  final String pista;
  final String respuestaOficial;
  final String explicacionCampo;
  final String fuente;
  final bool esEjemploDemostracion;
  final int nivelDominio;
  final int vecesRepasada;
  final int vecesOlvidada;
  final DateTime? ultimoRepasoUtc;
  const TarjetaVerificacionRow(
      {required this.id,
      required this.categoria,
      required this.pregunta,
      required this.pista,
      required this.respuestaOficial,
      required this.explicacionCampo,
      required this.fuente,
      required this.esEjemploDemostracion,
      required this.nivelDominio,
      required this.vecesRepasada,
      required this.vecesOlvidada,
      this.ultimoRepasoUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['categoria'] = Variable<String>(categoria);
    map['pregunta'] = Variable<String>(pregunta);
    map['pista'] = Variable<String>(pista);
    map['respuesta_oficial'] = Variable<String>(respuestaOficial);
    map['explicacion_campo'] = Variable<String>(explicacionCampo);
    map['fuente'] = Variable<String>(fuente);
    map['es_ejemplo_demostracion'] = Variable<bool>(esEjemploDemostracion);
    map['nivel_dominio'] = Variable<int>(nivelDominio);
    map['veces_repasada'] = Variable<int>(vecesRepasada);
    map['veces_olvidada'] = Variable<int>(vecesOlvidada);
    if (!nullToAbsent || ultimoRepasoUtc != null) {
      map['ultimo_repaso_utc'] = Variable<DateTime>(ultimoRepasoUtc);
    }
    return map;
  }

  TarjetasVerificacionCalidadCompanion toCompanion(bool nullToAbsent) {
    return TarjetasVerificacionCalidadCompanion(
      id: Value(id),
      categoria: Value(categoria),
      pregunta: Value(pregunta),
      pista: Value(pista),
      respuestaOficial: Value(respuestaOficial),
      explicacionCampo: Value(explicacionCampo),
      fuente: Value(fuente),
      esEjemploDemostracion: Value(esEjemploDemostracion),
      nivelDominio: Value(nivelDominio),
      vecesRepasada: Value(vecesRepasada),
      vecesOlvidada: Value(vecesOlvidada),
      ultimoRepasoUtc: ultimoRepasoUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoRepasoUtc),
    );
  }

  factory TarjetaVerificacionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TarjetaVerificacionRow(
      id: serializer.fromJson<String>(json['id']),
      categoria: serializer.fromJson<String>(json['categoria']),
      pregunta: serializer.fromJson<String>(json['pregunta']),
      pista: serializer.fromJson<String>(json['pista']),
      respuestaOficial: serializer.fromJson<String>(json['respuestaOficial']),
      explicacionCampo: serializer.fromJson<String>(json['explicacionCampo']),
      fuente: serializer.fromJson<String>(json['fuente']),
      esEjemploDemostracion:
          serializer.fromJson<bool>(json['esEjemploDemostracion']),
      nivelDominio: serializer.fromJson<int>(json['nivelDominio']),
      vecesRepasada: serializer.fromJson<int>(json['vecesRepasada']),
      vecesOlvidada: serializer.fromJson<int>(json['vecesOlvidada']),
      ultimoRepasoUtc: serializer.fromJson<DateTime?>(json['ultimoRepasoUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoria': serializer.toJson<String>(categoria),
      'pregunta': serializer.toJson<String>(pregunta),
      'pista': serializer.toJson<String>(pista),
      'respuestaOficial': serializer.toJson<String>(respuestaOficial),
      'explicacionCampo': serializer.toJson<String>(explicacionCampo),
      'fuente': serializer.toJson<String>(fuente),
      'esEjemploDemostracion': serializer.toJson<bool>(esEjemploDemostracion),
      'nivelDominio': serializer.toJson<int>(nivelDominio),
      'vecesRepasada': serializer.toJson<int>(vecesRepasada),
      'vecesOlvidada': serializer.toJson<int>(vecesOlvidada),
      'ultimoRepasoUtc': serializer.toJson<DateTime?>(ultimoRepasoUtc),
    };
  }

  TarjetaVerificacionRow copyWith(
          {String? id,
          String? categoria,
          String? pregunta,
          String? pista,
          String? respuestaOficial,
          String? explicacionCampo,
          String? fuente,
          bool? esEjemploDemostracion,
          int? nivelDominio,
          int? vecesRepasada,
          int? vecesOlvidada,
          Value<DateTime?> ultimoRepasoUtc = const Value.absent()}) =>
      TarjetaVerificacionRow(
        id: id ?? this.id,
        categoria: categoria ?? this.categoria,
        pregunta: pregunta ?? this.pregunta,
        pista: pista ?? this.pista,
        respuestaOficial: respuestaOficial ?? this.respuestaOficial,
        explicacionCampo: explicacionCampo ?? this.explicacionCampo,
        fuente: fuente ?? this.fuente,
        esEjemploDemostracion:
            esEjemploDemostracion ?? this.esEjemploDemostracion,
        nivelDominio: nivelDominio ?? this.nivelDominio,
        vecesRepasada: vecesRepasada ?? this.vecesRepasada,
        vecesOlvidada: vecesOlvidada ?? this.vecesOlvidada,
        ultimoRepasoUtc: ultimoRepasoUtc.present
            ? ultimoRepasoUtc.value
            : this.ultimoRepasoUtc,
      );
  TarjetaVerificacionRow copyWithCompanion(
      TarjetasVerificacionCalidadCompanion data) {
    return TarjetaVerificacionRow(
      id: data.id.present ? data.id.value : this.id,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      pregunta: data.pregunta.present ? data.pregunta.value : this.pregunta,
      pista: data.pista.present ? data.pista.value : this.pista,
      respuestaOficial: data.respuestaOficial.present
          ? data.respuestaOficial.value
          : this.respuestaOficial,
      explicacionCampo: data.explicacionCampo.present
          ? data.explicacionCampo.value
          : this.explicacionCampo,
      fuente: data.fuente.present ? data.fuente.value : this.fuente,
      esEjemploDemostracion: data.esEjemploDemostracion.present
          ? data.esEjemploDemostracion.value
          : this.esEjemploDemostracion,
      nivelDominio: data.nivelDominio.present
          ? data.nivelDominio.value
          : this.nivelDominio,
      vecesRepasada: data.vecesRepasada.present
          ? data.vecesRepasada.value
          : this.vecesRepasada,
      vecesOlvidada: data.vecesOlvidada.present
          ? data.vecesOlvidada.value
          : this.vecesOlvidada,
      ultimoRepasoUtc: data.ultimoRepasoUtc.present
          ? data.ultimoRepasoUtc.value
          : this.ultimoRepasoUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TarjetaVerificacionRow(')
          ..write('id: $id, ')
          ..write('categoria: $categoria, ')
          ..write('pregunta: $pregunta, ')
          ..write('pista: $pista, ')
          ..write('respuestaOficial: $respuestaOficial, ')
          ..write('explicacionCampo: $explicacionCampo, ')
          ..write('fuente: $fuente, ')
          ..write('esEjemploDemostracion: $esEjemploDemostracion, ')
          ..write('nivelDominio: $nivelDominio, ')
          ..write('vecesRepasada: $vecesRepasada, ')
          ..write('vecesOlvidada: $vecesOlvidada, ')
          ..write('ultimoRepasoUtc: $ultimoRepasoUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      categoria,
      pregunta,
      pista,
      respuestaOficial,
      explicacionCampo,
      fuente,
      esEjemploDemostracion,
      nivelDominio,
      vecesRepasada,
      vecesOlvidada,
      ultimoRepasoUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TarjetaVerificacionRow &&
          other.id == this.id &&
          other.categoria == this.categoria &&
          other.pregunta == this.pregunta &&
          other.pista == this.pista &&
          other.respuestaOficial == this.respuestaOficial &&
          other.explicacionCampo == this.explicacionCampo &&
          other.fuente == this.fuente &&
          other.esEjemploDemostracion == this.esEjemploDemostracion &&
          other.nivelDominio == this.nivelDominio &&
          other.vecesRepasada == this.vecesRepasada &&
          other.vecesOlvidada == this.vecesOlvidada &&
          other.ultimoRepasoUtc == this.ultimoRepasoUtc);
}

class TarjetasVerificacionCalidadCompanion
    extends UpdateCompanion<TarjetaVerificacionRow> {
  final Value<String> id;
  final Value<String> categoria;
  final Value<String> pregunta;
  final Value<String> pista;
  final Value<String> respuestaOficial;
  final Value<String> explicacionCampo;
  final Value<String> fuente;
  final Value<bool> esEjemploDemostracion;
  final Value<int> nivelDominio;
  final Value<int> vecesRepasada;
  final Value<int> vecesOlvidada;
  final Value<DateTime?> ultimoRepasoUtc;
  final Value<int> rowid;
  const TarjetasVerificacionCalidadCompanion({
    this.id = const Value.absent(),
    this.categoria = const Value.absent(),
    this.pregunta = const Value.absent(),
    this.pista = const Value.absent(),
    this.respuestaOficial = const Value.absent(),
    this.explicacionCampo = const Value.absent(),
    this.fuente = const Value.absent(),
    this.esEjemploDemostracion = const Value.absent(),
    this.nivelDominio = const Value.absent(),
    this.vecesRepasada = const Value.absent(),
    this.vecesOlvidada = const Value.absent(),
    this.ultimoRepasoUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TarjetasVerificacionCalidadCompanion.insert({
    required String id,
    required String categoria,
    required String pregunta,
    required String pista,
    required String respuestaOficial,
    required String explicacionCampo,
    this.fuente = const Value.absent(),
    this.esEjemploDemostracion = const Value.absent(),
    this.nivelDominio = const Value.absent(),
    this.vecesRepasada = const Value.absent(),
    this.vecesOlvidada = const Value.absent(),
    this.ultimoRepasoUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        categoria = Value(categoria),
        pregunta = Value(pregunta),
        pista = Value(pista),
        respuestaOficial = Value(respuestaOficial),
        explicacionCampo = Value(explicacionCampo);
  static Insertable<TarjetaVerificacionRow> custom({
    Expression<String>? id,
    Expression<String>? categoria,
    Expression<String>? pregunta,
    Expression<String>? pista,
    Expression<String>? respuestaOficial,
    Expression<String>? explicacionCampo,
    Expression<String>? fuente,
    Expression<bool>? esEjemploDemostracion,
    Expression<int>? nivelDominio,
    Expression<int>? vecesRepasada,
    Expression<int>? vecesOlvidada,
    Expression<DateTime>? ultimoRepasoUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoria != null) 'categoria': categoria,
      if (pregunta != null) 'pregunta': pregunta,
      if (pista != null) 'pista': pista,
      if (respuestaOficial != null) 'respuesta_oficial': respuestaOficial,
      if (explicacionCampo != null) 'explicacion_campo': explicacionCampo,
      if (fuente != null) 'fuente': fuente,
      if (esEjemploDemostracion != null)
        'es_ejemplo_demostracion': esEjemploDemostracion,
      if (nivelDominio != null) 'nivel_dominio': nivelDominio,
      if (vecesRepasada != null) 'veces_repasada': vecesRepasada,
      if (vecesOlvidada != null) 'veces_olvidada': vecesOlvidada,
      if (ultimoRepasoUtc != null) 'ultimo_repaso_utc': ultimoRepasoUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TarjetasVerificacionCalidadCompanion copyWith(
      {Value<String>? id,
      Value<String>? categoria,
      Value<String>? pregunta,
      Value<String>? pista,
      Value<String>? respuestaOficial,
      Value<String>? explicacionCampo,
      Value<String>? fuente,
      Value<bool>? esEjemploDemostracion,
      Value<int>? nivelDominio,
      Value<int>? vecesRepasada,
      Value<int>? vecesOlvidada,
      Value<DateTime?>? ultimoRepasoUtc,
      Value<int>? rowid}) {
    return TarjetasVerificacionCalidadCompanion(
      id: id ?? this.id,
      categoria: categoria ?? this.categoria,
      pregunta: pregunta ?? this.pregunta,
      pista: pista ?? this.pista,
      respuestaOficial: respuestaOficial ?? this.respuestaOficial,
      explicacionCampo: explicacionCampo ?? this.explicacionCampo,
      fuente: fuente ?? this.fuente,
      esEjemploDemostracion:
          esEjemploDemostracion ?? this.esEjemploDemostracion,
      nivelDominio: nivelDominio ?? this.nivelDominio,
      vecesRepasada: vecesRepasada ?? this.vecesRepasada,
      vecesOlvidada: vecesOlvidada ?? this.vecesOlvidada,
      ultimoRepasoUtc: ultimoRepasoUtc ?? this.ultimoRepasoUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(categoria.value);
    }
    if (pregunta.present) {
      map['pregunta'] = Variable<String>(pregunta.value);
    }
    if (pista.present) {
      map['pista'] = Variable<String>(pista.value);
    }
    if (respuestaOficial.present) {
      map['respuesta_oficial'] = Variable<String>(respuestaOficial.value);
    }
    if (explicacionCampo.present) {
      map['explicacion_campo'] = Variable<String>(explicacionCampo.value);
    }
    if (fuente.present) {
      map['fuente'] = Variable<String>(fuente.value);
    }
    if (esEjemploDemostracion.present) {
      map['es_ejemplo_demostracion'] =
          Variable<bool>(esEjemploDemostracion.value);
    }
    if (nivelDominio.present) {
      map['nivel_dominio'] = Variable<int>(nivelDominio.value);
    }
    if (vecesRepasada.present) {
      map['veces_repasada'] = Variable<int>(vecesRepasada.value);
    }
    if (vecesOlvidada.present) {
      map['veces_olvidada'] = Variable<int>(vecesOlvidada.value);
    }
    if (ultimoRepasoUtc.present) {
      map['ultimo_repaso_utc'] = Variable<DateTime>(ultimoRepasoUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TarjetasVerificacionCalidadCompanion(')
          ..write('id: $id, ')
          ..write('categoria: $categoria, ')
          ..write('pregunta: $pregunta, ')
          ..write('pista: $pista, ')
          ..write('respuestaOficial: $respuestaOficial, ')
          ..write('explicacionCampo: $explicacionCampo, ')
          ..write('fuente: $fuente, ')
          ..write('esEjemploDemostracion: $esEjemploDemostracion, ')
          ..write('nivelDominio: $nivelDominio, ')
          ..write('vecesRepasada: $vecesRepasada, ')
          ..write('vecesOlvidada: $vecesOlvidada, ')
          ..write('ultimoRepasoUtc: $ultimoRepasoUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistorialVerificacionCalidadTable extends HistorialVerificacionCalidad
    with
        TableInfo<$HistorialVerificacionCalidadTable,
            HistorialVerificacionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistorialVerificacionCalidadTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _tarjetaIdMeta =
      const VerificationMeta('tarjetaId');
  @override
  late final GeneratedColumn<String> tarjetaId = GeneratedColumn<String>(
      'tarjeta_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES tarjetas_verificacion_calidad (id) ON DELETE CASCADE'));
  static const VerificationMeta _respuestaUsuarioMeta =
      const VerificationMeta('respuestaUsuario');
  @override
  late final GeneratedColumn<String> respuestaUsuario = GeneratedColumn<String>(
      'respuesta_usuario', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _autoevaluacionMeta =
      const VerificationMeta('autoevaluacion');
  @override
  late final GeneratedColumn<String> autoevaluacion = GeneratedColumn<String>(
      'autoevaluacion', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fechaUtcMeta =
      const VerificationMeta('fechaUtc');
  @override
  late final GeneratedColumn<DateTime> fechaUtc = GeneratedColumn<DateTime>(
      'fecha_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, tarjetaId, respuestaUsuario, autoevaluacion, fechaUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'historial_verificacion_calidad';
  @override
  VerificationContext validateIntegrity(
      Insertable<HistorialVerificacionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tarjeta_id')) {
      context.handle(_tarjetaIdMeta,
          tarjetaId.isAcceptableOrUnknown(data['tarjeta_id']!, _tarjetaIdMeta));
    } else if (isInserting) {
      context.missing(_tarjetaIdMeta);
    }
    if (data.containsKey('respuesta_usuario')) {
      context.handle(
          _respuestaUsuarioMeta,
          respuestaUsuario.isAcceptableOrUnknown(
              data['respuesta_usuario']!, _respuestaUsuarioMeta));
    } else if (isInserting) {
      context.missing(_respuestaUsuarioMeta);
    }
    if (data.containsKey('autoevaluacion')) {
      context.handle(
          _autoevaluacionMeta,
          autoevaluacion.isAcceptableOrUnknown(
              data['autoevaluacion']!, _autoevaluacionMeta));
    } else if (isInserting) {
      context.missing(_autoevaluacionMeta);
    }
    if (data.containsKey('fecha_utc')) {
      context.handle(_fechaUtcMeta,
          fechaUtc.isAcceptableOrUnknown(data['fecha_utc']!, _fechaUtcMeta));
    } else if (isInserting) {
      context.missing(_fechaUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistorialVerificacionRow map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistorialVerificacionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      tarjetaId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tarjeta_id'])!,
      respuestaUsuario: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}respuesta_usuario'])!,
      autoevaluacion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}autoevaluacion'])!,
      fechaUtc: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fecha_utc'])!,
    );
  }

  @override
  $HistorialVerificacionCalidadTable createAlias(String alias) {
    return $HistorialVerificacionCalidadTable(attachedDatabase, alias);
  }
}

class HistorialVerificacionRow extends DataClass
    implements Insertable<HistorialVerificacionRow> {
  final String id;
  final String tarjetaId;
  final String respuestaUsuario;
  final String autoevaluacion;
  final DateTime fechaUtc;
  const HistorialVerificacionRow(
      {required this.id,
      required this.tarjetaId,
      required this.respuestaUsuario,
      required this.autoevaluacion,
      required this.fechaUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tarjeta_id'] = Variable<String>(tarjetaId);
    map['respuesta_usuario'] = Variable<String>(respuestaUsuario);
    map['autoevaluacion'] = Variable<String>(autoevaluacion);
    map['fecha_utc'] = Variable<DateTime>(fechaUtc);
    return map;
  }

  HistorialVerificacionCalidadCompanion toCompanion(bool nullToAbsent) {
    return HistorialVerificacionCalidadCompanion(
      id: Value(id),
      tarjetaId: Value(tarjetaId),
      respuestaUsuario: Value(respuestaUsuario),
      autoevaluacion: Value(autoevaluacion),
      fechaUtc: Value(fechaUtc),
    );
  }

  factory HistorialVerificacionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistorialVerificacionRow(
      id: serializer.fromJson<String>(json['id']),
      tarjetaId: serializer.fromJson<String>(json['tarjetaId']),
      respuestaUsuario: serializer.fromJson<String>(json['respuestaUsuario']),
      autoevaluacion: serializer.fromJson<String>(json['autoevaluacion']),
      fechaUtc: serializer.fromJson<DateTime>(json['fechaUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tarjetaId': serializer.toJson<String>(tarjetaId),
      'respuestaUsuario': serializer.toJson<String>(respuestaUsuario),
      'autoevaluacion': serializer.toJson<String>(autoevaluacion),
      'fechaUtc': serializer.toJson<DateTime>(fechaUtc),
    };
  }

  HistorialVerificacionRow copyWith(
          {String? id,
          String? tarjetaId,
          String? respuestaUsuario,
          String? autoevaluacion,
          DateTime? fechaUtc}) =>
      HistorialVerificacionRow(
        id: id ?? this.id,
        tarjetaId: tarjetaId ?? this.tarjetaId,
        respuestaUsuario: respuestaUsuario ?? this.respuestaUsuario,
        autoevaluacion: autoevaluacion ?? this.autoevaluacion,
        fechaUtc: fechaUtc ?? this.fechaUtc,
      );
  HistorialVerificacionRow copyWithCompanion(
      HistorialVerificacionCalidadCompanion data) {
    return HistorialVerificacionRow(
      id: data.id.present ? data.id.value : this.id,
      tarjetaId: data.tarjetaId.present ? data.tarjetaId.value : this.tarjetaId,
      respuestaUsuario: data.respuestaUsuario.present
          ? data.respuestaUsuario.value
          : this.respuestaUsuario,
      autoevaluacion: data.autoevaluacion.present
          ? data.autoevaluacion.value
          : this.autoevaluacion,
      fechaUtc: data.fechaUtc.present ? data.fechaUtc.value : this.fechaUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistorialVerificacionRow(')
          ..write('id: $id, ')
          ..write('tarjetaId: $tarjetaId, ')
          ..write('respuestaUsuario: $respuestaUsuario, ')
          ..write('autoevaluacion: $autoevaluacion, ')
          ..write('fechaUtc: $fechaUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, tarjetaId, respuestaUsuario, autoevaluacion, fechaUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistorialVerificacionRow &&
          other.id == this.id &&
          other.tarjetaId == this.tarjetaId &&
          other.respuestaUsuario == this.respuestaUsuario &&
          other.autoevaluacion == this.autoevaluacion &&
          other.fechaUtc == this.fechaUtc);
}

class HistorialVerificacionCalidadCompanion
    extends UpdateCompanion<HistorialVerificacionRow> {
  final Value<String> id;
  final Value<String> tarjetaId;
  final Value<String> respuestaUsuario;
  final Value<String> autoevaluacion;
  final Value<DateTime> fechaUtc;
  final Value<int> rowid;
  const HistorialVerificacionCalidadCompanion({
    this.id = const Value.absent(),
    this.tarjetaId = const Value.absent(),
    this.respuestaUsuario = const Value.absent(),
    this.autoevaluacion = const Value.absent(),
    this.fechaUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistorialVerificacionCalidadCompanion.insert({
    required String id,
    required String tarjetaId,
    required String respuestaUsuario,
    required String autoevaluacion,
    required DateTime fechaUtc,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        tarjetaId = Value(tarjetaId),
        respuestaUsuario = Value(respuestaUsuario),
        autoevaluacion = Value(autoevaluacion),
        fechaUtc = Value(fechaUtc);
  static Insertable<HistorialVerificacionRow> custom({
    Expression<String>? id,
    Expression<String>? tarjetaId,
    Expression<String>? respuestaUsuario,
    Expression<String>? autoevaluacion,
    Expression<DateTime>? fechaUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tarjetaId != null) 'tarjeta_id': tarjetaId,
      if (respuestaUsuario != null) 'respuesta_usuario': respuestaUsuario,
      if (autoevaluacion != null) 'autoevaluacion': autoevaluacion,
      if (fechaUtc != null) 'fecha_utc': fechaUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistorialVerificacionCalidadCompanion copyWith(
      {Value<String>? id,
      Value<String>? tarjetaId,
      Value<String>? respuestaUsuario,
      Value<String>? autoevaluacion,
      Value<DateTime>? fechaUtc,
      Value<int>? rowid}) {
    return HistorialVerificacionCalidadCompanion(
      id: id ?? this.id,
      tarjetaId: tarjetaId ?? this.tarjetaId,
      respuestaUsuario: respuestaUsuario ?? this.respuestaUsuario,
      autoevaluacion: autoevaluacion ?? this.autoevaluacion,
      fechaUtc: fechaUtc ?? this.fechaUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tarjetaId.present) {
      map['tarjeta_id'] = Variable<String>(tarjetaId.value);
    }
    if (respuestaUsuario.present) {
      map['respuesta_usuario'] = Variable<String>(respuestaUsuario.value);
    }
    if (autoevaluacion.present) {
      map['autoevaluacion'] = Variable<String>(autoevaluacion.value);
    }
    if (fechaUtc.present) {
      map['fecha_utc'] = Variable<DateTime>(fechaUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistorialVerificacionCalidadCompanion(')
          ..write('id: $id, ')
          ..write('tarjetaId: $tarjetaId, ')
          ..write('respuestaUsuario: $respuestaUsuario, ')
          ..write('autoevaluacion: $autoevaluacion, ')
          ..write('fechaUtc: $fechaUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CentrosAcopioTable centrosAcopio = $CentrosAcopioTable(this);
  late final $RutasAcopioTable rutasAcopio = $RutasAcopioTable(this);
  late final $RecolectoresTable recolectores = $RecolectoresTable(this);
  late final $JornadasTable jornadas = $JornadasTable(this);
  late final $ProductoresTable productores = $ProductoresTable(this);
  late final $EntregasLecheTable entregasLeche = $EntregasLecheTable(this);
  late final $EntregasDeclaradasTable entregasDeclaradas =
      $EntregasDeclaradasTable(this);
  late final $ControlesCalidadTable controlesCalidad =
      $ControlesCalidadTable(this);
  late final $DetallesRecepcionPlantaTable detallesRecepcionPlanta =
      $DetallesRecepcionPlantaTable(this);
  late final $TarjetasVerificacionCalidadTable tarjetasVerificacionCalidad =
      $TarjetasVerificacionCalidadTable(this);
  late final $HistorialVerificacionCalidadTable historialVerificacionCalidad =
      $HistorialVerificacionCalidadTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        centrosAcopio,
        rutasAcopio,
        recolectores,
        jornadas,
        productores,
        entregasLeche,
        entregasDeclaradas,
        controlesCalidad,
        detallesRecepcionPlanta,
        tarjetasVerificacionCalidad,
        historialVerificacionCalidad
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('entregas_leche',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('controles_calidad', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('entregas_leche',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('detalles_recepcion_planta', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('tarjetas_verificacion_calidad',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('historial_verificacion_calidad',
                  kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$CentrosAcopioTableCreateCompanionBuilder = CentrosAcopioCompanion
    Function({
  required String id,
  required String nombreCentro,
  required String ubicacion,
  required double capacidadLitros,
  Value<double> temperaturaObjetivoC,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});
typedef $$CentrosAcopioTableUpdateCompanionBuilder = CentrosAcopioCompanion
    Function({
  Value<String> id,
  Value<String> nombreCentro,
  Value<String> ubicacion,
  Value<double> capacidadLitros,
  Value<double> temperaturaObjetivoC,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});

final class $$CentrosAcopioTableReferences extends BaseReferences<_$AppDatabase,
    $CentrosAcopioTable, CentroAcopioRow> {
  $$CentrosAcopioTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RutasAcopioTable, List<RutaAcopioRow>>
      _rutasAcopioRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.rutasAcopio,
              aliasName: 'centros_acopio__id__rutas_acopio__centro_acopio_id');

  $$RutasAcopioTableProcessedTableManager get rutasAcopioRefs {
    final manager = $$RutasAcopioTableTableManager($_db, $_db.rutasAcopio)
        .filter(
            (f) => f.centroAcopioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rutasAcopioRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$JornadasTable, List<JornadaRow>>
      _jornadasRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.jornadas,
              aliasName: 'centros_acopio__id__jornadas__centro_acopio_id');

  $$JornadasTableProcessedTableManager get jornadasRefs {
    final manager = $$JornadasTableTableManager($_db, $_db.jornadas).filter(
        (f) => f.centroAcopioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_jornadasRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DetallesRecepcionPlantaTable,
      List<DetalleRecepcionPlantaRow>> _detallesRecepcionPlantaRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.detallesRecepcionPlanta,
          aliasName:
              'centros_acopio__id__detalles_recepcion_planta__centro_acopio_id');

  $$DetallesRecepcionPlantaTableProcessedTableManager
      get detallesRecepcionPlantaRefs {
    final manager = $$DetallesRecepcionPlantaTableTableManager(
            $_db, $_db.detallesRecepcionPlanta)
        .filter(
            (f) => f.centroAcopioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_detallesRecepcionPlantaRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CentrosAcopioTableFilterComposer
    extends Composer<_$AppDatabase, $CentrosAcopioTable> {
  $$CentrosAcopioTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombreCentro => $composableBuilder(
      column: $table.nombreCentro, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ubicacion => $composableBuilder(
      column: $table.ubicacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get capacidadLitros => $composableBuilder(
      column: $table.capacidadLitros,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get temperaturaObjetivoC => $composableBuilder(
      column: $table.temperaturaObjetivoC,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  Expression<bool> rutasAcopioRefs(
      Expression<bool> Function($$RutasAcopioTableFilterComposer f) f) {
    final $$RutasAcopioTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.rutasAcopio,
        getReferencedColumn: (t) => t.centroAcopioId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RutasAcopioTableFilterComposer(
              $db: $db,
              $table: $db.rutasAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> jornadasRefs(
      Expression<bool> Function($$JornadasTableFilterComposer f) f) {
    final $$JornadasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.jornadas,
        getReferencedColumn: (t) => t.centroAcopioId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JornadasTableFilterComposer(
              $db: $db,
              $table: $db.jornadas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> detallesRecepcionPlantaRefs(
      Expression<bool> Function($$DetallesRecepcionPlantaTableFilterComposer f)
          f) {
    final $$DetallesRecepcionPlantaTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.detallesRecepcionPlanta,
            getReferencedColumn: (t) => t.centroAcopioId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$DetallesRecepcionPlantaTableFilterComposer(
                  $db: $db,
                  $table: $db.detallesRecepcionPlanta,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$CentrosAcopioTableOrderingComposer
    extends Composer<_$AppDatabase, $CentrosAcopioTable> {
  $$CentrosAcopioTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombreCentro => $composableBuilder(
      column: $table.nombreCentro,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ubicacion => $composableBuilder(
      column: $table.ubicacion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get capacidadLitros => $composableBuilder(
      column: $table.capacidadLitros,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get temperaturaObjetivoC => $composableBuilder(
      column: $table.temperaturaObjetivoC,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));
}

class $$CentrosAcopioTableAnnotationComposer
    extends Composer<_$AppDatabase, $CentrosAcopioTable> {
  $$CentrosAcopioTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombreCentro => $composableBuilder(
      column: $table.nombreCentro, builder: (column) => column);

  GeneratedColumn<String> get ubicacion =>
      $composableBuilder(column: $table.ubicacion, builder: (column) => column);

  GeneratedColumn<double> get capacidadLitros => $composableBuilder(
      column: $table.capacidadLitros, builder: (column) => column);

  GeneratedColumn<double> get temperaturaObjetivoC => $composableBuilder(
      column: $table.temperaturaObjetivoC, builder: (column) => column);

  GeneratedColumn<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  Expression<T> rutasAcopioRefs<T extends Object>(
      Expression<T> Function($$RutasAcopioTableAnnotationComposer a) f) {
    final $$RutasAcopioTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.rutasAcopio,
        getReferencedColumn: (t) => t.centroAcopioId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RutasAcopioTableAnnotationComposer(
              $db: $db,
              $table: $db.rutasAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> jornadasRefs<T extends Object>(
      Expression<T> Function($$JornadasTableAnnotationComposer a) f) {
    final $$JornadasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.jornadas,
        getReferencedColumn: (t) => t.centroAcopioId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JornadasTableAnnotationComposer(
              $db: $db,
              $table: $db.jornadas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> detallesRecepcionPlantaRefs<T extends Object>(
      Expression<T> Function($$DetallesRecepcionPlantaTableAnnotationComposer a)
          f) {
    final $$DetallesRecepcionPlantaTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.detallesRecepcionPlanta,
            getReferencedColumn: (t) => t.centroAcopioId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$DetallesRecepcionPlantaTableAnnotationComposer(
                  $db: $db,
                  $table: $db.detallesRecepcionPlanta,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$CentrosAcopioTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CentrosAcopioTable,
    CentroAcopioRow,
    $$CentrosAcopioTableFilterComposer,
    $$CentrosAcopioTableOrderingComposer,
    $$CentrosAcopioTableAnnotationComposer,
    $$CentrosAcopioTableCreateCompanionBuilder,
    $$CentrosAcopioTableUpdateCompanionBuilder,
    (CentroAcopioRow, $$CentrosAcopioTableReferences),
    CentroAcopioRow,
    PrefetchHooks Function(
        {bool rutasAcopioRefs,
        bool jornadasRefs,
        bool detallesRecepcionPlantaRefs})> {
  $$CentrosAcopioTableTableManager(_$AppDatabase db, $CentrosAcopioTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CentrosAcopioTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CentrosAcopioTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CentrosAcopioTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nombreCentro = const Value.absent(),
            Value<String> ubicacion = const Value.absent(),
            Value<double> capacidadLitros = const Value.absent(),
            Value<double> temperaturaObjetivoC = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CentrosAcopioCompanion(
            id: id,
            nombreCentro: nombreCentro,
            ubicacion: ubicacion,
            capacidadLitros: capacidadLitros,
            temperaturaObjetivoC: temperaturaObjetivoC,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nombreCentro,
            required String ubicacion,
            required double capacidadLitros,
            Value<double> temperaturaObjetivoC = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CentrosAcopioCompanion.insert(
            id: id,
            nombreCentro: nombreCentro,
            ubicacion: ubicacion,
            capacidadLitros: capacidadLitros,
            temperaturaObjetivoC: temperaturaObjetivoC,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CentrosAcopioTable, CentroAcopioRow>(table),
                    $$CentrosAcopioTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {rutasAcopioRefs = false,
              jornadasRefs = false,
              detallesRecepcionPlantaRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (rutasAcopioRefs) db.rutasAcopio,
                if (jornadasRefs) db.jornadas,
                if (detallesRecepcionPlantaRefs) db.detallesRecepcionPlanta
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (rutasAcopioRefs)
                    await $_getPrefetchedDataByColumns<
                            CentroAcopioRow,
                            $CentrosAcopioTable,
                            RutaAcopioRow,
                            $RutasAcopioTable>(
                        currentTable: table,
                        referencedTable: $$CentrosAcopioTableReferences
                            ._rutasAcopioRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CentrosAcopioTableReferences(db, table, p0)
                                .rutasAcopioRefs,
                        currentColumn: 'id',
                        referencedColumn: 'centro_acopio_id',
                        typedResults: items),
                  if (jornadasRefs)
                    await $_getPrefetchedDataByColumns<CentroAcopioRow,
                            $CentrosAcopioTable, JornadaRow, $JornadasTable>(
                        currentTable: table,
                        referencedTable: $$CentrosAcopioTableReferences
                            ._jornadasRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CentrosAcopioTableReferences(db, table, p0)
                                .jornadasRefs,
                        currentColumn: 'id',
                        referencedColumn: 'centro_acopio_id',
                        typedResults: items),
                  if (detallesRecepcionPlantaRefs)
                    await $_getPrefetchedDataByColumns<
                            CentroAcopioRow,
                            $CentrosAcopioTable,
                            DetalleRecepcionPlantaRow,
                            $DetallesRecepcionPlantaTable>(
                        currentTable: table,
                        referencedTable: $$CentrosAcopioTableReferences
                            ._detallesRecepcionPlantaRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CentrosAcopioTableReferences(db, table, p0)
                                .detallesRecepcionPlantaRefs,
                        currentColumn: 'id',
                        referencedColumn: 'centro_acopio_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CentrosAcopioTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CentrosAcopioTable,
    CentroAcopioRow,
    $$CentrosAcopioTableFilterComposer,
    $$CentrosAcopioTableOrderingComposer,
    $$CentrosAcopioTableAnnotationComposer,
    $$CentrosAcopioTableCreateCompanionBuilder,
    $$CentrosAcopioTableUpdateCompanionBuilder,
    (CentroAcopioRow, $$CentrosAcopioTableReferences),
    CentroAcopioRow,
    PrefetchHooks Function(
        {bool rutasAcopioRefs,
        bool jornadasRefs,
        bool detallesRecepcionPlantaRefs})>;
typedef $$RutasAcopioTableCreateCompanionBuilder = RutasAcopioCompanion
    Function({
  required String id,
  required String centroAcopioId,
  required String nombreRuta,
  required String zonaCobertura,
  required String diaRecoleccion,
  Value<bool> activa,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});
typedef $$RutasAcopioTableUpdateCompanionBuilder = RutasAcopioCompanion
    Function({
  Value<String> id,
  Value<String> centroAcopioId,
  Value<String> nombreRuta,
  Value<String> zonaCobertura,
  Value<String> diaRecoleccion,
  Value<bool> activa,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});

final class $$RutasAcopioTableReferences
    extends BaseReferences<_$AppDatabase, $RutasAcopioTable, RutaAcopioRow> {
  $$RutasAcopioTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CentrosAcopioTable _centroAcopioIdTable(_$AppDatabase db) =>
      db.centrosAcopio
          .createAlias('rutas_acopio__centro_acopio_id__centros_acopio__id');

  $$CentrosAcopioTableProcessedTableManager get centroAcopioId {
    final $_column = $_itemColumn<String>('centro_acopio_id')!;

    final manager = $$CentrosAcopioTableTableManager($_db, $_db.centrosAcopio)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_centroAcopioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$JornadasTable, List<JornadaRow>>
      _jornadasRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.jornadas,
              aliasName: 'rutas_acopio__id__jornadas__ruta_acopio_id');

  $$JornadasTableProcessedTableManager get jornadasRefs {
    final manager = $$JornadasTableTableManager($_db, $_db.jornadas).filter(
        (f) => f.rutaAcopioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_jornadasRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ProductoresTable, List<ProductorRow>>
      _productoresRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.productores,
              aliasName: 'rutas_acopio__id__productores__ruta_acopio_id');

  $$ProductoresTableProcessedTableManager get productoresRefs {
    final manager = $$ProductoresTableTableManager($_db, $_db.productores)
        .filter(
            (f) => f.rutaAcopioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productoresRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$RutasAcopioTableFilterComposer
    extends Composer<_$AppDatabase, $RutasAcopioTable> {
  $$RutasAcopioTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombreRuta => $composableBuilder(
      column: $table.nombreRuta, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get zonaCobertura => $composableBuilder(
      column: $table.zonaCobertura, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get diaRecoleccion => $composableBuilder(
      column: $table.diaRecoleccion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get activa => $composableBuilder(
      column: $table.activa, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  $$CentrosAcopioTableFilterComposer get centroAcopioId {
    final $$CentrosAcopioTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.centroAcopioId,
        referencedTable: $db.centrosAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CentrosAcopioTableFilterComposer(
              $db: $db,
              $table: $db.centrosAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> jornadasRefs(
      Expression<bool> Function($$JornadasTableFilterComposer f) f) {
    final $$JornadasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.jornadas,
        getReferencedColumn: (t) => t.rutaAcopioId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JornadasTableFilterComposer(
              $db: $db,
              $table: $db.jornadas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> productoresRefs(
      Expression<bool> Function($$ProductoresTableFilterComposer f) f) {
    final $$ProductoresTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.productores,
        getReferencedColumn: (t) => t.rutaAcopioId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductoresTableFilterComposer(
              $db: $db,
              $table: $db.productores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RutasAcopioTableOrderingComposer
    extends Composer<_$AppDatabase, $RutasAcopioTable> {
  $$RutasAcopioTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombreRuta => $composableBuilder(
      column: $table.nombreRuta, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get zonaCobertura => $composableBuilder(
      column: $table.zonaCobertura,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get diaRecoleccion => $composableBuilder(
      column: $table.diaRecoleccion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get activa => $composableBuilder(
      column: $table.activa, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));

  $$CentrosAcopioTableOrderingComposer get centroAcopioId {
    final $$CentrosAcopioTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.centroAcopioId,
        referencedTable: $db.centrosAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CentrosAcopioTableOrderingComposer(
              $db: $db,
              $table: $db.centrosAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RutasAcopioTableAnnotationComposer
    extends Composer<_$AppDatabase, $RutasAcopioTable> {
  $$RutasAcopioTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombreRuta => $composableBuilder(
      column: $table.nombreRuta, builder: (column) => column);

  GeneratedColumn<String> get zonaCobertura => $composableBuilder(
      column: $table.zonaCobertura, builder: (column) => column);

  GeneratedColumn<String> get diaRecoleccion => $composableBuilder(
      column: $table.diaRecoleccion, builder: (column) => column);

  GeneratedColumn<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => column);

  GeneratedColumn<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  $$CentrosAcopioTableAnnotationComposer get centroAcopioId {
    final $$CentrosAcopioTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.centroAcopioId,
        referencedTable: $db.centrosAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CentrosAcopioTableAnnotationComposer(
              $db: $db,
              $table: $db.centrosAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> jornadasRefs<T extends Object>(
      Expression<T> Function($$JornadasTableAnnotationComposer a) f) {
    final $$JornadasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.jornadas,
        getReferencedColumn: (t) => t.rutaAcopioId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JornadasTableAnnotationComposer(
              $db: $db,
              $table: $db.jornadas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> productoresRefs<T extends Object>(
      Expression<T> Function($$ProductoresTableAnnotationComposer a) f) {
    final $$ProductoresTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.productores,
        getReferencedColumn: (t) => t.rutaAcopioId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductoresTableAnnotationComposer(
              $db: $db,
              $table: $db.productores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RutasAcopioTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RutasAcopioTable,
    RutaAcopioRow,
    $$RutasAcopioTableFilterComposer,
    $$RutasAcopioTableOrderingComposer,
    $$RutasAcopioTableAnnotationComposer,
    $$RutasAcopioTableCreateCompanionBuilder,
    $$RutasAcopioTableUpdateCompanionBuilder,
    (RutaAcopioRow, $$RutasAcopioTableReferences),
    RutaAcopioRow,
    PrefetchHooks Function(
        {bool centroAcopioId, bool jornadasRefs, bool productoresRefs})> {
  $$RutasAcopioTableTableManager(_$AppDatabase db, $RutasAcopioTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RutasAcopioTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RutasAcopioTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RutasAcopioTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> centroAcopioId = const Value.absent(),
            Value<String> nombreRuta = const Value.absent(),
            Value<String> zonaCobertura = const Value.absent(),
            Value<String> diaRecoleccion = const Value.absent(),
            Value<bool> activa = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RutasAcopioCompanion(
            id: id,
            centroAcopioId: centroAcopioId,
            nombreRuta: nombreRuta,
            zonaCobertura: zonaCobertura,
            diaRecoleccion: diaRecoleccion,
            activa: activa,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String centroAcopioId,
            required String nombreRuta,
            required String zonaCobertura,
            required String diaRecoleccion,
            Value<bool> activa = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RutasAcopioCompanion.insert(
            id: id,
            centroAcopioId: centroAcopioId,
            nombreRuta: nombreRuta,
            zonaCobertura: zonaCobertura,
            diaRecoleccion: diaRecoleccion,
            activa: activa,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$RutasAcopioTable, RutaAcopioRow>(table),
                    $$RutasAcopioTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {centroAcopioId = false,
              jornadasRefs = false,
              productoresRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (jornadasRefs) db.jornadas,
                if (productoresRefs) db.productores
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (centroAcopioId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.centroAcopioId,
                    referencedTable:
                        $$RutasAcopioTableReferences._centroAcopioIdTable(db),
                    referencedColumn: $$RutasAcopioTableReferences
                        ._centroAcopioIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (jornadasRefs)
                    await $_getPrefetchedDataByColumns<RutaAcopioRow,
                            $RutasAcopioTable, JornadaRow, $JornadasTable>(
                        currentTable: table,
                        referencedTable:
                            $$RutasAcopioTableReferences._jornadasRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RutasAcopioTableReferences(db, table, p0)
                                .jornadasRefs,
                        currentColumn: 'id',
                        referencedColumn: 'ruta_acopio_id',
                        typedResults: items),
                  if (productoresRefs)
                    await $_getPrefetchedDataByColumns<RutaAcopioRow,
                            $RutasAcopioTable, ProductorRow, $ProductoresTable>(
                        currentTable: table,
                        referencedTable: $$RutasAcopioTableReferences
                            ._productoresRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RutasAcopioTableReferences(db, table, p0)
                                .productoresRefs,
                        currentColumn: 'id',
                        referencedColumn: 'ruta_acopio_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$RutasAcopioTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RutasAcopioTable,
    RutaAcopioRow,
    $$RutasAcopioTableFilterComposer,
    $$RutasAcopioTableOrderingComposer,
    $$RutasAcopioTableAnnotationComposer,
    $$RutasAcopioTableCreateCompanionBuilder,
    $$RutasAcopioTableUpdateCompanionBuilder,
    (RutaAcopioRow, $$RutasAcopioTableReferences),
    RutaAcopioRow,
    PrefetchHooks Function(
        {bool centroAcopioId, bool jornadasRefs, bool productoresRefs})>;
typedef $$RecolectoresTableCreateCompanionBuilder = RecolectoresCompanion
    Function({
  required String id,
  required String nombreCompleto,
  required String documentoIdentidad,
  required String codigoVehiculoRuta,
  Value<String> rol,
  Value<bool> activo,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});
typedef $$RecolectoresTableUpdateCompanionBuilder = RecolectoresCompanion
    Function({
  Value<String> id,
  Value<String> nombreCompleto,
  Value<String> documentoIdentidad,
  Value<String> codigoVehiculoRuta,
  Value<String> rol,
  Value<bool> activo,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});

final class $$RecolectoresTableReferences
    extends BaseReferences<_$AppDatabase, $RecolectoresTable, RecolectorRow> {
  $$RecolectoresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$JornadasTable, List<JornadaRow>>
      _jornadasRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.jornadas,
              aliasName: 'recolectores__id__jornadas__recolector_id');

  $$JornadasTableProcessedTableManager get jornadasRefs {
    final manager = $$JornadasTableTableManager($_db, $_db.jornadas).filter(
        (f) => f.recolectorId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_jornadasRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$EntregasLecheTable, List<EntregaLecheRow>>
      _entregasLecheRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.entregasLeche,
              aliasName: 'recolectores__id__entregas_leche__recolector_id');

  $$EntregasLecheTableProcessedTableManager get entregasLecheRefs {
    final manager = $$EntregasLecheTableTableManager($_db, $_db.entregasLeche)
        .filter(
            (f) => f.recolectorId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entregasLecheRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$RecolectoresTableFilterComposer
    extends Composer<_$AppDatabase, $RecolectoresTable> {
  $$RecolectoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombreCompleto => $composableBuilder(
      column: $table.nombreCompleto,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get documentoIdentidad => $composableBuilder(
      column: $table.documentoIdentidad,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get codigoVehiculoRuta => $composableBuilder(
      column: $table.codigoVehiculoRuta,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rol => $composableBuilder(
      column: $table.rol, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get activo => $composableBuilder(
      column: $table.activo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  Expression<bool> jornadasRefs(
      Expression<bool> Function($$JornadasTableFilterComposer f) f) {
    final $$JornadasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.jornadas,
        getReferencedColumn: (t) => t.recolectorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JornadasTableFilterComposer(
              $db: $db,
              $table: $db.jornadas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> entregasLecheRefs(
      Expression<bool> Function($$EntregasLecheTableFilterComposer f) f) {
    final $$EntregasLecheTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.recolectorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableFilterComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RecolectoresTableOrderingComposer
    extends Composer<_$AppDatabase, $RecolectoresTable> {
  $$RecolectoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombreCompleto => $composableBuilder(
      column: $table.nombreCompleto,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get documentoIdentidad => $composableBuilder(
      column: $table.documentoIdentidad,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get codigoVehiculoRuta => $composableBuilder(
      column: $table.codigoVehiculoRuta,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rol => $composableBuilder(
      column: $table.rol, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get activo => $composableBuilder(
      column: $table.activo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));
}

class $$RecolectoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecolectoresTable> {
  $$RecolectoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombreCompleto => $composableBuilder(
      column: $table.nombreCompleto, builder: (column) => column);

  GeneratedColumn<String> get documentoIdentidad => $composableBuilder(
      column: $table.documentoIdentidad, builder: (column) => column);

  GeneratedColumn<String> get codigoVehiculoRuta => $composableBuilder(
      column: $table.codigoVehiculoRuta, builder: (column) => column);

  GeneratedColumn<String> get rol =>
      $composableBuilder(column: $table.rol, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  GeneratedColumn<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  Expression<T> jornadasRefs<T extends Object>(
      Expression<T> Function($$JornadasTableAnnotationComposer a) f) {
    final $$JornadasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.jornadas,
        getReferencedColumn: (t) => t.recolectorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JornadasTableAnnotationComposer(
              $db: $db,
              $table: $db.jornadas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> entregasLecheRefs<T extends Object>(
      Expression<T> Function($$EntregasLecheTableAnnotationComposer a) f) {
    final $$EntregasLecheTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.recolectorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableAnnotationComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RecolectoresTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RecolectoresTable,
    RecolectorRow,
    $$RecolectoresTableFilterComposer,
    $$RecolectoresTableOrderingComposer,
    $$RecolectoresTableAnnotationComposer,
    $$RecolectoresTableCreateCompanionBuilder,
    $$RecolectoresTableUpdateCompanionBuilder,
    (RecolectorRow, $$RecolectoresTableReferences),
    RecolectorRow,
    PrefetchHooks Function({bool jornadasRefs, bool entregasLecheRefs})> {
  $$RecolectoresTableTableManager(_$AppDatabase db, $RecolectoresTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecolectoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecolectoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecolectoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nombreCompleto = const Value.absent(),
            Value<String> documentoIdentidad = const Value.absent(),
            Value<String> codigoVehiculoRuta = const Value.absent(),
            Value<String> rol = const Value.absent(),
            Value<bool> activo = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecolectoresCompanion(
            id: id,
            nombreCompleto: nombreCompleto,
            documentoIdentidad: documentoIdentidad,
            codigoVehiculoRuta: codigoVehiculoRuta,
            rol: rol,
            activo: activo,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nombreCompleto,
            required String documentoIdentidad,
            required String codigoVehiculoRuta,
            Value<String> rol = const Value.absent(),
            Value<bool> activo = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecolectoresCompanion.insert(
            id: id,
            nombreCompleto: nombreCompleto,
            documentoIdentidad: documentoIdentidad,
            codigoVehiculoRuta: codigoVehiculoRuta,
            rol: rol,
            activo: activo,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$RecolectoresTable, RecolectorRow>(table),
                    $$RecolectoresTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {jornadasRefs = false, entregasLecheRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (jornadasRefs) db.jornadas,
                if (entregasLecheRefs) db.entregasLeche
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (jornadasRefs)
                    await $_getPrefetchedDataByColumns<RecolectorRow,
                            $RecolectoresTable, JornadaRow, $JornadasTable>(
                        currentTable: table,
                        referencedTable: $$RecolectoresTableReferences
                            ._jornadasRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RecolectoresTableReferences(db, table, p0)
                                .jornadasRefs,
                        currentColumn: 'id',
                        referencedColumn: 'recolector_id',
                        typedResults: items),
                  if (entregasLecheRefs)
                    await $_getPrefetchedDataByColumns<
                            RecolectorRow,
                            $RecolectoresTable,
                            EntregaLecheRow,
                            $EntregasLecheTable>(
                        currentTable: table,
                        referencedTable: $$RecolectoresTableReferences
                            ._entregasLecheRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RecolectoresTableReferences(db, table, p0)
                                .entregasLecheRefs,
                        currentColumn: 'id',
                        referencedColumn: 'recolector_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$RecolectoresTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RecolectoresTable,
    RecolectorRow,
    $$RecolectoresTableFilterComposer,
    $$RecolectoresTableOrderingComposer,
    $$RecolectoresTableAnnotationComposer,
    $$RecolectoresTableCreateCompanionBuilder,
    $$RecolectoresTableUpdateCompanionBuilder,
    (RecolectorRow, $$RecolectoresTableReferences),
    RecolectorRow,
    PrefetchHooks Function({bool jornadasRefs, bool entregasLecheRefs})>;
typedef $$JornadasTableCreateCompanionBuilder = JornadasCompanion Function({
  required String id,
  required String rutaAcopioId,
  required String centroAcopioId,
  required String recolectorId,
  required DateTime fechaJornada,
  Value<String> turno,
  Value<String> estadoJornada,
  Value<String> observaciones,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});
typedef $$JornadasTableUpdateCompanionBuilder = JornadasCompanion Function({
  Value<String> id,
  Value<String> rutaAcopioId,
  Value<String> centroAcopioId,
  Value<String> recolectorId,
  Value<DateTime> fechaJornada,
  Value<String> turno,
  Value<String> estadoJornada,
  Value<String> observaciones,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});

final class $$JornadasTableReferences
    extends BaseReferences<_$AppDatabase, $JornadasTable, JornadaRow> {
  $$JornadasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RutasAcopioTable _rutaAcopioIdTable(_$AppDatabase db) =>
      db.rutasAcopio.createAlias('jornadas__ruta_acopio_id__rutas_acopio__id');

  $$RutasAcopioTableProcessedTableManager get rutaAcopioId {
    final $_column = $_itemColumn<String>('ruta_acopio_id')!;

    final manager = $$RutasAcopioTableTableManager($_db, $_db.rutasAcopio)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rutaAcopioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CentrosAcopioTable _centroAcopioIdTable(_$AppDatabase db) =>
      db.centrosAcopio
          .createAlias('jornadas__centro_acopio_id__centros_acopio__id');

  $$CentrosAcopioTableProcessedTableManager get centroAcopioId {
    final $_column = $_itemColumn<String>('centro_acopio_id')!;

    final manager = $$CentrosAcopioTableTableManager($_db, $_db.centrosAcopio)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_centroAcopioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $RecolectoresTable _recolectorIdTable(_$AppDatabase db) =>
      db.recolectores.createAlias('jornadas__recolector_id__recolectores__id');

  $$RecolectoresTableProcessedTableManager get recolectorId {
    final $_column = $_itemColumn<String>('recolector_id')!;

    final manager = $$RecolectoresTableTableManager($_db, $_db.recolectores)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recolectorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$EntregasLecheTable, List<EntregaLecheRow>>
      _entregasLecheRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.entregasLeche,
              aliasName: 'jornadas__id__entregas_leche__jornada_id');

  $$EntregasLecheTableProcessedTableManager get entregasLecheRefs {
    final manager = $$EntregasLecheTableTableManager($_db, $_db.entregasLeche)
        .filter((f) => f.jornadaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entregasLecheRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$JornadasTableFilterComposer
    extends Composer<_$AppDatabase, $JornadasTable> {
  $$JornadasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaJornada => $composableBuilder(
      column: $table.fechaJornada, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get turno => $composableBuilder(
      column: $table.turno, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoJornada => $composableBuilder(
      column: $table.estadoJornada, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get observaciones => $composableBuilder(
      column: $table.observaciones, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  $$RutasAcopioTableFilterComposer get rutaAcopioId {
    final $$RutasAcopioTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rutaAcopioId,
        referencedTable: $db.rutasAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RutasAcopioTableFilterComposer(
              $db: $db,
              $table: $db.rutasAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CentrosAcopioTableFilterComposer get centroAcopioId {
    final $$CentrosAcopioTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.centroAcopioId,
        referencedTable: $db.centrosAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CentrosAcopioTableFilterComposer(
              $db: $db,
              $table: $db.centrosAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$RecolectoresTableFilterComposer get recolectorId {
    final $$RecolectoresTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recolectorId,
        referencedTable: $db.recolectores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RecolectoresTableFilterComposer(
              $db: $db,
              $table: $db.recolectores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> entregasLecheRefs(
      Expression<bool> Function($$EntregasLecheTableFilterComposer f) f) {
    final $$EntregasLecheTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.jornadaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableFilterComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$JornadasTableOrderingComposer
    extends Composer<_$AppDatabase, $JornadasTable> {
  $$JornadasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaJornada => $composableBuilder(
      column: $table.fechaJornada,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get turno => $composableBuilder(
      column: $table.turno, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoJornada => $composableBuilder(
      column: $table.estadoJornada,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get observaciones => $composableBuilder(
      column: $table.observaciones,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));

  $$RutasAcopioTableOrderingComposer get rutaAcopioId {
    final $$RutasAcopioTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rutaAcopioId,
        referencedTable: $db.rutasAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RutasAcopioTableOrderingComposer(
              $db: $db,
              $table: $db.rutasAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CentrosAcopioTableOrderingComposer get centroAcopioId {
    final $$CentrosAcopioTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.centroAcopioId,
        referencedTable: $db.centrosAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CentrosAcopioTableOrderingComposer(
              $db: $db,
              $table: $db.centrosAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$RecolectoresTableOrderingComposer get recolectorId {
    final $$RecolectoresTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recolectorId,
        referencedTable: $db.recolectores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RecolectoresTableOrderingComposer(
              $db: $db,
              $table: $db.recolectores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$JornadasTableAnnotationComposer
    extends Composer<_$AppDatabase, $JornadasTable> {
  $$JornadasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaJornada => $composableBuilder(
      column: $table.fechaJornada, builder: (column) => column);

  GeneratedColumn<String> get turno =>
      $composableBuilder(column: $table.turno, builder: (column) => column);

  GeneratedColumn<String> get estadoJornada => $composableBuilder(
      column: $table.estadoJornada, builder: (column) => column);

  GeneratedColumn<String> get observaciones => $composableBuilder(
      column: $table.observaciones, builder: (column) => column);

  GeneratedColumn<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  $$RutasAcopioTableAnnotationComposer get rutaAcopioId {
    final $$RutasAcopioTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rutaAcopioId,
        referencedTable: $db.rutasAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RutasAcopioTableAnnotationComposer(
              $db: $db,
              $table: $db.rutasAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CentrosAcopioTableAnnotationComposer get centroAcopioId {
    final $$CentrosAcopioTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.centroAcopioId,
        referencedTable: $db.centrosAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CentrosAcopioTableAnnotationComposer(
              $db: $db,
              $table: $db.centrosAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$RecolectoresTableAnnotationComposer get recolectorId {
    final $$RecolectoresTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recolectorId,
        referencedTable: $db.recolectores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RecolectoresTableAnnotationComposer(
              $db: $db,
              $table: $db.recolectores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> entregasLecheRefs<T extends Object>(
      Expression<T> Function($$EntregasLecheTableAnnotationComposer a) f) {
    final $$EntregasLecheTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.jornadaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableAnnotationComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$JornadasTableTableManager extends RootTableManager<
    _$AppDatabase,
    $JornadasTable,
    JornadaRow,
    $$JornadasTableFilterComposer,
    $$JornadasTableOrderingComposer,
    $$JornadasTableAnnotationComposer,
    $$JornadasTableCreateCompanionBuilder,
    $$JornadasTableUpdateCompanionBuilder,
    (JornadaRow, $$JornadasTableReferences),
    JornadaRow,
    PrefetchHooks Function(
        {bool rutaAcopioId,
        bool centroAcopioId,
        bool recolectorId,
        bool entregasLecheRefs})> {
  $$JornadasTableTableManager(_$AppDatabase db, $JornadasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JornadasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JornadasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JornadasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> rutaAcopioId = const Value.absent(),
            Value<String> centroAcopioId = const Value.absent(),
            Value<String> recolectorId = const Value.absent(),
            Value<DateTime> fechaJornada = const Value.absent(),
            Value<String> turno = const Value.absent(),
            Value<String> estadoJornada = const Value.absent(),
            Value<String> observaciones = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              JornadasCompanion(
            id: id,
            rutaAcopioId: rutaAcopioId,
            centroAcopioId: centroAcopioId,
            recolectorId: recolectorId,
            fechaJornada: fechaJornada,
            turno: turno,
            estadoJornada: estadoJornada,
            observaciones: observaciones,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String rutaAcopioId,
            required String centroAcopioId,
            required String recolectorId,
            required DateTime fechaJornada,
            Value<String> turno = const Value.absent(),
            Value<String> estadoJornada = const Value.absent(),
            Value<String> observaciones = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              JornadasCompanion.insert(
            id: id,
            rutaAcopioId: rutaAcopioId,
            centroAcopioId: centroAcopioId,
            recolectorId: recolectorId,
            fechaJornada: fechaJornada,
            turno: turno,
            estadoJornada: estadoJornada,
            observaciones: observaciones,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$JornadasTable, JornadaRow>(table),
                    $$JornadasTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {rutaAcopioId = false,
              centroAcopioId = false,
              recolectorId = false,
              entregasLecheRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (entregasLecheRefs) db.entregasLeche
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (rutaAcopioId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.rutaAcopioId,
                    referencedTable:
                        $$JornadasTableReferences._rutaAcopioIdTable(db),
                    referencedColumn:
                        $$JornadasTableReferences._rutaAcopioIdTable(db).id,
                  ) as T;
                }
                if (centroAcopioId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.centroAcopioId,
                    referencedTable:
                        $$JornadasTableReferences._centroAcopioIdTable(db),
                    referencedColumn:
                        $$JornadasTableReferences._centroAcopioIdTable(db).id,
                  ) as T;
                }
                if (recolectorId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.recolectorId,
                    referencedTable:
                        $$JornadasTableReferences._recolectorIdTable(db),
                    referencedColumn:
                        $$JornadasTableReferences._recolectorIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (entregasLecheRefs)
                    await $_getPrefetchedDataByColumns<
                            JornadaRow,
                            $JornadasTable,
                            EntregaLecheRow,
                            $EntregasLecheTable>(
                        currentTable: table,
                        referencedTable: $$JornadasTableReferences
                            ._entregasLecheRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$JornadasTableReferences(db, table, p0)
                                .entregasLecheRefs,
                        currentColumn: 'id',
                        referencedColumn: 'jornada_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$JornadasTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $JornadasTable,
    JornadaRow,
    $$JornadasTableFilterComposer,
    $$JornadasTableOrderingComposer,
    $$JornadasTableAnnotationComposer,
    $$JornadasTableCreateCompanionBuilder,
    $$JornadasTableUpdateCompanionBuilder,
    (JornadaRow, $$JornadasTableReferences),
    JornadaRow,
    PrefetchHooks Function(
        {bool rutaAcopioId,
        bool centroAcopioId,
        bool recolectorId,
        bool entregasLecheRefs})>;
typedef $$ProductoresTableCreateCompanionBuilder = ProductoresCompanion
    Function({
  required String id,
  required String rutaAcopioId,
  required String codigoProductor,
  required String nombreCompleto,
  required String documentoIdentidad,
  Value<String> telefono,
  required String comunidad,
  Value<String> estadoSync,
  Value<String?> remoteId,
  Value<SyncStatus> syncStatus,
  Value<int> updatedAtMs,
  Value<bool> isDeleted,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});
typedef $$ProductoresTableUpdateCompanionBuilder = ProductoresCompanion
    Function({
  Value<String> id,
  Value<String> rutaAcopioId,
  Value<String> codigoProductor,
  Value<String> nombreCompleto,
  Value<String> documentoIdentidad,
  Value<String> telefono,
  Value<String> comunidad,
  Value<String> estadoSync,
  Value<String?> remoteId,
  Value<SyncStatus> syncStatus,
  Value<int> updatedAtMs,
  Value<bool> isDeleted,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});

final class $$ProductoresTableReferences
    extends BaseReferences<_$AppDatabase, $ProductoresTable, ProductorRow> {
  $$ProductoresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RutasAcopioTable _rutaAcopioIdTable(_$AppDatabase db) =>
      db.rutasAcopio
          .createAlias('productores__ruta_acopio_id__rutas_acopio__id');

  $$RutasAcopioTableProcessedTableManager get rutaAcopioId {
    final $_column = $_itemColumn<String>('ruta_acopio_id')!;

    final manager = $$RutasAcopioTableTableManager($_db, $_db.rutasAcopio)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rutaAcopioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$EntregasLecheTable, List<EntregaLecheRow>>
      _entregasLecheRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.entregasLeche,
              aliasName: 'productores__id__entregas_leche__productor_id');

  $$EntregasLecheTableProcessedTableManager get entregasLecheRefs {
    final manager = $$EntregasLecheTableTableManager($_db, $_db.entregasLeche)
        .filter((f) => f.productorId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entregasLecheRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$EntregasDeclaradasTable,
      List<EntregaDeclaradaRow>> _entregasDeclaradasRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.entregasDeclaradas,
          aliasName: 'productores__id__entregas_declaradas__productor_id');

  $$EntregasDeclaradasTableProcessedTableManager get entregasDeclaradasRefs {
    final manager = $$EntregasDeclaradasTableTableManager(
            $_db, $_db.entregasDeclaradas)
        .filter((f) => f.productorId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_entregasDeclaradasRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ProductoresTableFilterComposer
    extends Composer<_$AppDatabase, $ProductoresTable> {
  $$ProductoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get codigoProductor => $composableBuilder(
      column: $table.codigoProductor,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombreCompleto => $composableBuilder(
      column: $table.nombreCompleto,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get documentoIdentidad => $composableBuilder(
      column: $table.documentoIdentidad,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get telefono => $composableBuilder(
      column: $table.telefono, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get comunidad => $composableBuilder(
      column: $table.comunidad, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, int> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  $$RutasAcopioTableFilterComposer get rutaAcopioId {
    final $$RutasAcopioTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rutaAcopioId,
        referencedTable: $db.rutasAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RutasAcopioTableFilterComposer(
              $db: $db,
              $table: $db.rutasAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> entregasLecheRefs(
      Expression<bool> Function($$EntregasLecheTableFilterComposer f) f) {
    final $$EntregasLecheTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.productorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableFilterComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> entregasDeclaradasRefs(
      Expression<bool> Function($$EntregasDeclaradasTableFilterComposer f) f) {
    final $$EntregasDeclaradasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.entregasDeclaradas,
        getReferencedColumn: (t) => t.productorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasDeclaradasTableFilterComposer(
              $db: $db,
              $table: $db.entregasDeclaradas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ProductoresTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductoresTable> {
  $$ProductoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get codigoProductor => $composableBuilder(
      column: $table.codigoProductor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombreCompleto => $composableBuilder(
      column: $table.nombreCompleto,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get documentoIdentidad => $composableBuilder(
      column: $table.documentoIdentidad,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get telefono => $composableBuilder(
      column: $table.telefono, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get comunidad => $composableBuilder(
      column: $table.comunidad, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));

  $$RutasAcopioTableOrderingComposer get rutaAcopioId {
    final $$RutasAcopioTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rutaAcopioId,
        referencedTable: $db.rutasAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RutasAcopioTableOrderingComposer(
              $db: $db,
              $table: $db.rutasAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ProductoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductoresTable> {
  $$ProductoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get codigoProductor => $composableBuilder(
      column: $table.codigoProductor, builder: (column) => column);

  GeneratedColumn<String> get nombreCompleto => $composableBuilder(
      column: $table.nombreCompleto, builder: (column) => column);

  GeneratedColumn<String> get documentoIdentidad => $composableBuilder(
      column: $table.documentoIdentidad, builder: (column) => column);

  GeneratedColumn<String> get telefono =>
      $composableBuilder(column: $table.telefono, builder: (column) => column);

  GeneratedColumn<String> get comunidad =>
      $composableBuilder(column: $table.comunidad, builder: (column) => column);

  GeneratedColumn<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, int> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  $$RutasAcopioTableAnnotationComposer get rutaAcopioId {
    final $$RutasAcopioTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.rutaAcopioId,
        referencedTable: $db.rutasAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RutasAcopioTableAnnotationComposer(
              $db: $db,
              $table: $db.rutasAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> entregasLecheRefs<T extends Object>(
      Expression<T> Function($$EntregasLecheTableAnnotationComposer a) f) {
    final $$EntregasLecheTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.productorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableAnnotationComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> entregasDeclaradasRefs<T extends Object>(
      Expression<T> Function($$EntregasDeclaradasTableAnnotationComposer a) f) {
    final $$EntregasDeclaradasTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.entregasDeclaradas,
            getReferencedColumn: (t) => t.productorId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$EntregasDeclaradasTableAnnotationComposer(
                  $db: $db,
                  $table: $db.entregasDeclaradas,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$ProductoresTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProductoresTable,
    ProductorRow,
    $$ProductoresTableFilterComposer,
    $$ProductoresTableOrderingComposer,
    $$ProductoresTableAnnotationComposer,
    $$ProductoresTableCreateCompanionBuilder,
    $$ProductoresTableUpdateCompanionBuilder,
    (ProductorRow, $$ProductoresTableReferences),
    ProductorRow,
    PrefetchHooks Function(
        {bool rutaAcopioId,
        bool entregasLecheRefs,
        bool entregasDeclaradasRefs})> {
  $$ProductoresTableTableManager(_$AppDatabase db, $ProductoresTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> rutaAcopioId = const Value.absent(),
            Value<String> codigoProductor = const Value.absent(),
            Value<String> nombreCompleto = const Value.absent(),
            Value<String> documentoIdentidad = const Value.absent(),
            Value<String> telefono = const Value.absent(),
            Value<String> comunidad = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<String?> remoteId = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductoresCompanion(
            id: id,
            rutaAcopioId: rutaAcopioId,
            codigoProductor: codigoProductor,
            nombreCompleto: nombreCompleto,
            documentoIdentidad: documentoIdentidad,
            telefono: telefono,
            comunidad: comunidad,
            estadoSync: estadoSync,
            remoteId: remoteId,
            syncStatus: syncStatus,
            updatedAtMs: updatedAtMs,
            isDeleted: isDeleted,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String rutaAcopioId,
            required String codigoProductor,
            required String nombreCompleto,
            required String documentoIdentidad,
            Value<String> telefono = const Value.absent(),
            required String comunidad,
            Value<String> estadoSync = const Value.absent(),
            Value<String?> remoteId = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductoresCompanion.insert(
            id: id,
            rutaAcopioId: rutaAcopioId,
            codigoProductor: codigoProductor,
            nombreCompleto: nombreCompleto,
            documentoIdentidad: documentoIdentidad,
            telefono: telefono,
            comunidad: comunidad,
            estadoSync: estadoSync,
            remoteId: remoteId,
            syncStatus: syncStatus,
            updatedAtMs: updatedAtMs,
            isDeleted: isDeleted,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ProductoresTable, ProductorRow>(table),
                    $$ProductoresTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {rutaAcopioId = false,
              entregasLecheRefs = false,
              entregasDeclaradasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (entregasLecheRefs) db.entregasLeche,
                if (entregasDeclaradasRefs) db.entregasDeclaradas
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (rutaAcopioId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.rutaAcopioId,
                    referencedTable:
                        $$ProductoresTableReferences._rutaAcopioIdTable(db),
                    referencedColumn:
                        $$ProductoresTableReferences._rutaAcopioIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (entregasLecheRefs)
                    await $_getPrefetchedDataByColumns<
                            ProductorRow,
                            $ProductoresTable,
                            EntregaLecheRow,
                            $EntregasLecheTable>(
                        currentTable: table,
                        referencedTable: $$ProductoresTableReferences
                            ._entregasLecheRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductoresTableReferences(db, table, p0)
                                .entregasLecheRefs,
                        currentColumn: 'id',
                        referencedColumn: 'productor_id',
                        typedResults: items),
                  if (entregasDeclaradasRefs)
                    await $_getPrefetchedDataByColumns<
                            ProductorRow,
                            $ProductoresTable,
                            EntregaDeclaradaRow,
                            $EntregasDeclaradasTable>(
                        currentTable: table,
                        referencedTable: $$ProductoresTableReferences
                            ._entregasDeclaradasRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductoresTableReferences(db, table, p0)
                                .entregasDeclaradasRefs,
                        currentColumn: 'id',
                        referencedColumn: 'productor_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ProductoresTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProductoresTable,
    ProductorRow,
    $$ProductoresTableFilterComposer,
    $$ProductoresTableOrderingComposer,
    $$ProductoresTableAnnotationComposer,
    $$ProductoresTableCreateCompanionBuilder,
    $$ProductoresTableUpdateCompanionBuilder,
    (ProductorRow, $$ProductoresTableReferences),
    ProductorRow,
    PrefetchHooks Function(
        {bool rutaAcopioId,
        bool entregasLecheRefs,
        bool entregasDeclaradasRefs})>;
typedef $$EntregasLecheTableCreateCompanionBuilder = EntregasLecheCompanion
    Function({
  required String id,
  required String jornadaId,
  required String productorId,
  required String recolectorId,
  required String codigoLoteTrazabilidad,
  Value<String?> origenOrdenoId,
  required DateTime fechaHoraEntrega,
  required double cantidadLitros,
  required String tipoEnvase,
  Value<String> estadoOperativo,
  Value<String> observaciones,
  Value<String> estadoSync,
  Value<String?> remoteId,
  Value<SyncStatus> syncStatus,
  Value<int> updatedAtMs,
  Value<bool> isDeleted,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});
typedef $$EntregasLecheTableUpdateCompanionBuilder = EntregasLecheCompanion
    Function({
  Value<String> id,
  Value<String> jornadaId,
  Value<String> productorId,
  Value<String> recolectorId,
  Value<String> codigoLoteTrazabilidad,
  Value<String?> origenOrdenoId,
  Value<DateTime> fechaHoraEntrega,
  Value<double> cantidadLitros,
  Value<String> tipoEnvase,
  Value<String> estadoOperativo,
  Value<String> observaciones,
  Value<String> estadoSync,
  Value<String?> remoteId,
  Value<SyncStatus> syncStatus,
  Value<int> updatedAtMs,
  Value<bool> isDeleted,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});

final class $$EntregasLecheTableReferences extends BaseReferences<_$AppDatabase,
    $EntregasLecheTable, EntregaLecheRow> {
  $$EntregasLecheTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $JornadasTable _jornadaIdTable(_$AppDatabase db) =>
      db.jornadas.createAlias('entregas_leche__jornada_id__jornadas__id');

  $$JornadasTableProcessedTableManager get jornadaId {
    final $_column = $_itemColumn<String>('jornada_id')!;

    final manager = $$JornadasTableTableManager($_db, $_db.jornadas)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jornadaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ProductoresTable _productorIdTable(_$AppDatabase db) => db.productores
      .createAlias('entregas_leche__productor_id__productores__id');

  $$ProductoresTableProcessedTableManager get productorId {
    final $_column = $_itemColumn<String>('productor_id')!;

    final manager = $$ProductoresTableTableManager($_db, $_db.productores)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $RecolectoresTable _recolectorIdTable(_$AppDatabase db) =>
      db.recolectores
          .createAlias('entregas_leche__recolector_id__recolectores__id');

  $$RecolectoresTableProcessedTableManager get recolectorId {
    final $_column = $_itemColumn<String>('recolector_id')!;

    final manager = $$RecolectoresTableTableManager($_db, $_db.recolectores)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recolectorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$ControlesCalidadTable, List<ControlCalidadRow>>
      _controlesCalidadRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.controlesCalidad,
              aliasName:
                  'entregas_leche__id__controles_calidad__entrega_leche_id');

  $$ControlesCalidadTableProcessedTableManager get controlesCalidadRefs {
    final manager =
        $$ControlesCalidadTableTableManager($_db, $_db.controlesCalidad).filter(
            (f) => f.entregaLecheId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_controlesCalidadRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DetallesRecepcionPlantaTable,
      List<DetalleRecepcionPlantaRow>> _detallesRecepcionPlantaRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.detallesRecepcionPlanta,
          aliasName:
              'entregas_leche__id__detalles_recepcion_planta__entrega_leche_id');

  $$DetallesRecepcionPlantaTableProcessedTableManager
      get detallesRecepcionPlantaRefs {
    final manager = $$DetallesRecepcionPlantaTableTableManager(
            $_db, $_db.detallesRecepcionPlanta)
        .filter(
            (f) => f.entregaLecheId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_detallesRecepcionPlantaRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$EntregasLecheTableFilterComposer
    extends Composer<_$AppDatabase, $EntregasLecheTable> {
  $$EntregasLecheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get codigoLoteTrazabilidad => $composableBuilder(
      column: $table.codigoLoteTrazabilidad,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get origenOrdenoId => $composableBuilder(
      column: $table.origenOrdenoId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaHoraEntrega => $composableBuilder(
      column: $table.fechaHoraEntrega,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get cantidadLitros => $composableBuilder(
      column: $table.cantidadLitros,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tipoEnvase => $composableBuilder(
      column: $table.tipoEnvase, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoOperativo => $composableBuilder(
      column: $table.estadoOperativo,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get observaciones => $composableBuilder(
      column: $table.observaciones, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, int> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  $$JornadasTableFilterComposer get jornadaId {
    final $$JornadasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.jornadaId,
        referencedTable: $db.jornadas,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JornadasTableFilterComposer(
              $db: $db,
              $table: $db.jornadas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductoresTableFilterComposer get productorId {
    final $$ProductoresTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productorId,
        referencedTable: $db.productores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductoresTableFilterComposer(
              $db: $db,
              $table: $db.productores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$RecolectoresTableFilterComposer get recolectorId {
    final $$RecolectoresTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recolectorId,
        referencedTable: $db.recolectores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RecolectoresTableFilterComposer(
              $db: $db,
              $table: $db.recolectores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> controlesCalidadRefs(
      Expression<bool> Function($$ControlesCalidadTableFilterComposer f) f) {
    final $$ControlesCalidadTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.controlesCalidad,
        getReferencedColumn: (t) => t.entregaLecheId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ControlesCalidadTableFilterComposer(
              $db: $db,
              $table: $db.controlesCalidad,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> detallesRecepcionPlantaRefs(
      Expression<bool> Function($$DetallesRecepcionPlantaTableFilterComposer f)
          f) {
    final $$DetallesRecepcionPlantaTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.detallesRecepcionPlanta,
            getReferencedColumn: (t) => t.entregaLecheId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$DetallesRecepcionPlantaTableFilterComposer(
                  $db: $db,
                  $table: $db.detallesRecepcionPlanta,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$EntregasLecheTableOrderingComposer
    extends Composer<_$AppDatabase, $EntregasLecheTable> {
  $$EntregasLecheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get codigoLoteTrazabilidad => $composableBuilder(
      column: $table.codigoLoteTrazabilidad,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get origenOrdenoId => $composableBuilder(
      column: $table.origenOrdenoId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaHoraEntrega => $composableBuilder(
      column: $table.fechaHoraEntrega,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get cantidadLitros => $composableBuilder(
      column: $table.cantidadLitros,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipoEnvase => $composableBuilder(
      column: $table.tipoEnvase, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoOperativo => $composableBuilder(
      column: $table.estadoOperativo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get observaciones => $composableBuilder(
      column: $table.observaciones,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));

  $$JornadasTableOrderingComposer get jornadaId {
    final $$JornadasTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.jornadaId,
        referencedTable: $db.jornadas,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JornadasTableOrderingComposer(
              $db: $db,
              $table: $db.jornadas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductoresTableOrderingComposer get productorId {
    final $$ProductoresTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productorId,
        referencedTable: $db.productores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductoresTableOrderingComposer(
              $db: $db,
              $table: $db.productores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$RecolectoresTableOrderingComposer get recolectorId {
    final $$RecolectoresTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recolectorId,
        referencedTable: $db.recolectores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RecolectoresTableOrderingComposer(
              $db: $db,
              $table: $db.recolectores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EntregasLecheTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntregasLecheTable> {
  $$EntregasLecheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get codigoLoteTrazabilidad => $composableBuilder(
      column: $table.codigoLoteTrazabilidad, builder: (column) => column);

  GeneratedColumn<String> get origenOrdenoId => $composableBuilder(
      column: $table.origenOrdenoId, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaHoraEntrega => $composableBuilder(
      column: $table.fechaHoraEntrega, builder: (column) => column);

  GeneratedColumn<double> get cantidadLitros => $composableBuilder(
      column: $table.cantidadLitros, builder: (column) => column);

  GeneratedColumn<String> get tipoEnvase => $composableBuilder(
      column: $table.tipoEnvase, builder: (column) => column);

  GeneratedColumn<String> get estadoOperativo => $composableBuilder(
      column: $table.estadoOperativo, builder: (column) => column);

  GeneratedColumn<String> get observaciones => $composableBuilder(
      column: $table.observaciones, builder: (column) => column);

  GeneratedColumn<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, int> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  $$JornadasTableAnnotationComposer get jornadaId {
    final $$JornadasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.jornadaId,
        referencedTable: $db.jornadas,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JornadasTableAnnotationComposer(
              $db: $db,
              $table: $db.jornadas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductoresTableAnnotationComposer get productorId {
    final $$ProductoresTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productorId,
        referencedTable: $db.productores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductoresTableAnnotationComposer(
              $db: $db,
              $table: $db.productores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$RecolectoresTableAnnotationComposer get recolectorId {
    final $$RecolectoresTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recolectorId,
        referencedTable: $db.recolectores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RecolectoresTableAnnotationComposer(
              $db: $db,
              $table: $db.recolectores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> controlesCalidadRefs<T extends Object>(
      Expression<T> Function($$ControlesCalidadTableAnnotationComposer a) f) {
    final $$ControlesCalidadTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.controlesCalidad,
        getReferencedColumn: (t) => t.entregaLecheId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ControlesCalidadTableAnnotationComposer(
              $db: $db,
              $table: $db.controlesCalidad,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> detallesRecepcionPlantaRefs<T extends Object>(
      Expression<T> Function($$DetallesRecepcionPlantaTableAnnotationComposer a)
          f) {
    final $$DetallesRecepcionPlantaTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.detallesRecepcionPlanta,
            getReferencedColumn: (t) => t.entregaLecheId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$DetallesRecepcionPlantaTableAnnotationComposer(
                  $db: $db,
                  $table: $db.detallesRecepcionPlanta,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$EntregasLecheTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EntregasLecheTable,
    EntregaLecheRow,
    $$EntregasLecheTableFilterComposer,
    $$EntregasLecheTableOrderingComposer,
    $$EntregasLecheTableAnnotationComposer,
    $$EntregasLecheTableCreateCompanionBuilder,
    $$EntregasLecheTableUpdateCompanionBuilder,
    (EntregaLecheRow, $$EntregasLecheTableReferences),
    EntregaLecheRow,
    PrefetchHooks Function(
        {bool jornadaId,
        bool productorId,
        bool recolectorId,
        bool controlesCalidadRefs,
        bool detallesRecepcionPlantaRefs})> {
  $$EntregasLecheTableTableManager(_$AppDatabase db, $EntregasLecheTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntregasLecheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntregasLecheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntregasLecheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> jornadaId = const Value.absent(),
            Value<String> productorId = const Value.absent(),
            Value<String> recolectorId = const Value.absent(),
            Value<String> codigoLoteTrazabilidad = const Value.absent(),
            Value<String?> origenOrdenoId = const Value.absent(),
            Value<DateTime> fechaHoraEntrega = const Value.absent(),
            Value<double> cantidadLitros = const Value.absent(),
            Value<String> tipoEnvase = const Value.absent(),
            Value<String> estadoOperativo = const Value.absent(),
            Value<String> observaciones = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<String?> remoteId = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EntregasLecheCompanion(
            id: id,
            jornadaId: jornadaId,
            productorId: productorId,
            recolectorId: recolectorId,
            codigoLoteTrazabilidad: codigoLoteTrazabilidad,
            origenOrdenoId: origenOrdenoId,
            fechaHoraEntrega: fechaHoraEntrega,
            cantidadLitros: cantidadLitros,
            tipoEnvase: tipoEnvase,
            estadoOperativo: estadoOperativo,
            observaciones: observaciones,
            estadoSync: estadoSync,
            remoteId: remoteId,
            syncStatus: syncStatus,
            updatedAtMs: updatedAtMs,
            isDeleted: isDeleted,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String jornadaId,
            required String productorId,
            required String recolectorId,
            required String codigoLoteTrazabilidad,
            Value<String?> origenOrdenoId = const Value.absent(),
            required DateTime fechaHoraEntrega,
            required double cantidadLitros,
            required String tipoEnvase,
            Value<String> estadoOperativo = const Value.absent(),
            Value<String> observaciones = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<String?> remoteId = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EntregasLecheCompanion.insert(
            id: id,
            jornadaId: jornadaId,
            productorId: productorId,
            recolectorId: recolectorId,
            codigoLoteTrazabilidad: codigoLoteTrazabilidad,
            origenOrdenoId: origenOrdenoId,
            fechaHoraEntrega: fechaHoraEntrega,
            cantidadLitros: cantidadLitros,
            tipoEnvase: tipoEnvase,
            estadoOperativo: estadoOperativo,
            observaciones: observaciones,
            estadoSync: estadoSync,
            remoteId: remoteId,
            syncStatus: syncStatus,
            updatedAtMs: updatedAtMs,
            isDeleted: isDeleted,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$EntregasLecheTable, EntregaLecheRow>(table),
                    $$EntregasLecheTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {jornadaId = false,
              productorId = false,
              recolectorId = false,
              controlesCalidadRefs = false,
              detallesRecepcionPlantaRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (controlesCalidadRefs) db.controlesCalidad,
                if (detallesRecepcionPlantaRefs) db.detallesRecepcionPlanta
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (jornadaId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.jornadaId,
                    referencedTable:
                        $$EntregasLecheTableReferences._jornadaIdTable(db),
                    referencedColumn:
                        $$EntregasLecheTableReferences._jornadaIdTable(db).id,
                  ) as T;
                }
                if (productorId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productorId,
                    referencedTable:
                        $$EntregasLecheTableReferences._productorIdTable(db),
                    referencedColumn:
                        $$EntregasLecheTableReferences._productorIdTable(db).id,
                  ) as T;
                }
                if (recolectorId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.recolectorId,
                    referencedTable:
                        $$EntregasLecheTableReferences._recolectorIdTable(db),
                    referencedColumn: $$EntregasLecheTableReferences
                        ._recolectorIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (controlesCalidadRefs)
                    await $_getPrefetchedDataByColumns<
                            EntregaLecheRow,
                            $EntregasLecheTable,
                            ControlCalidadRow,
                            $ControlesCalidadTable>(
                        currentTable: table,
                        referencedTable: $$EntregasLecheTableReferences
                            ._controlesCalidadRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$EntregasLecheTableReferences(db, table, p0)
                                .controlesCalidadRefs,
                        currentColumn: 'id',
                        referencedColumn: 'entrega_leche_id',
                        typedResults: items),
                  if (detallesRecepcionPlantaRefs)
                    await $_getPrefetchedDataByColumns<
                            EntregaLecheRow,
                            $EntregasLecheTable,
                            DetalleRecepcionPlantaRow,
                            $DetallesRecepcionPlantaTable>(
                        currentTable: table,
                        referencedTable: $$EntregasLecheTableReferences
                            ._detallesRecepcionPlantaRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$EntregasLecheTableReferences(db, table, p0)
                                .detallesRecepcionPlantaRefs,
                        currentColumn: 'id',
                        referencedColumn: 'entrega_leche_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$EntregasLecheTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EntregasLecheTable,
    EntregaLecheRow,
    $$EntregasLecheTableFilterComposer,
    $$EntregasLecheTableOrderingComposer,
    $$EntregasLecheTableAnnotationComposer,
    $$EntregasLecheTableCreateCompanionBuilder,
    $$EntregasLecheTableUpdateCompanionBuilder,
    (EntregaLecheRow, $$EntregasLecheTableReferences),
    EntregaLecheRow,
    PrefetchHooks Function(
        {bool jornadaId,
        bool productorId,
        bool recolectorId,
        bool controlesCalidadRefs,
        bool detallesRecepcionPlantaRefs})>;
typedef $$EntregasDeclaradasTableCreateCompanionBuilder
    = EntregasDeclaradasCompanion Function({
  required String id,
  required String productorId,
  Value<String?> compradorNombre,
  Value<String?> origenOrdenoId,
  required DateTime fechaHoraUtc,
  required double litros,
  Value<double?> precioPactadoBs,
  Value<String> estado,
  Value<String> observaciones,
  Value<String?> remoteId,
  Value<SyncStatus> syncStatus,
  Value<int> updatedAtMs,
  Value<bool> isDeleted,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});
typedef $$EntregasDeclaradasTableUpdateCompanionBuilder
    = EntregasDeclaradasCompanion Function({
  Value<String> id,
  Value<String> productorId,
  Value<String?> compradorNombre,
  Value<String?> origenOrdenoId,
  Value<DateTime> fechaHoraUtc,
  Value<double> litros,
  Value<double?> precioPactadoBs,
  Value<String> estado,
  Value<String> observaciones,
  Value<String?> remoteId,
  Value<SyncStatus> syncStatus,
  Value<int> updatedAtMs,
  Value<bool> isDeleted,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});

final class $$EntregasDeclaradasTableReferences extends BaseReferences<
    _$AppDatabase, $EntregasDeclaradasTable, EntregaDeclaradaRow> {
  $$EntregasDeclaradasTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ProductoresTable _productorIdTable(_$AppDatabase db) => db.productores
      .createAlias('entregas_declaradas__productor_id__productores__id');

  $$ProductoresTableProcessedTableManager get productorId {
    final $_column = $_itemColumn<String>('productor_id')!;

    final manager = $$ProductoresTableTableManager($_db, $_db.productores)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$EntregasDeclaradasTableFilterComposer
    extends Composer<_$AppDatabase, $EntregasDeclaradasTable> {
  $$EntregasDeclaradasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get compradorNombre => $composableBuilder(
      column: $table.compradorNombre,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get origenOrdenoId => $composableBuilder(
      column: $table.origenOrdenoId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaHoraUtc => $composableBuilder(
      column: $table.fechaHoraUtc, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get litros => $composableBuilder(
      column: $table.litros, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get precioPactadoBs => $composableBuilder(
      column: $table.precioPactadoBs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estado => $composableBuilder(
      column: $table.estado, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get observaciones => $composableBuilder(
      column: $table.observaciones, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, int> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  $$ProductoresTableFilterComposer get productorId {
    final $$ProductoresTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productorId,
        referencedTable: $db.productores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductoresTableFilterComposer(
              $db: $db,
              $table: $db.productores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EntregasDeclaradasTableOrderingComposer
    extends Composer<_$AppDatabase, $EntregasDeclaradasTable> {
  $$EntregasDeclaradasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get compradorNombre => $composableBuilder(
      column: $table.compradorNombre,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get origenOrdenoId => $composableBuilder(
      column: $table.origenOrdenoId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaHoraUtc => $composableBuilder(
      column: $table.fechaHoraUtc,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get litros => $composableBuilder(
      column: $table.litros, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get precioPactadoBs => $composableBuilder(
      column: $table.precioPactadoBs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estado => $composableBuilder(
      column: $table.estado, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get observaciones => $composableBuilder(
      column: $table.observaciones,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));

  $$ProductoresTableOrderingComposer get productorId {
    final $$ProductoresTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productorId,
        referencedTable: $db.productores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductoresTableOrderingComposer(
              $db: $db,
              $table: $db.productores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EntregasDeclaradasTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntregasDeclaradasTable> {
  $$EntregasDeclaradasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get compradorNombre => $composableBuilder(
      column: $table.compradorNombre, builder: (column) => column);

  GeneratedColumn<String> get origenOrdenoId => $composableBuilder(
      column: $table.origenOrdenoId, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaHoraUtc => $composableBuilder(
      column: $table.fechaHoraUtc, builder: (column) => column);

  GeneratedColumn<double> get litros =>
      $composableBuilder(column: $table.litros, builder: (column) => column);

  GeneratedColumn<double> get precioPactadoBs => $composableBuilder(
      column: $table.precioPactadoBs, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get observaciones => $composableBuilder(
      column: $table.observaciones, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, int> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  $$ProductoresTableAnnotationComposer get productorId {
    final $$ProductoresTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productorId,
        referencedTable: $db.productores,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductoresTableAnnotationComposer(
              $db: $db,
              $table: $db.productores,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EntregasDeclaradasTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EntregasDeclaradasTable,
    EntregaDeclaradaRow,
    $$EntregasDeclaradasTableFilterComposer,
    $$EntregasDeclaradasTableOrderingComposer,
    $$EntregasDeclaradasTableAnnotationComposer,
    $$EntregasDeclaradasTableCreateCompanionBuilder,
    $$EntregasDeclaradasTableUpdateCompanionBuilder,
    (EntregaDeclaradaRow, $$EntregasDeclaradasTableReferences),
    EntregaDeclaradaRow,
    PrefetchHooks Function({bool productorId})> {
  $$EntregasDeclaradasTableTableManager(
      _$AppDatabase db, $EntregasDeclaradasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntregasDeclaradasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntregasDeclaradasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntregasDeclaradasTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> productorId = const Value.absent(),
            Value<String?> compradorNombre = const Value.absent(),
            Value<String?> origenOrdenoId = const Value.absent(),
            Value<DateTime> fechaHoraUtc = const Value.absent(),
            Value<double> litros = const Value.absent(),
            Value<double?> precioPactadoBs = const Value.absent(),
            Value<String> estado = const Value.absent(),
            Value<String> observaciones = const Value.absent(),
            Value<String?> remoteId = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EntregasDeclaradasCompanion(
            id: id,
            productorId: productorId,
            compradorNombre: compradorNombre,
            origenOrdenoId: origenOrdenoId,
            fechaHoraUtc: fechaHoraUtc,
            litros: litros,
            precioPactadoBs: precioPactadoBs,
            estado: estado,
            observaciones: observaciones,
            remoteId: remoteId,
            syncStatus: syncStatus,
            updatedAtMs: updatedAtMs,
            isDeleted: isDeleted,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String productorId,
            Value<String?> compradorNombre = const Value.absent(),
            Value<String?> origenOrdenoId = const Value.absent(),
            required DateTime fechaHoraUtc,
            required double litros,
            Value<double?> precioPactadoBs = const Value.absent(),
            Value<String> estado = const Value.absent(),
            Value<String> observaciones = const Value.absent(),
            Value<String?> remoteId = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EntregasDeclaradasCompanion.insert(
            id: id,
            productorId: productorId,
            compradorNombre: compradorNombre,
            origenOrdenoId: origenOrdenoId,
            fechaHoraUtc: fechaHoraUtc,
            litros: litros,
            precioPactadoBs: precioPactadoBs,
            estado: estado,
            observaciones: observaciones,
            remoteId: remoteId,
            syncStatus: syncStatus,
            updatedAtMs: updatedAtMs,
            isDeleted: isDeleted,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$EntregasDeclaradasTable, EntregaDeclaradaRow>(
                        table),
                    $$EntregasDeclaradasTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({productorId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (productorId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productorId,
                    referencedTable: $$EntregasDeclaradasTableReferences
                        ._productorIdTable(db),
                    referencedColumn: $$EntregasDeclaradasTableReferences
                        ._productorIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$EntregasDeclaradasTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EntregasDeclaradasTable,
    EntregaDeclaradaRow,
    $$EntregasDeclaradasTableFilterComposer,
    $$EntregasDeclaradasTableOrderingComposer,
    $$EntregasDeclaradasTableAnnotationComposer,
    $$EntregasDeclaradasTableCreateCompanionBuilder,
    $$EntregasDeclaradasTableUpdateCompanionBuilder,
    (EntregaDeclaradaRow, $$EntregasDeclaradasTableReferences),
    EntregaDeclaradaRow,
    PrefetchHooks Function({bool productorId})>;
typedef $$ControlesCalidadTableCreateCompanionBuilder
    = ControlesCalidadCompanion Function({
  required String id,
  required String entregaLecheId,
  required double temperaturaCelsius,
  required bool pruebaAlcoholAprobada,
  required double densidad,
  Value<String?> motivoRechazo,
  Value<String> observaciones,
  required DateTime fechaEvaluacion,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});
typedef $$ControlesCalidadTableUpdateCompanionBuilder
    = ControlesCalidadCompanion Function({
  Value<String> id,
  Value<String> entregaLecheId,
  Value<double> temperaturaCelsius,
  Value<bool> pruebaAlcoholAprobada,
  Value<double> densidad,
  Value<String?> motivoRechazo,
  Value<String> observaciones,
  Value<DateTime> fechaEvaluacion,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});

final class $$ControlesCalidadTableReferences extends BaseReferences<
    _$AppDatabase, $ControlesCalidadTable, ControlCalidadRow> {
  $$ControlesCalidadTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $EntregasLecheTable _entregaLecheIdTable(_$AppDatabase db) => db
      .entregasLeche
      .createAlias('controles_calidad__entrega_leche_id__entregas_leche__id');

  $$EntregasLecheTableProcessedTableManager get entregaLecheId {
    final $_column = $_itemColumn<String>('entrega_leche_id')!;

    final manager = $$EntregasLecheTableTableManager($_db, $_db.entregasLeche)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entregaLecheIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ControlesCalidadTableFilterComposer
    extends Composer<_$AppDatabase, $ControlesCalidadTable> {
  $$ControlesCalidadTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get temperaturaCelsius => $composableBuilder(
      column: $table.temperaturaCelsius,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pruebaAlcoholAprobada => $composableBuilder(
      column: $table.pruebaAlcoholAprobada,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get densidad => $composableBuilder(
      column: $table.densidad, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get motivoRechazo => $composableBuilder(
      column: $table.motivoRechazo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get observaciones => $composableBuilder(
      column: $table.observaciones, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaEvaluacion => $composableBuilder(
      column: $table.fechaEvaluacion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  $$EntregasLecheTableFilterComposer get entregaLecheId {
    final $$EntregasLecheTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entregaLecheId,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableFilterComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ControlesCalidadTableOrderingComposer
    extends Composer<_$AppDatabase, $ControlesCalidadTable> {
  $$ControlesCalidadTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get temperaturaCelsius => $composableBuilder(
      column: $table.temperaturaCelsius,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pruebaAlcoholAprobada => $composableBuilder(
      column: $table.pruebaAlcoholAprobada,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get densidad => $composableBuilder(
      column: $table.densidad, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get motivoRechazo => $composableBuilder(
      column: $table.motivoRechazo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get observaciones => $composableBuilder(
      column: $table.observaciones,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaEvaluacion => $composableBuilder(
      column: $table.fechaEvaluacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));

  $$EntregasLecheTableOrderingComposer get entregaLecheId {
    final $$EntregasLecheTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entregaLecheId,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableOrderingComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ControlesCalidadTableAnnotationComposer
    extends Composer<_$AppDatabase, $ControlesCalidadTable> {
  $$ControlesCalidadTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get temperaturaCelsius => $composableBuilder(
      column: $table.temperaturaCelsius, builder: (column) => column);

  GeneratedColumn<bool> get pruebaAlcoholAprobada => $composableBuilder(
      column: $table.pruebaAlcoholAprobada, builder: (column) => column);

  GeneratedColumn<double> get densidad =>
      $composableBuilder(column: $table.densidad, builder: (column) => column);

  GeneratedColumn<String> get motivoRechazo => $composableBuilder(
      column: $table.motivoRechazo, builder: (column) => column);

  GeneratedColumn<String> get observaciones => $composableBuilder(
      column: $table.observaciones, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaEvaluacion => $composableBuilder(
      column: $table.fechaEvaluacion, builder: (column) => column);

  GeneratedColumn<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  $$EntregasLecheTableAnnotationComposer get entregaLecheId {
    final $$EntregasLecheTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entregaLecheId,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableAnnotationComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ControlesCalidadTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ControlesCalidadTable,
    ControlCalidadRow,
    $$ControlesCalidadTableFilterComposer,
    $$ControlesCalidadTableOrderingComposer,
    $$ControlesCalidadTableAnnotationComposer,
    $$ControlesCalidadTableCreateCompanionBuilder,
    $$ControlesCalidadTableUpdateCompanionBuilder,
    (ControlCalidadRow, $$ControlesCalidadTableReferences),
    ControlCalidadRow,
    PrefetchHooks Function({bool entregaLecheId})> {
  $$ControlesCalidadTableTableManager(
      _$AppDatabase db, $ControlesCalidadTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ControlesCalidadTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ControlesCalidadTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ControlesCalidadTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> entregaLecheId = const Value.absent(),
            Value<double> temperaturaCelsius = const Value.absent(),
            Value<bool> pruebaAlcoholAprobada = const Value.absent(),
            Value<double> densidad = const Value.absent(),
            Value<String?> motivoRechazo = const Value.absent(),
            Value<String> observaciones = const Value.absent(),
            Value<DateTime> fechaEvaluacion = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ControlesCalidadCompanion(
            id: id,
            entregaLecheId: entregaLecheId,
            temperaturaCelsius: temperaturaCelsius,
            pruebaAlcoholAprobada: pruebaAlcoholAprobada,
            densidad: densidad,
            motivoRechazo: motivoRechazo,
            observaciones: observaciones,
            fechaEvaluacion: fechaEvaluacion,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String entregaLecheId,
            required double temperaturaCelsius,
            required bool pruebaAlcoholAprobada,
            required double densidad,
            Value<String?> motivoRechazo = const Value.absent(),
            Value<String> observaciones = const Value.absent(),
            required DateTime fechaEvaluacion,
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ControlesCalidadCompanion.insert(
            id: id,
            entregaLecheId: entregaLecheId,
            temperaturaCelsius: temperaturaCelsius,
            pruebaAlcoholAprobada: pruebaAlcoholAprobada,
            densidad: densidad,
            motivoRechazo: motivoRechazo,
            observaciones: observaciones,
            fechaEvaluacion: fechaEvaluacion,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ControlesCalidadTable, ControlCalidadRow>(
                        table),
                    $$ControlesCalidadTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({entregaLecheId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (entregaLecheId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.entregaLecheId,
                    referencedTable: $$ControlesCalidadTableReferences
                        ._entregaLecheIdTable(db),
                    referencedColumn: $$ControlesCalidadTableReferences
                        ._entregaLecheIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ControlesCalidadTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ControlesCalidadTable,
    ControlCalidadRow,
    $$ControlesCalidadTableFilterComposer,
    $$ControlesCalidadTableOrderingComposer,
    $$ControlesCalidadTableAnnotationComposer,
    $$ControlesCalidadTableCreateCompanionBuilder,
    $$ControlesCalidadTableUpdateCompanionBuilder,
    (ControlCalidadRow, $$ControlesCalidadTableReferences),
    ControlCalidadRow,
    PrefetchHooks Function({bool entregaLecheId})>;
typedef $$DetallesRecepcionPlantaTableCreateCompanionBuilder
    = DetallesRecepcionPlantaCompanion Function({
  required String id,
  required String entregaLecheId,
  required String centroAcopioId,
  required DateTime fechaRecepcion,
  required double litrosConfirmados,
  required double temperaturaRecepcionC,
  required String numeroTanqueDestino,
  Value<String> estadoRecepcion,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});
typedef $$DetallesRecepcionPlantaTableUpdateCompanionBuilder
    = DetallesRecepcionPlantaCompanion Function({
  Value<String> id,
  Value<String> entregaLecheId,
  Value<String> centroAcopioId,
  Value<DateTime> fechaRecepcion,
  Value<double> litrosConfirmados,
  Value<double> temperaturaRecepcionC,
  Value<String> numeroTanqueDestino,
  Value<String> estadoRecepcion,
  Value<String> estadoSync,
  Value<DateTime> fechaCreacion,
  Value<DateTime> fechaActualizacion,
  Value<int> rowid,
});

final class $$DetallesRecepcionPlantaTableReferences extends BaseReferences<
    _$AppDatabase, $DetallesRecepcionPlantaTable, DetalleRecepcionPlantaRow> {
  $$DetallesRecepcionPlantaTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $EntregasLecheTable _entregaLecheIdTable(_$AppDatabase db) =>
      db.entregasLeche.createAlias(
          'detalles_recepcion_planta__entrega_leche_id__entregas_leche__id');

  $$EntregasLecheTableProcessedTableManager get entregaLecheId {
    final $_column = $_itemColumn<String>('entrega_leche_id')!;

    final manager = $$EntregasLecheTableTableManager($_db, $_db.entregasLeche)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entregaLecheIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CentrosAcopioTable _centroAcopioIdTable(_$AppDatabase db) =>
      db.centrosAcopio.createAlias(
          'detalles_recepcion_planta__centro_acopio_id__centros_acopio__id');

  $$CentrosAcopioTableProcessedTableManager get centroAcopioId {
    final $_column = $_itemColumn<String>('centro_acopio_id')!;

    final manager = $$CentrosAcopioTableTableManager($_db, $_db.centrosAcopio)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_centroAcopioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DetallesRecepcionPlantaTableFilterComposer
    extends Composer<_$AppDatabase, $DetallesRecepcionPlantaTable> {
  $$DetallesRecepcionPlantaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaRecepcion => $composableBuilder(
      column: $table.fechaRecepcion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get litrosConfirmados => $composableBuilder(
      column: $table.litrosConfirmados,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get temperaturaRecepcionC => $composableBuilder(
      column: $table.temperaturaRecepcionC,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get numeroTanqueDestino => $composableBuilder(
      column: $table.numeroTanqueDestino,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoRecepcion => $composableBuilder(
      column: $table.estadoRecepcion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  $$EntregasLecheTableFilterComposer get entregaLecheId {
    final $$EntregasLecheTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entregaLecheId,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableFilterComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CentrosAcopioTableFilterComposer get centroAcopioId {
    final $$CentrosAcopioTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.centroAcopioId,
        referencedTable: $db.centrosAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CentrosAcopioTableFilterComposer(
              $db: $db,
              $table: $db.centrosAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DetallesRecepcionPlantaTableOrderingComposer
    extends Composer<_$AppDatabase, $DetallesRecepcionPlantaTable> {
  $$DetallesRecepcionPlantaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaRecepcion => $composableBuilder(
      column: $table.fechaRecepcion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get litrosConfirmados => $composableBuilder(
      column: $table.litrosConfirmados,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get temperaturaRecepcionC => $composableBuilder(
      column: $table.temperaturaRecepcionC,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get numeroTanqueDestino => $composableBuilder(
      column: $table.numeroTanqueDestino,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoRecepcion => $composableBuilder(
      column: $table.estadoRecepcion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));

  $$EntregasLecheTableOrderingComposer get entregaLecheId {
    final $$EntregasLecheTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entregaLecheId,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableOrderingComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CentrosAcopioTableOrderingComposer get centroAcopioId {
    final $$CentrosAcopioTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.centroAcopioId,
        referencedTable: $db.centrosAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CentrosAcopioTableOrderingComposer(
              $db: $db,
              $table: $db.centrosAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DetallesRecepcionPlantaTableAnnotationComposer
    extends Composer<_$AppDatabase, $DetallesRecepcionPlantaTable> {
  $$DetallesRecepcionPlantaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaRecepcion => $composableBuilder(
      column: $table.fechaRecepcion, builder: (column) => column);

  GeneratedColumn<double> get litrosConfirmados => $composableBuilder(
      column: $table.litrosConfirmados, builder: (column) => column);

  GeneratedColumn<double> get temperaturaRecepcionC => $composableBuilder(
      column: $table.temperaturaRecepcionC, builder: (column) => column);

  GeneratedColumn<String> get numeroTanqueDestino => $composableBuilder(
      column: $table.numeroTanqueDestino, builder: (column) => column);

  GeneratedColumn<String> get estadoRecepcion => $composableBuilder(
      column: $table.estadoRecepcion, builder: (column) => column);

  GeneratedColumn<String> get estadoSync => $composableBuilder(
      column: $table.estadoSync, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  $$EntregasLecheTableAnnotationComposer get entregaLecheId {
    final $$EntregasLecheTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entregaLecheId,
        referencedTable: $db.entregasLeche,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntregasLecheTableAnnotationComposer(
              $db: $db,
              $table: $db.entregasLeche,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CentrosAcopioTableAnnotationComposer get centroAcopioId {
    final $$CentrosAcopioTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.centroAcopioId,
        referencedTable: $db.centrosAcopio,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CentrosAcopioTableAnnotationComposer(
              $db: $db,
              $table: $db.centrosAcopio,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DetallesRecepcionPlantaTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DetallesRecepcionPlantaTable,
    DetalleRecepcionPlantaRow,
    $$DetallesRecepcionPlantaTableFilterComposer,
    $$DetallesRecepcionPlantaTableOrderingComposer,
    $$DetallesRecepcionPlantaTableAnnotationComposer,
    $$DetallesRecepcionPlantaTableCreateCompanionBuilder,
    $$DetallesRecepcionPlantaTableUpdateCompanionBuilder,
    (DetalleRecepcionPlantaRow, $$DetallesRecepcionPlantaTableReferences),
    DetalleRecepcionPlantaRow,
    PrefetchHooks Function({bool entregaLecheId, bool centroAcopioId})> {
  $$DetallesRecepcionPlantaTableTableManager(
      _$AppDatabase db, $DetallesRecepcionPlantaTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DetallesRecepcionPlantaTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$DetallesRecepcionPlantaTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DetallesRecepcionPlantaTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> entregaLecheId = const Value.absent(),
            Value<String> centroAcopioId = const Value.absent(),
            Value<DateTime> fechaRecepcion = const Value.absent(),
            Value<double> litrosConfirmados = const Value.absent(),
            Value<double> temperaturaRecepcionC = const Value.absent(),
            Value<String> numeroTanqueDestino = const Value.absent(),
            Value<String> estadoRecepcion = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DetallesRecepcionPlantaCompanion(
            id: id,
            entregaLecheId: entregaLecheId,
            centroAcopioId: centroAcopioId,
            fechaRecepcion: fechaRecepcion,
            litrosConfirmados: litrosConfirmados,
            temperaturaRecepcionC: temperaturaRecepcionC,
            numeroTanqueDestino: numeroTanqueDestino,
            estadoRecepcion: estadoRecepcion,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String entregaLecheId,
            required String centroAcopioId,
            required DateTime fechaRecepcion,
            required double litrosConfirmados,
            required double temperaturaRecepcionC,
            required String numeroTanqueDestino,
            Value<String> estadoRecepcion = const Value.absent(),
            Value<String> estadoSync = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DetallesRecepcionPlantaCompanion.insert(
            id: id,
            entregaLecheId: entregaLecheId,
            centroAcopioId: centroAcopioId,
            fechaRecepcion: fechaRecepcion,
            litrosConfirmados: litrosConfirmados,
            temperaturaRecepcionC: temperaturaRecepcionC,
            numeroTanqueDestino: numeroTanqueDestino,
            estadoRecepcion: estadoRecepcion,
            estadoSync: estadoSync,
            fechaCreacion: fechaCreacion,
            fechaActualizacion: fechaActualizacion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DetallesRecepcionPlantaTable,
                        DetalleRecepcionPlantaRow>(table),
                    $$DetallesRecepcionPlantaTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {entregaLecheId = false, centroAcopioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (entregaLecheId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.entregaLecheId,
                    referencedTable: $$DetallesRecepcionPlantaTableReferences
                        ._entregaLecheIdTable(db),
                    referencedColumn: $$DetallesRecepcionPlantaTableReferences
                        ._entregaLecheIdTable(db)
                        .id,
                  ) as T;
                }
                if (centroAcopioId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.centroAcopioId,
                    referencedTable: $$DetallesRecepcionPlantaTableReferences
                        ._centroAcopioIdTable(db),
                    referencedColumn: $$DetallesRecepcionPlantaTableReferences
                        ._centroAcopioIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$DetallesRecepcionPlantaTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $DetallesRecepcionPlantaTable,
        DetalleRecepcionPlantaRow,
        $$DetallesRecepcionPlantaTableFilterComposer,
        $$DetallesRecepcionPlantaTableOrderingComposer,
        $$DetallesRecepcionPlantaTableAnnotationComposer,
        $$DetallesRecepcionPlantaTableCreateCompanionBuilder,
        $$DetallesRecepcionPlantaTableUpdateCompanionBuilder,
        (DetalleRecepcionPlantaRow, $$DetallesRecepcionPlantaTableReferences),
        DetalleRecepcionPlantaRow,
        PrefetchHooks Function({bool entregaLecheId, bool centroAcopioId})>;
typedef $$TarjetasVerificacionCalidadTableCreateCompanionBuilder
    = TarjetasVerificacionCalidadCompanion Function({
  required String id,
  required String categoria,
  required String pregunta,
  required String pista,
  required String respuestaOficial,
  required String explicacionCampo,
  Value<String> fuente,
  Value<bool> esEjemploDemostracion,
  Value<int> nivelDominio,
  Value<int> vecesRepasada,
  Value<int> vecesOlvidada,
  Value<DateTime?> ultimoRepasoUtc,
  Value<int> rowid,
});
typedef $$TarjetasVerificacionCalidadTableUpdateCompanionBuilder
    = TarjetasVerificacionCalidadCompanion Function({
  Value<String> id,
  Value<String> categoria,
  Value<String> pregunta,
  Value<String> pista,
  Value<String> respuestaOficial,
  Value<String> explicacionCampo,
  Value<String> fuente,
  Value<bool> esEjemploDemostracion,
  Value<int> nivelDominio,
  Value<int> vecesRepasada,
  Value<int> vecesOlvidada,
  Value<DateTime?> ultimoRepasoUtc,
  Value<int> rowid,
});

final class $$TarjetasVerificacionCalidadTableReferences extends BaseReferences<
    _$AppDatabase, $TarjetasVerificacionCalidadTable, TarjetaVerificacionRow> {
  $$TarjetasVerificacionCalidadTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HistorialVerificacionCalidadTable,
      List<HistorialVerificacionRow>> _historialVerificacionCalidadRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.historialVerificacionCalidad,
          aliasName:
              'tarjetas_verificacion_calidad__id__historial_verificacion_calidad__tarjeta_id');

  $$HistorialVerificacionCalidadTableProcessedTableManager
      get historialVerificacionCalidadRefs {
    final manager = $$HistorialVerificacionCalidadTableTableManager(
            $_db, $_db.historialVerificacionCalidad)
        .filter((f) => f.tarjetaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult
        .readTableOrNull(_historialVerificacionCalidadRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$TarjetasVerificacionCalidadTableFilterComposer
    extends Composer<_$AppDatabase, $TarjetasVerificacionCalidadTable> {
  $$TarjetasVerificacionCalidadTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoria => $composableBuilder(
      column: $table.categoria, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pregunta => $composableBuilder(
      column: $table.pregunta, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pista => $composableBuilder(
      column: $table.pista, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get respuestaOficial => $composableBuilder(
      column: $table.respuestaOficial,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get explicacionCampo => $composableBuilder(
      column: $table.explicacionCampo,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fuente => $composableBuilder(
      column: $table.fuente, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get esEjemploDemostracion => $composableBuilder(
      column: $table.esEjemploDemostracion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get nivelDominio => $composableBuilder(
      column: $table.nivelDominio, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get vecesRepasada => $composableBuilder(
      column: $table.vecesRepasada, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get vecesOlvidada => $composableBuilder(
      column: $table.vecesOlvidada, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get ultimoRepasoUtc => $composableBuilder(
      column: $table.ultimoRepasoUtc,
      builder: (column) => ColumnFilters(column));

  Expression<bool> historialVerificacionCalidadRefs(
      Expression<bool> Function(
              $$HistorialVerificacionCalidadTableFilterComposer f)
          f) {
    final $$HistorialVerificacionCalidadTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.historialVerificacionCalidad,
            getReferencedColumn: (t) => t.tarjetaId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$HistorialVerificacionCalidadTableFilterComposer(
                  $db: $db,
                  $table: $db.historialVerificacionCalidad,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$TarjetasVerificacionCalidadTableOrderingComposer
    extends Composer<_$AppDatabase, $TarjetasVerificacionCalidadTable> {
  $$TarjetasVerificacionCalidadTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoria => $composableBuilder(
      column: $table.categoria, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pregunta => $composableBuilder(
      column: $table.pregunta, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pista => $composableBuilder(
      column: $table.pista, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get respuestaOficial => $composableBuilder(
      column: $table.respuestaOficial,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get explicacionCampo => $composableBuilder(
      column: $table.explicacionCampo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fuente => $composableBuilder(
      column: $table.fuente, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get esEjemploDemostracion => $composableBuilder(
      column: $table.esEjemploDemostracion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get nivelDominio => $composableBuilder(
      column: $table.nivelDominio,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get vecesRepasada => $composableBuilder(
      column: $table.vecesRepasada,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get vecesOlvidada => $composableBuilder(
      column: $table.vecesOlvidada,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get ultimoRepasoUtc => $composableBuilder(
      column: $table.ultimoRepasoUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$TarjetasVerificacionCalidadTableAnnotationComposer
    extends Composer<_$AppDatabase, $TarjetasVerificacionCalidadTable> {
  $$TarjetasVerificacionCalidadTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<String> get pregunta =>
      $composableBuilder(column: $table.pregunta, builder: (column) => column);

  GeneratedColumn<String> get pista =>
      $composableBuilder(column: $table.pista, builder: (column) => column);

  GeneratedColumn<String> get respuestaOficial => $composableBuilder(
      column: $table.respuestaOficial, builder: (column) => column);

  GeneratedColumn<String> get explicacionCampo => $composableBuilder(
      column: $table.explicacionCampo, builder: (column) => column);

  GeneratedColumn<String> get fuente =>
      $composableBuilder(column: $table.fuente, builder: (column) => column);

  GeneratedColumn<bool> get esEjemploDemostracion => $composableBuilder(
      column: $table.esEjemploDemostracion, builder: (column) => column);

  GeneratedColumn<int> get nivelDominio => $composableBuilder(
      column: $table.nivelDominio, builder: (column) => column);

  GeneratedColumn<int> get vecesRepasada => $composableBuilder(
      column: $table.vecesRepasada, builder: (column) => column);

  GeneratedColumn<int> get vecesOlvidada => $composableBuilder(
      column: $table.vecesOlvidada, builder: (column) => column);

  GeneratedColumn<DateTime> get ultimoRepasoUtc => $composableBuilder(
      column: $table.ultimoRepasoUtc, builder: (column) => column);

  Expression<T> historialVerificacionCalidadRefs<T extends Object>(
      Expression<T> Function(
              $$HistorialVerificacionCalidadTableAnnotationComposer a)
          f) {
    final $$HistorialVerificacionCalidadTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.historialVerificacionCalidad,
            getReferencedColumn: (t) => t.tarjetaId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$HistorialVerificacionCalidadTableAnnotationComposer(
                  $db: $db,
                  $table: $db.historialVerificacionCalidad,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$TarjetasVerificacionCalidadTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TarjetasVerificacionCalidadTable,
    TarjetaVerificacionRow,
    $$TarjetasVerificacionCalidadTableFilterComposer,
    $$TarjetasVerificacionCalidadTableOrderingComposer,
    $$TarjetasVerificacionCalidadTableAnnotationComposer,
    $$TarjetasVerificacionCalidadTableCreateCompanionBuilder,
    $$TarjetasVerificacionCalidadTableUpdateCompanionBuilder,
    (TarjetaVerificacionRow, $$TarjetasVerificacionCalidadTableReferences),
    TarjetaVerificacionRow,
    PrefetchHooks Function({bool historialVerificacionCalidadRefs})> {
  $$TarjetasVerificacionCalidadTableTableManager(
      _$AppDatabase db, $TarjetasVerificacionCalidadTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TarjetasVerificacionCalidadTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$TarjetasVerificacionCalidadTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TarjetasVerificacionCalidadTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> categoria = const Value.absent(),
            Value<String> pregunta = const Value.absent(),
            Value<String> pista = const Value.absent(),
            Value<String> respuestaOficial = const Value.absent(),
            Value<String> explicacionCampo = const Value.absent(),
            Value<String> fuente = const Value.absent(),
            Value<bool> esEjemploDemostracion = const Value.absent(),
            Value<int> nivelDominio = const Value.absent(),
            Value<int> vecesRepasada = const Value.absent(),
            Value<int> vecesOlvidada = const Value.absent(),
            Value<DateTime?> ultimoRepasoUtc = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TarjetasVerificacionCalidadCompanion(
            id: id,
            categoria: categoria,
            pregunta: pregunta,
            pista: pista,
            respuestaOficial: respuestaOficial,
            explicacionCampo: explicacionCampo,
            fuente: fuente,
            esEjemploDemostracion: esEjemploDemostracion,
            nivelDominio: nivelDominio,
            vecesRepasada: vecesRepasada,
            vecesOlvidada: vecesOlvidada,
            ultimoRepasoUtc: ultimoRepasoUtc,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String categoria,
            required String pregunta,
            required String pista,
            required String respuestaOficial,
            required String explicacionCampo,
            Value<String> fuente = const Value.absent(),
            Value<bool> esEjemploDemostracion = const Value.absent(),
            Value<int> nivelDominio = const Value.absent(),
            Value<int> vecesRepasada = const Value.absent(),
            Value<int> vecesOlvidada = const Value.absent(),
            Value<DateTime?> ultimoRepasoUtc = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TarjetasVerificacionCalidadCompanion.insert(
            id: id,
            categoria: categoria,
            pregunta: pregunta,
            pista: pista,
            respuestaOficial: respuestaOficial,
            explicacionCampo: explicacionCampo,
            fuente: fuente,
            esEjemploDemostracion: esEjemploDemostracion,
            nivelDominio: nivelDominio,
            vecesRepasada: vecesRepasada,
            vecesOlvidada: vecesOlvidada,
            ultimoRepasoUtc: ultimoRepasoUtc,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TarjetasVerificacionCalidadTable,
                        TarjetaVerificacionRow>(table),
                    $$TarjetasVerificacionCalidadTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({historialVerificacionCalidadRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (historialVerificacionCalidadRefs)
                  db.historialVerificacionCalidad
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (historialVerificacionCalidadRefs)
                    await $_getPrefetchedDataByColumns<
                            TarjetaVerificacionRow,
                            $TarjetasVerificacionCalidadTable,
                            HistorialVerificacionRow,
                            $HistorialVerificacionCalidadTable>(
                        currentTable: table,
                        referencedTable:
                            $$TarjetasVerificacionCalidadTableReferences
                                ._historialVerificacionCalidadRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TarjetasVerificacionCalidadTableReferences(
                                    db, table, p0)
                                .historialVerificacionCalidadRefs,
                        currentColumn: 'id',
                        referencedColumn: 'tarjeta_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$TarjetasVerificacionCalidadTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $TarjetasVerificacionCalidadTable,
        TarjetaVerificacionRow,
        $$TarjetasVerificacionCalidadTableFilterComposer,
        $$TarjetasVerificacionCalidadTableOrderingComposer,
        $$TarjetasVerificacionCalidadTableAnnotationComposer,
        $$TarjetasVerificacionCalidadTableCreateCompanionBuilder,
        $$TarjetasVerificacionCalidadTableUpdateCompanionBuilder,
        (TarjetaVerificacionRow, $$TarjetasVerificacionCalidadTableReferences),
        TarjetaVerificacionRow,
        PrefetchHooks Function({bool historialVerificacionCalidadRefs})>;
typedef $$HistorialVerificacionCalidadTableCreateCompanionBuilder
    = HistorialVerificacionCalidadCompanion Function({
  required String id,
  required String tarjetaId,
  required String respuestaUsuario,
  required String autoevaluacion,
  required DateTime fechaUtc,
  Value<int> rowid,
});
typedef $$HistorialVerificacionCalidadTableUpdateCompanionBuilder
    = HistorialVerificacionCalidadCompanion Function({
  Value<String> id,
  Value<String> tarjetaId,
  Value<String> respuestaUsuario,
  Value<String> autoevaluacion,
  Value<DateTime> fechaUtc,
  Value<int> rowid,
});

final class $$HistorialVerificacionCalidadTableReferences
    extends BaseReferences<_$AppDatabase, $HistorialVerificacionCalidadTable,
        HistorialVerificacionRow> {
  $$HistorialVerificacionCalidadTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $TarjetasVerificacionCalidadTable _tarjetaIdTable(_$AppDatabase db) =>
      db.tarjetasVerificacionCalidad.createAlias(
          'historial_verificacion_calidad__tarjeta_id__tarjetas_verificacion_calidad__id');

  $$TarjetasVerificacionCalidadTableProcessedTableManager get tarjetaId {
    final $_column = $_itemColumn<String>('tarjeta_id')!;

    final manager = $$TarjetasVerificacionCalidadTableTableManager(
            $_db, $_db.tarjetasVerificacionCalidad)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tarjetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$HistorialVerificacionCalidadTableFilterComposer
    extends Composer<_$AppDatabase, $HistorialVerificacionCalidadTable> {
  $$HistorialVerificacionCalidadTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get respuestaUsuario => $composableBuilder(
      column: $table.respuestaUsuario,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get autoevaluacion => $composableBuilder(
      column: $table.autoevaluacion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaUtc => $composableBuilder(
      column: $table.fechaUtc, builder: (column) => ColumnFilters(column));

  $$TarjetasVerificacionCalidadTableFilterComposer get tarjetaId {
    final $$TarjetasVerificacionCalidadTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.tarjetaId,
            referencedTable: $db.tarjetasVerificacionCalidad,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TarjetasVerificacionCalidadTableFilterComposer(
                  $db: $db,
                  $table: $db.tarjetasVerificacionCalidad,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$HistorialVerificacionCalidadTableOrderingComposer
    extends Composer<_$AppDatabase, $HistorialVerificacionCalidadTable> {
  $$HistorialVerificacionCalidadTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get respuestaUsuario => $composableBuilder(
      column: $table.respuestaUsuario,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get autoevaluacion => $composableBuilder(
      column: $table.autoevaluacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaUtc => $composableBuilder(
      column: $table.fechaUtc, builder: (column) => ColumnOrderings(column));

  $$TarjetasVerificacionCalidadTableOrderingComposer get tarjetaId {
    final $$TarjetasVerificacionCalidadTableOrderingComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.tarjetaId,
            referencedTable: $db.tarjetasVerificacionCalidad,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TarjetasVerificacionCalidadTableOrderingComposer(
                  $db: $db,
                  $table: $db.tarjetasVerificacionCalidad,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$HistorialVerificacionCalidadTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistorialVerificacionCalidadTable> {
  $$HistorialVerificacionCalidadTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get respuestaUsuario => $composableBuilder(
      column: $table.respuestaUsuario, builder: (column) => column);

  GeneratedColumn<String> get autoevaluacion => $composableBuilder(
      column: $table.autoevaluacion, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaUtc =>
      $composableBuilder(column: $table.fechaUtc, builder: (column) => column);

  $$TarjetasVerificacionCalidadTableAnnotationComposer get tarjetaId {
    final $$TarjetasVerificacionCalidadTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.tarjetaId,
            referencedTable: $db.tarjetasVerificacionCalidad,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TarjetasVerificacionCalidadTableAnnotationComposer(
                  $db: $db,
                  $table: $db.tarjetasVerificacionCalidad,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$HistorialVerificacionCalidadTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HistorialVerificacionCalidadTable,
    HistorialVerificacionRow,
    $$HistorialVerificacionCalidadTableFilterComposer,
    $$HistorialVerificacionCalidadTableOrderingComposer,
    $$HistorialVerificacionCalidadTableAnnotationComposer,
    $$HistorialVerificacionCalidadTableCreateCompanionBuilder,
    $$HistorialVerificacionCalidadTableUpdateCompanionBuilder,
    (HistorialVerificacionRow, $$HistorialVerificacionCalidadTableReferences),
    HistorialVerificacionRow,
    PrefetchHooks Function({bool tarjetaId})> {
  $$HistorialVerificacionCalidadTableTableManager(
      _$AppDatabase db, $HistorialVerificacionCalidadTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistorialVerificacionCalidadTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$HistorialVerificacionCalidadTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistorialVerificacionCalidadTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> tarjetaId = const Value.absent(),
            Value<String> respuestaUsuario = const Value.absent(),
            Value<String> autoevaluacion = const Value.absent(),
            Value<DateTime> fechaUtc = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HistorialVerificacionCalidadCompanion(
            id: id,
            tarjetaId: tarjetaId,
            respuestaUsuario: respuestaUsuario,
            autoevaluacion: autoevaluacion,
            fechaUtc: fechaUtc,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String tarjetaId,
            required String respuestaUsuario,
            required String autoevaluacion,
            required DateTime fechaUtc,
            Value<int> rowid = const Value.absent(),
          }) =>
              HistorialVerificacionCalidadCompanion.insert(
            id: id,
            tarjetaId: tarjetaId,
            respuestaUsuario: respuestaUsuario,
            autoevaluacion: autoevaluacion,
            fechaUtc: fechaUtc,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$HistorialVerificacionCalidadTable,
                        HistorialVerificacionRow>(table),
                    $$HistorialVerificacionCalidadTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({tarjetaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (tarjetaId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.tarjetaId,
                    referencedTable:
                        $$HistorialVerificacionCalidadTableReferences
                            ._tarjetaIdTable(db),
                    referencedColumn:
                        $$HistorialVerificacionCalidadTableReferences
                            ._tarjetaIdTable(db)
                            .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$HistorialVerificacionCalidadTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $HistorialVerificacionCalidadTable,
        HistorialVerificacionRow,
        $$HistorialVerificacionCalidadTableFilterComposer,
        $$HistorialVerificacionCalidadTableOrderingComposer,
        $$HistorialVerificacionCalidadTableAnnotationComposer,
        $$HistorialVerificacionCalidadTableCreateCompanionBuilder,
        $$HistorialVerificacionCalidadTableUpdateCompanionBuilder,
        (
          HistorialVerificacionRow,
          $$HistorialVerificacionCalidadTableReferences
        ),
        HistorialVerificacionRow,
        PrefetchHooks Function({bool tarjetaId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CentrosAcopioTableTableManager get centrosAcopio =>
      $$CentrosAcopioTableTableManager(_db, _db.centrosAcopio);
  $$RutasAcopioTableTableManager get rutasAcopio =>
      $$RutasAcopioTableTableManager(_db, _db.rutasAcopio);
  $$RecolectoresTableTableManager get recolectores =>
      $$RecolectoresTableTableManager(_db, _db.recolectores);
  $$JornadasTableTableManager get jornadas =>
      $$JornadasTableTableManager(_db, _db.jornadas);
  $$ProductoresTableTableManager get productores =>
      $$ProductoresTableTableManager(_db, _db.productores);
  $$EntregasLecheTableTableManager get entregasLeche =>
      $$EntregasLecheTableTableManager(_db, _db.entregasLeche);
  $$EntregasDeclaradasTableTableManager get entregasDeclaradas =>
      $$EntregasDeclaradasTableTableManager(_db, _db.entregasDeclaradas);
  $$ControlesCalidadTableTableManager get controlesCalidad =>
      $$ControlesCalidadTableTableManager(_db, _db.controlesCalidad);
  $$DetallesRecepcionPlantaTableTableManager get detallesRecepcionPlanta =>
      $$DetallesRecepcionPlantaTableTableManager(
          _db, _db.detallesRecepcionPlanta);
  $$TarjetasVerificacionCalidadTableTableManager
      get tarjetasVerificacionCalidad =>
          $$TarjetasVerificacionCalidadTableTableManager(
              _db, _db.tarjetasVerificacionCalidad);
  $$HistorialVerificacionCalidadTableTableManager
      get historialVerificacionCalidad =>
          $$HistorialVerificacionCalidadTableTableManager(
              _db, _db.historialVerificacionCalidad);
}
