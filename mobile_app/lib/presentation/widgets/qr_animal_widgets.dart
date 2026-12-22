import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr/qr.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/captura_campo.dart';
import '../../data/services/comprobante_pdf_service.dart';
import '../../data/services/herramientas.dart';
import '../../domain/models/ganaderia_models.dart';
import '../../domain/usecases/ganaderia/ficha_campo.dart';

/// Renderiza un código QR nítido de alto contraste con margen silencioso blanco,
/// listo para ser leído por cualquier cámara en corral o brete.
class QrCodigoVisual extends StatelessWidget {
  const QrCodigoVisual({
    super.key,
    required this.data,
    this.size = 216,
    this.padding = 16,
  });

  final String data;
  final double size;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final qrCode = QrCode.fromData(
      data: data,
      errorCorrectLevel: QrErrorCorrectLevel.M,
    );
    final qrImage = QrImage(qrCode);
    return Semantics(
      label: 'Código QR $data',
      image: true,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD5DCE3), width: 1.5),
        ),
        child: CustomPaint(
          size: Size.square(size),
          painter: _QrPainter(qrImage),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.qrImage);
  final QrImage qrImage;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white,
    );
    final count = qrImage.moduleCount;
    if (count <= 0) return;
    final moduleSize = size.width / count;
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill
      ..isAntiAlias = false;

    for (var y = 0; y < count; y++) {
      for (var x = 0; x < count; x++) {
        if (qrImage.isDark(y, x)) {
          canvas.drawRect(
            Rect.fromLTWH(
              x * moduleSize,
              y * moduleSize,
              moduleSize + 0.35,
              moduleSize + 0.35,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) =>
      oldDelegate.qrImage.moduleCount != qrImage.moduleCount;
}

/// Modal profesional para ver, compartir e imprimir el código QR de un animal
/// y la hoja completa de códigos QR del hato en PDF.
Future<void> mostrarModalQrAnimal(
  BuildContext context, {
  required AnimalHatoModel animal,
  required String nombreFinca,
  List<AnimalHatoModel> hatoCompleto = const [],
}) async {
  final codigoQr = CodigoQrLactoRuta.paraAnimal(animal.id);
  final pdfService = ComprobantePdfService();
  bool exportando = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, actualizar) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          24 + MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Código QR del animal',
              style: Theme.of(ctx)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              nombreFinca,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Center(
              child: QrCodigoVisual(
                key: const Key('qr_animal_visual'),
                data: codigoQr,
                size: 210,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(ctx).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Arete: ${animal.codigoIdentificacion}',
                    style: Theme.of(ctx)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${animal.nombre} · ${animal.raza} · ${animal.estadoProductivo.etiqueta}',
                    style: Theme.of(ctx).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          'Código: $codigoQr',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copiar código',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: codigoQr));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Código QR copiado al portapapeles.'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              key: const Key('btn_exportar_etiqueta_qr_pdf'),
              onPressed: exportando
                  ? null
                  : () async {
                      actualizar(() => exportando = true);
                      try {
                        final bytes = await pdfService.arete(
                          animal,
                          nombreFinca: nombreFinca,
                        );
                        await pdfService.guardarOCompartir(
                          bytes,
                          nombreArchivo:
                              'etiqueta_qr_${animal.codigoIdentificacion.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.pdf',
                        );
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'No se pudo exportar la etiqueta PDF.'),
                            ),
                          );
                        }
                      } finally {
                        if (ctx.mounted) actualizar(() => exportando = false);
                      }
                    },
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(exportando
                  ? 'Generando PDF…'
                  : 'Exportar etiqueta PDF'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: exportando
                  ? null
                  : () async {
                      actualizar(() => exportando = true);
                      try {
                        final bytes = await pdfService.arete(
                          animal,
                          nombreFinca: nombreFinca,
                        );
                        await pdfService.imprimir(
                          bytes,
                          nombreArchivo:
                              'etiqueta_qr_${animal.codigoIdentificacion}.pdf',
                        );
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No se pudo abrir la impresión.'),
                            ),
                          );
                        }
                      } finally {
                        if (ctx.mounted) actualizar(() => exportando = false);
                      }
                    },
              icon: const Icon(Icons.print_outlined),
              label: const Text('Imprimir etiqueta'),
            ),
            if (hatoCompleto.length > 1) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                key: const Key('btn_exportar_hoja_qr_hato'),
                onPressed: exportando
                    ? null
                    : () async {
                        actualizar(() => exportando = true);
                        try {
                          final bytes = await pdfService.hojaQrHato(
                            hatoCompleto,
                            nombreFinca: nombreFinca,
                          );
                          await pdfService.guardarOCompartir(
                            bytes,
                            nombreArchivo: 'hoja_qr_hato_lactoruta.pdf',
                          );
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'No se pudo generar la hoja de QR del hato.'),
                              ),
                            );
                          }
                        } finally {
                          if (ctx.mounted) actualizar(() => exportando = false);
                        }
                      },
                icon: const Icon(Icons.grid_view_rounded),
                label: Text(
                    'Exportar hoja de QR del hato (${hatoCompleto.length} animales)'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Escáner QR en vivo con cámara trasera, encuadre claro, linterna (si aplica),
/// antirrebote, opción desde galería y respaldo por ingreso manual de arete/código.
class EscanerQrScreen extends StatefulWidget {
  const EscanerQrScreen({
    super.key,
    this.titulo = 'Escanear código QR',
    this.subtitulo =
        'Enfoca el QR del animal o comprobante dentro del marco.',
  });

  final String titulo;
  final String subtitulo;

  @override
  State<EscanerQrScreen> createState() => _EscanerQrScreenState();
}

class _EscanerQrScreenState extends State<EscanerQrScreen> {
  final _manualCtrl = TextEditingController();
  late final AppLifecycleListener _ciclo;
  int? _textura;
  double _aspecto = 0.75;
  bool _iniciando = false;
  bool _linterna = false;
  bool _soportaLinterna = false;
  bool _permisoBloqueado = false;
  bool _entregado = false;
  String? _aviso;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onPause: () {
      if (mounted && !_entregado) {
        unawaited(Herramientas.detener('cerrarCamara'));
        setState(() {
          _textura = null;
          _linterna = false;
          _aviso = 'Escáner en pausa. Toca Reintentar o escribe el arete.';
        });
      }
    });
    Herramientas.canal.setMethodCallHandler(_onNativeCall);
    if (Platform.isAndroid) {
      _iniciarCamara();
    } else {
      _aviso =
          'En escritorio ingresa el arete o código manualmente, o elige una imagen con QR.';
    }
  }

  Future<dynamic> _onNativeCall(MethodCall call) async {
    if (call.method == 'qrDetectado' && !_entregado) {
      final raw = (call.arguments as String?)?.trim() ?? '';
      if (raw.isNotEmpty) {
        _entregarResultado(raw, vibrar: true);
      }
    }
    return null;
  }

  void _entregarResultado(String valor, {bool vibrar = false}) {
    if (_entregado || !mounted) return;
    final limpio = valor.trim();
    if (limpio.isEmpty) return;
    _entregado = true;
    if (vibrar) {
      unawaited(HapticFeedback.mediumImpact());
    }
    unawaited(Herramientas.detener('cerrarCamara'));
    Navigator.of(context).pop<String>(limpio);
  }

  Future<void> _iniciarCamara() async {
    if (_iniciando || _entregado) return;
    setState(() {
      _iniciando = true;
      _aviso = null;
      _permisoBloqueado = false;
      _textura = null;
      _linterna = false;
    });
    try {
      if (!await Herramientas.permiso('camara')) {
        final estado = await Herramientas.permisoEstado('camara');
        _permisoBloqueado = estado == 'bloqueado';
        _aviso = _permisoBloqueado
            ? 'Permiso de cámara bloqueado. Ábrelo en Ajustes o escribe el arete abajo.'
            : 'Sin permiso de cámara. Concede acceso o escribe el arete abajo.';
        return;
      }
      if (!mounted || _entregado) return;
      final d = await Herramientas.canal
          .invokeMapMethod<String, dynamic>('abrirEscanerQr');
      if (!mounted || _entregado) {
        await Herramientas.detener('cerrarCamara');
        return;
      }
      _textura = d?['id'] as int?;
      _soportaLinterna = d?['linterna'] == true || d?['flash'] == true;
      _aspecto = (d?['proporcion'] as num?)?.toDouble() ?? 0.75;
    } on PlatformException catch (e) {
      _permisoBloqueado = e.code == 'permiso_bloqueado';
      _aviso = e.message ??
          'No se pudo abrir la cámara para escanear. Usa imagen o ingreso manual.';
    } catch (_) {
      _aviso =
          'No se pudo abrir la cámara para escanear. Usa imagen o ingreso manual.';
    } finally {
      if (mounted) setState(() => _iniciando = false);
    }
  }

  Future<void> _toggleLinterna() async {
    try {
      await Herramientas.pedir<void>('linterna', !_linterna);
      if (mounted) setState(() => _linterna = !_linterna);
    } catch (_) {
      if (mounted) setState(() => _soportaLinterna = false);
    }
  }

  Future<void> _leerDesdeImagen() async {
    await Herramientas.detener('cerrarCamara');
    if (mounted) setState(() => _textura = null);
    try {
      final raw = await CapturaCampo.obtener<String>('qr', archivo: true);
      if (!mounted) return;
      if (raw != null && raw.trim().isNotEmpty) {
        _entregarResultado(raw, vibrar: true);
        return;
      }
      if (Platform.isAndroid) _iniciarCamara();
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'No se encontró un código QR en la imagen.'),
          ),
        );
        if (Platform.isAndroid) _iniciarCamara();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo leer la imagen. Intenta con otra o escribe el código.'),
          ),
        );
        if (Platform.isAndroid) _iniciarCamara();
      }
    }
  }

  @override
  void dispose() {
    Herramientas.canal.setMethodCallHandler(null);
    _ciclo.dispose();
    _manualCtrl.dispose();
    unawaited(Herramientas.detener('cerrarCamara'));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titulo),
        actions: [
          if (_textura != null && _soportaLinterna)
            IconButton(
              tooltip: _linterna ? 'Apagar linterna' : 'Encender linterna',
              onPressed: _toggleLinterna,
              icon: Icon(
                _linterna ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
              ),
            ),
          IconButton(
            tooltip: 'Elegir imagen con QR',
            onPressed: _leerDesdeImagen,
            icon: const Icon(Icons.photo_library_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.black,
                child: _textura != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Center(
                            child: AspectRatio(
                              aspectRatio: _aspecto,
                              child: Texture(textureId: _textura!),
                            ),
                          ),
                          Center(
                            child: Container(
                              width: 230,
                              height: 230,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: LactoColors.maiz,
                                  width: 3,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 20,
                            right: 20,
                            bottom: 18,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.subtitulo,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: _aviso == null
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.qr_code_scanner_rounded,
                                      color: Colors.white70,
                                      size: 48,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _aviso!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 8,
                                      alignment: WrapAlignment.center,
                                      children: [
                                        if (_permisoBloqueado)
                                          FilledButton.icon(
                                            onPressed: Herramientas.abrirAjustes,
                                            icon: const Icon(Icons.settings_outlined),
                                            label: const Text('Abrir ajustes'),
                                          ),
                                        if (Platform.isAndroid)
                                          OutlinedButton.icon(
                                            onPressed: _iniciarCamara,
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.white,
                                              side: const BorderSide(
                                                  color: Colors.white54),
                                            ),
                                            icon: const Icon(Icons.refresh),
                                            label: const Text('Reintentar cámara'),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                        ),
                      ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: color.surface,
                border: Border(
                  top: BorderSide(color: color.outlineVariant),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Ingreso manual de respaldo (arete o código QR)',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('input_qr_manual'),
                          controller: _manualCtrl,
                          textInputAction: TextInputAction.search,
                          decoration: const InputDecoration(
                            hintText: 'Ej. SL-001 o lr7/a/…',
                            isDense: true,
                          ),
                          onSubmitted: _entregarResultado,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        key: const Key('btn_buscar_qr_manual'),
                        onPressed: () => _entregarResultado(_manualCtrl.text),
                        child: const Text('Buscar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ficha directa del animal que se abre al escanear su QR, con accesos rápidos.
Future<void> mostrarFichaAnimalRapida(
  BuildContext context, {
  required AnimalHatoModel animal,
  required String nombreFinca,
  required VoidCallback onAnotarOrdeno,
  required VoidCallback onAgregarObservacion,
  required VoidCallback onVerHistorial,
  required VoidCallback onVerQr,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor:
                    Theme.of(ctx).colorScheme.primaryContainer,
                child: Icon(
                  Icons.verified_rounded,
                  color: Theme.of(ctx).colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${animal.nombre} · ${animal.codigoIdentificacion}',
                      style: Theme.of(ctx)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${animal.raza} · ${animal.estadoProductivo.etiqueta} · $nombreFinca',
                      style: Theme.of(ctx).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (animal.produccionIndividualLitros != null)
            Text(
              'Última producción registrada: ${animal.produccionIndividualLitros!.toStringAsFixed(1)} L/día',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('qr_ficha_anotar_ordeno'),
            onPressed: () {
              Navigator.pop(ctx);
              onAnotarOrdeno();
            },
            icon: const Icon(Icons.water_drop_outlined),
            label: const Text('Anotar ordeño'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('qr_ficha_agregar_foto'),
            onPressed: () {
              Navigator.pop(ctx);
              onAgregarObservacion();
            },
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Agregar foto / observación'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('qr_ficha_ver_historial'),
            onPressed: () {
              Navigator.pop(ctx);
              onVerHistorial();
            },
            icon: const Icon(Icons.insights_outlined),
            label: const Text('Ver historial y producción individual'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              onVerQr();
            },
            icon: const Icon(Icons.qr_code_2_rounded),
            label: const Text('Ver / Imprimir QR del animal'),
          ),
        ],
      ),
    ),
  );
}
