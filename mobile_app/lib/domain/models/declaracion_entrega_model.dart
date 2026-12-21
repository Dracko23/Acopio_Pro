import 'package:equatable/equatable.dart';

enum EstadoDeclaracionEntrega { declarada, anulada }

class DeclaracionEntregaModel extends Equatable {
  const DeclaracionEntregaModel({
    required this.id,
    required this.productorId,
    required this.fechaHoraUtc,
    required this.litros,
    required this.estado,
    required this.fechaCreacionUtc,
    this.compradorNombre,
    this.origenOrdenoId,
    this.recepcionId,
    this.precioPactadoBs,
    this.observaciones = '',
  });

  final String id;
  final String productorId;
  final String? compradorNombre;
  final String? origenOrdenoId;
  final DateTime fechaHoraUtc;
  final double litros;
  final double? precioPactadoBs;
  final EstadoDeclaracionEntrega estado;
  final String observaciones;
  final DateTime fechaCreacionUtc;

  final String? recepcionId;
  bool get pendiente => estaVigente && recepcionId == null;
  bool get estaVigente => estado == EstadoDeclaracionEntrega.declarada;

  @override
  List<Object?> get props => [
        id,
        productorId,
        compradorNombre,
        origenOrdenoId,
        recepcionId,
        fechaHoraUtc,
        litros,
        precioPactadoBs,
        estado,
        observaciones,
        fechaCreacionUtc,
      ];
}
