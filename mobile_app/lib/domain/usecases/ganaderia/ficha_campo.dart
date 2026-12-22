import 'dart:convert';
import '../../models/ganaderia_models.dart';

/// Formato único, estable y retrocompatible para códigos QR de LactoRuta Tarija.
///
/// Genera códigos compactos `lr7/a/<id>` (compatibles con las etiquetas de
/// laboratorio existentes y todas las pruebas) y acepta también:
/// - `lactoruta://animal/<id>`
/// - `lactoruta://arete/<codigo>`
/// - JSON `{"tipo":"animal","id":"<id>"}`
class CodigoQrLactoRuta {
  static String paraAnimal(String animalId) => 'lr7/a/${animalId.trim()}';

  static String uriAnimal(String animalId) =>
      'lactoruta://animal/${animalId.trim()}';

  /// Devuelve `(tipo, id)` para códigos QR estructurados de LactoRuta, o `null`
  /// si la cadena no tiene un formato QR reconocido.
  static ({String tipo, String id})? parsear(String entrada) {
    final raw = entrada.trim();
    if (raw.isEmpty) return null;

    if (raw.startsWith('lr7/')) {
      final partes = raw.split('/');
      if (partes.length != 3 || partes[2].trim().isEmpty) return null;
      return switch (partes[1]) {
        'a' => (tipo: 'animal', id: partes[2].trim()),
        'r' => (tipo: 'recepcion', id: partes[2].trim()),
        'l' => (tipo: 'lote', id: partes[2].trim()),
        _ => null,
      };
    }

    if (raw.toLowerCase().startsWith('lactoruta://')) {
      final uri = Uri.tryParse(raw);
      if (uri == null || uri.pathSegments.length != 1) return null;
      final id = uri.pathSegments.first.trim();
      if (id.isEmpty) return null;
      return switch (uri.host.toLowerCase()) {
        'animal' => (tipo: 'animal', id: id),
        'arete' => (tipo: 'arete', id: id),
        'recepcion' => (tipo: 'recepcion', id: id),
        'lote' => (tipo: 'lote', id: id),
        _ => null,
      };
    }

    if (raw.startsWith('{') && raw.endsWith('}')) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final tipo = decoded['tipo']?.toString().trim().toLowerCase();
          final id = decoded['id']?.toString().trim();
          if (id != null &&
              id.isNotEmpty &&
              (tipo == 'animal' ||
                  tipo == 'arete' ||
                  tipo == 'recepcion' ||
                  tipo == 'lote')) {
            return (tipo: tipo!, id: id);
          }
        }
      } catch (_) {
        return null;
      }
    }

    return null;
  }
}

/// Solo devuelve una coincidencia exacta en la finca de trabajo.
AnimalHatoModel? identificarArete(
    Iterable<AnimalHatoModel> animales, String finca, String entrada) {
  final valor = entrada.trim();
  if (finca.isEmpty || valor.isEmpty) return null;

  final esEstructurado = valor.startsWith('lr7/') ||
      valor.toLowerCase().startsWith('lactoruta://') ||
      (valor.startsWith('{') && valor.endsWith('}'));
  final parsed = CodigoQrLactoRuta.parsear(valor);

  if (esEstructurado) {
    if (parsed == null) return null;
    if (parsed.tipo == 'animal') {
      final encontrados = animales
          .where((a) => a.productorId == finca && a.id == parsed.id)
          .take(2)
          .toList();
      return encontrados.length == 1 ? encontrados.single : null;
    }
    if (parsed.tipo == 'arete') {
      final encontrados = animales
          .where((a) =>
              a.productorId == finca &&
              a.codigoIdentificacion.trim().toUpperCase() ==
                  parsed.id.toUpperCase())
          .take(2)
          .toList();
      return encontrados.length == 1 ? encontrados.single : null;
    }
    return null;
  }

  final encontrados = animales
      .where((a) =>
          a.productorId == finca &&
          a.codigoIdentificacion.trim().toUpperCase() == valor.toUpperCase())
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
