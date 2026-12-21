import '../../models/ganaderia_models.dart';

/// Solo devuelve una coincidencia exacta en la finca de trabajo.
AnimalHatoModel? identificarArete(
    Iterable<AnimalHatoModel> animales, String finca, String entrada) {
  final valor = entrada.trim();
  if (finca.isEmpty || valor.isEmpty) return null;
  final qr = valor.startsWith('lr7/');
  if (qr && (!valor.startsWith('lr7/a/') || valor.split('/').length != 3)) {
    return null;
  }
  final encontrados = animales
      .where((a) =>
          a.productorId == finca &&
          (qr
              ? a.id == valor.substring(6)
              : a.codigoIdentificacion.trim().toUpperCase() ==
                  valor.toUpperCase()))
      .take(2)
      .toList();
  return encontrados.length == 1 ? encontrados.single : null;
}

typedef ResumenAnimal = ({int dias, int cantidad, double litros});
ResumenAnimal produccionAnimal(
    Iterable<({DateTime dia, double litros})> registros, DateTime hoy, int dias,
    {int desfase = 0}) {
  final fin = DateTime(hoy.year, hoy.month, hoy.day + 1 - desfase);
  final inicio = DateTime(fin.year, fin.month, fin.day - dias);
  final filas =
      registros.where((r) => !r.dia.isBefore(inicio) && r.dia.isBefore(fin));
  return (
    dias: dias,
    cantidad: filas.length,
    litros: filas.fold<double>(0, (s, r) => s + r.litros)
  );
}
