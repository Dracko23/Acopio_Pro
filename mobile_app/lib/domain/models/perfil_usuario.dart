/// Perfiles operativos reales de la cadena productiva lechera de Tarija.
enum PerfilUsuario {
  productor(
    codigo: 'productor',
    etiquetaCorta: 'Productor',
    tituloCompleto: 'Productor Ganadero',
    descripcion: 'Ordeño diario, hato, gastos reales y cobros de leche',
  ),
  acopiador(
    codigo: 'acopiador',
    etiquetaCorta: 'Acopiador',
    tituloCompleto: 'Acopiador / Recolector',
    descripcion: 'Ruta rápida con una mano, control de entrega y sincronización',
  ),
  plantaQueseria(
    codigo: 'planta_queseria',
    etiquetaCorta: 'Quesería',
    tituloCompleto: 'Planta / Quesería',
    descripcion: 'Recepción comercial, liquidaciones y taller artesanal',
  ),
  aprende(
    codigo: 'aprende',
    etiquetaCorta: 'Aprende',
    tituloCompleto: 'Aprende y comienza',
    descripcion: '14 guías prácticas, glosario y simulador financiero',
  ),
  ecosistemaRural(
    codigo: 'ecosistema_rural',
    etiquetaCorta: 'Comunidad',
    tituloCompleto: 'Comunidad y Territorio',
    descripcion: 'Saberes rurales, asistente inteligente, sequía y documentos',
  );

  const PerfilUsuario({
    required this.codigo,
    required this.etiquetaCorta,
    required this.tituloCompleto,
    required this.descripcion,
  });

  final String codigo;
  final String etiquetaCorta;
  final String tituloCompleto;
  final String descripcion;

  static PerfilUsuario fromCodigo(String raw) {
    final limpio = raw.trim().toLowerCase();
    for (final p in values) {
      if (p.codigo == limpio) return p;
    }
    return PerfilUsuario.productor;
  }
}

/// Separación explícita entre datos demostrativos de Tarija y operación real.
enum ModoOperacion {
  demo('demo', 'Modo DEMO'),
  real('real', 'Modo Real');

  const ModoOperacion(this.codigo, this.etiqueta);

  final String codigo;
  final String etiqueta;

  static ModoOperacion fromCodigo(String raw) =>
      raw.trim().toLowerCase() == 'real' ? ModoOperacion.real : ModoOperacion.demo;
}
