import 'dart:convert';

/// Resumen de días civiles en Bolivia. Conserva las fechas sin conversión UTC.
class MesClima {
  const MesClima({
    required this.anio,
    required this.mes,
    required this.lluvia,
    required this.media,
    required this.minima,
    required this.maxima,
    required this.diaFrio,
    required this.diaCalido,
  });
  final int anio, mes, diaFrio, diaCalido;
  final double lluvia, media, minima, maxima;

  int get dias => DateTime.utc(anio, mes + 1, 0).day;

  List<num> aLista() =>
      [anio, mes, lluvia, media, minima, maxima, diaFrio, diaCalido];

  factory MesClima.deLista(List datos) {
    final m = MesClima(
        anio: datos[0] as int,
        mes: datos[1] as int,
        lluvia: (datos[2] as num).toDouble(),
        media: (datos[3] as num).toDouble(),
        minima: (datos[4] as num).toDouble(),
        maxima: (datos[5] as num).toDouble(),
        diaFrio: datos[6] as int,
        diaCalido: datos[7] as int);
    if (m.anio < 1940 ||
        m.mes < 1 ||
        m.mes > 12 ||
        m.lluvia < 0 ||
        m.diaFrio < 1 ||
        m.diaFrio > m.dias ||
        m.diaCalido < 1 ||
        m.diaCalido > m.dias ||
        m.minima > m.maxima ||
        m.media < m.minima - 1e-6 ||
        m.media > m.maxima + 1e-6 ||
        m.aLista().any((x) => !x.isFinite)) {
      throw const FormatException();
    }
    return m;
  }
}

class AnioClima {
  const AnioClima(this.meses);
  final List<MesClima> meses;
  int get anio => meses.first.anio;
  double get lluvia => meses.fold(0.0, (s, m) => s + m.lluvia);
  // Ponderación por días para conservar el peso de febrero y los años bisiestos.
  double get media =>
      meses.fold(0.0, (s, m) => s + m.media * m.dias) /
      meses.fold<int>(0, (s, m) => s + m.dias);
  MesClima get lluvioso => meses.reduce((a, b) => a.lluvia >= b.lluvia ? a : b);
  MesClima get frio => meses.reduce((a, b) => a.minima <= b.minima ? a : b);
  MesClima get calido => meses.reduce((a, b) => a.maxima >= b.maxima ? a : b);
}

class SerieClima {
  SerieClima(List<MesClima> meses, this.consulta)
      : anios = [
          for (int i = 0; i < meses.length; i += 12)
            AnioClima(meses.sublist(i, i + 12))
        ] {
    if (anios.length < 2 || anios.length > 5) throw const FormatException();
    for (final (i, m) in meses.indexed) {
      if (m.anio != meses.first.anio + i ~/ 12 || m.mes != i % 12 + 1) {
        throw const FormatException();
      }
    }
  }
  final List<AnioClima> anios;
  final DateTime consulta;

  String codificar() => jsonEncode({
        'actualizado': consulta.millisecondsSinceEpoch,
        'meses': [
          for (final a in anios)
            for (final m in a.meses) m.aLista()
        ],
      });

  factory SerieClima.leer(String copia) {
    final datos = jsonDecode(copia) as Map;
    return SerieClima(
        [for (final v in datos['meses'] as List) MesClima.deLista(v)],
        DateTime.fromMillisecondsSinceEpoch(datos['actualizado']));
  }
}

/// Un solo pedido al archivo ERA5. Si falta un día o una variable no se reemplaza
/// la copia anterior ni se computa lluvia cero por ausencia de medición.
SerieClima resumirEra5(
    ({String json, int desde, int hasta, DateTime consulta}) peticion) {
  final raiz = jsonDecode(peticion.json) as Map;
  final datos = raiz['daily'] as Map;
  final dias = DateTime.utc(peticion.hasta + 1)
      .difference(DateTime.utc(peticion.desde))
      .inDays;
  for (final campo in [
    'time',
    'temperature_2m_mean',
    'temperature_2m_min',
    'temperature_2m_max',
    'precipitation_sum'
  ]) {
    if (datos[campo] is! List || datos[campo].length != dias) {
      throw const FormatException('Faltan fechas o variables en la serie.');
    }
  }
  final meses = <MesClima>[];
  var i = 0;
  double valor(String nombre) {
    final n = datos[nombre][i];
    if (n is! num || !n.isFinite) {
      throw const FormatException('Valor faltante.');
    }
    return n.toDouble();
  }

  for (var a = peticion.desde; a <= peticion.hasta; a++) {
    for (var m = 1; m <= 12; m++) {
      final total = DateTime.utc(a, m + 1, 0).day;
      double lluvia = 0,
          suma = 0,
          minima = double.infinity,
          maxima = double.negativeInfinity;
      int frio = 1, calido = 1;
      for (var dia = 1; dia <= total; dia++, i++) {
        if (datos['time'][i] !=
            DateTime.utc(a, m, dia).toIso8601String().substring(0, 10)) {
          throw const FormatException('Día fuera de orden.');
        }
        final min = valor('temperature_2m_min'),
            max = valor('temperature_2m_max'),
            mm = valor('precipitation_sum');
        final media = valor('temperature_2m_mean');
        if (mm < 0 || min > max || media < min || media > max) {
          throw const FormatException('Medición incongruente.');
        }
        lluvia += mm;
        suma += media;
        if (min < minima) {
          minima = min;
          frio = dia;
        }
        if (max > maxima) {
          maxima = max;
          calido = dia;
        }
      }
      meses.add(MesClima(
          anio: a,
          mes: m,
          lluvia: lluvia,
          media: suma / total,
          minima: minima,
          maxima: maxima,
          diaFrio: frio,
          diaCalido: calido));
    }
  }
  return SerieClima(meses, peticion.consulta);
}
