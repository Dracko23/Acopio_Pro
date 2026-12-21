class NoticiaAgroModel {
  const NoticiaAgroModel({
    required this.titulo,
    required this.url,
    required this.fuente,
    required this.publicadaUtc,
  });

  final String titulo;
  final String url;
  final String fuente;
  final DateTime? publicadaUtc;

  Map<String, Object?> toJson() => {
        'titulo': titulo,
        'url': url,
        'fuente': fuente,
        'publicadaUtc': publicadaUtc?.toIso8601String(),
      };

  factory NoticiaAgroModel.fromJson(Map<String, Object?> json) =>
      NoticiaAgroModel(
        titulo: json['titulo'] as String? ?? '',
        url: json['url'] as String? ?? '',
        fuente: json['fuente'] as String? ?? 'Noticias Agro',
        publicadaUtc:
            DateTime.tryParse(json['publicadaUtc'] as String? ?? '')?.toUtc(),
      );
}

class NoticiasAgroResultado {
  const NoticiasAgroResultado({
    required this.noticias,
    required this.actualizadoUtc,
    required this.desdeCache,
  });

  final List<NoticiaAgroModel> noticias;
  final DateTime? actualizadoUtc;
  final bool desdeCache;
}
