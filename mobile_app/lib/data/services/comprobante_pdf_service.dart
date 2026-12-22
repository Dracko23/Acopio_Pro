import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/models/entrega_con_calidad.dart';
import '../../domain/models/ganaderia_models.dart';

class ComprobantePdfService {
  /// Genera un estado de cuenta paginado para las fechas seleccionadas.
  Future<Uint8List> estadoCuenta(
      String desde, List<(String, String)> filas) async {
    final fuente =
        pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
    final pdf = pw.Document();
    pdf.addPage(pw.MultiPage(
        theme: pw.ThemeData.withFont(base: fuente),
        header: (_) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 20),
            child: pw.Text('LactoRuta Tarija · Estado de cuenta desde $desde',
                style: const pw.TextStyle(fontSize: 18))),
        build: (_) => [
              for (final f in filas)
                pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 6),
                    child: pw.Row(children: [
                      pw.Expanded(child: pw.Text(f.$1, maxLines: 4)),
                      pw.Text(f.$2)
                    ])),
              pw.Text(
                  'Resumen interno. Los márgenes son estimaciones según costos registrados.')
            ]));
    return pdf.save();
  }

  Future<Uint8List> arete(
    AnimalHatoModel animal, {
    String nombreFinca = 'Mi finca',
  }) async {
    final fuenteBase = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'),
    );
    final fuenteNegrita = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'),
    );
    final codigoQr = 'lr7/a/${animal.id}';
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        theme: pw.ThemeData.withFont(base: fuenteBase, bold: fuenteNegrita),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(18),
              decoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF17324A),
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(12)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'LACTORUTA TARIJA · ETIQUETA DE CORRAL',
                    style: const pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'Identificación del ganado · $nombreFinca',
                    style: const pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),
            pw.Center(
              child: pw.Container(
                width: 310,
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: PdfColors.white,
                  border: pw.Border.all(
                    color: const PdfColor.fromInt(0xFF17324A),
                    width: 2,
                  ),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      nombreFinca.toUpperCase(),
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColor.fromInt(0xFF5A6B75),
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      animal.codigoIdentificacion,
                      style: const pw.TextStyle(
                        fontSize: 26,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(0xFF17324A),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '${animal.nombre} · ${animal.raza}',
                      style: const pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 16),
                    // Margen silencioso blanco amplio para escaneo rápido en corral/brete.
                    pw.Container(
                      color: PdfColors.white,
                      padding: const pw.EdgeInsets.all(14),
                      child: pw.BarcodeWidget(
                        barcode: pw.Barcode.qrCode(),
                        data: codigoQr,
                        width: 175,
                        height: 175,
                        drawText: false,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      codigoQr,
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColor.fromInt(0xFF475569),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Estado: ${animal.estadoProductivo.etiqueta} · Uso interno de la finca',
                      style: const pw.TextStyle(
                        fontSize: 8.5,
                        color: PdfColor.fromInt(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            pw.Spacer(),
            pw.Text(
              'Sugerencia de campo: recorta por el borde azul y plastifica la etiqueta para uso resistente al agua en corral o sala de ordeño.',
              style: const pw.TextStyle(
                fontSize: 9,
                color: PdfColor.fromInt(0xFF5A6B75),
              ),
            ),
          ],
        ),
      ),
    );
    return pdf.save();
  }

  /// Genera una hoja A4 lista para imprimir con todos los códigos QR del hato
  /// (hasta 8 etiquetas recortables por página, con margen silencioso blanco).
  Future<Uint8List> hojaQrHato(
    List<AnimalHatoModel> animales, {
    required String nombreFinca,
  }) async {
    final fuenteBase = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'),
    );
    final fuenteNegrita = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'),
    );
    final pdf = pw.Document();
    const porPagina = 8;
    for (var inicio = 0; inicio < animales.length; inicio += porPagina) {
      final grupo = animales.skip(inicio).take(porPagina).toList();
      final pagina = (inicio ~/ porPagina) + 1;
      final totalPaginas = (animales.length / porPagina).ceil();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          theme: pw.ThemeData.withFont(base: fuenteBase, bold: fuenteNegrita),
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'LACTORUTA TARIJA · HOJA QR DEL HATO ($nombreFinca)',
                    style: const pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromInt(0xFF17324A),
                    ),
                  ),
                  pw.Text(
                    'Página $pagina de $totalPaginas',
                    style: const pw.TextStyle(
                      fontSize: 9,
                      color: PdfColor.fromInt(0xFF64748B),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Expanded(
                child: pw.Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final a in grupo)
                      pw.Container(
                        width: 264,
                        height: 180,
                        padding: const pw.EdgeInsets.all(10),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.white,
                          border: pw.Border.all(
                            color: const PdfColor.fromInt(0xFF94A3B8),
                            width: 1,
                          ),
                          borderRadius:
                              const pw.BorderRadius.all(pw.Radius.circular(8)),
                        ),
                        child: pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.center,
                          children: [
                            pw.Container(
                              color: PdfColors.white,
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.BarcodeWidget(
                                barcode: pw.Barcode.qrCode(),
                                data: 'lr7/a/${a.id}',
                                width: 108,
                                height: 108,
                                drawText: false,
                              ),
                            ),
                            pw.SizedBox(width: 8),
                            pw.Expanded(
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                mainAxisAlignment: pw.MainAxisAlignment.center,
                                children: [
                                  pw.Text(
                                    a.codigoIdentificacion,
                                    style: const pw.TextStyle(
                                      fontSize: 15,
                                      fontWeight: pw.FontWeight.bold,
                                      color: PdfColor.fromInt(0xFF17324A),
                                    ),
                                  ),
                                  pw.SizedBox(height: 3),
                                  pw.Text(
                                    a.nombre,
                                    style: const pw.TextStyle(
                                      fontSize: 11,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                  pw.Text(
                                    a.raza,
                                    style: const pw.TextStyle(
                                      fontSize: 9,
                                      color: PdfColor.fromInt(0xFF475569),
                                    ),
                                  ),
                                  pw.SizedBox(height: 4),
                                  pw.Text(
                                    nombreFinca,
                                    style: const pw.TextStyle(
                                      fontSize: 8.5,
                                      color: PdfColor.fromInt(0xFF64748B),
                                    ),
                                  ),
                                  pw.SizedBox(height: 4),
                                  pw.Text(
                                    'lr7/a/${a.id}',
                                    maxLines: 2,
                                    style: const pw.TextStyle(
                                      fontSize: 7,
                                      color: PdfColor.fromInt(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return pdf.save();
  }

  Future<Uint8List> generarBoletaAcopio(
    EntregaConCalidad entrega, {
    required String nombreFinca,
  }) async {
    final codigo = _codigoLocal(entrega.id, entrega.codigoLoteTrazabilidad);
    return _crearDocumento(
      titulo: 'Comprobante de acopio de leche',
      subtitulo: 'Registro interno de recepción',
      codigo: codigo,
      claveQr: 'r/${entrega.id}',
      filas: [
        (
          'Finca / productor',
          nombreFinca == entrega.productorNombre
              ? nombreFinca
              : '$nombreFinca · ${entrega.productorNombre}'
        ),
        ('Comunidad', entrega.comunidad),
        ('Lote', entrega.codigoLoteTrazabilidad),
        (
          'Fecha',
          DateFormat('dd/MM/yyyy HH:mm').format(
            entrega.fechaHoraEntrega.toLocal(),
          )
        ),
        ('Cantidad recibida', '${entrega.cantidadLitros.toStringAsFixed(1)} L'),
        (
          'Temperatura',
          '${entrega.controlCalidad.temperaturaCelsius.toStringAsFixed(1)} °C'
        ),
        (
          'Prueba de alcohol',
          entrega.controlCalidad.pruebaAlcoholAprobada
              ? 'Aprobada'
              : 'No aprobada'
        ),
        ('Aceptados', '${entrega.litrosAceptados} L'),
        ('Rechazados', '${entrega.rechazoTotal} L'),
        if (entrega.rechazoTotal > 0)
          ('Motivo', entrega.controlCalidad.motivoRechazo ?? 'Sin detalle'),
        ('Estado', entrega.estadoOperativo.etiqueta),
      ],
      nota:
          'Comprobante interno de operación. No es factura fiscal ni sustituye documentos emitidos por SIAT/SIN.',
    );
  }

  Future<Uint8List> generarBoletaQueseria(
    ElaboracionQueseriaModel lote, {
    required String nombreFinca,
  }) async {
    final codigo = _codigoLocal(lote.id, lote.producto.codigo);
    return _crearDocumento(
      titulo: 'Boleta de lote de quesería',
      subtitulo: 'Registro interno de producción y venta estimada',
      codigo: codigo,
      claveQr: 'l/${lote.id}',
      filas: [
        ('Finca / taller', nombreFinca),
        ('Producto', lote.producto.etiqueta),
        ('Lote', lote.id),
        (
          'Fecha',
          DateFormat('dd/MM/yyyy HH:mm').format(lote.fechaUtc.toLocal())
        ),
        ('Leche utilizada', '${lote.litrosLecheUsados.toStringAsFixed(1)} L'),
        (
          'Cantidad vendible',
          '${lote.cantidadVendible.toStringAsFixed(2)} ${lote.unidad}'
        ),
        (
          'Precio de venta',
          'Bs ${lote.precioVentaUnitarioBs.toStringAsFixed(2)}/${lote.unidad}'
        ),
        ('Ingreso estimado', 'Bs ${lote.ingresoEstimadoBs.toStringAsFixed(2)}'),
        ('Costo total', 'Bs ${lote.costoTotalBs.toStringAsFixed(2)}'),
        (
          'Resultado del lote',
          'Bs ${lote.margenEstimadoBs.toStringAsFixed(2)}'
        ),
      ],
      nota:
          'Boleta interna de producción y venta estimada. No es factura fiscal ni sustituye documentos emitidos por SIAT/SIN.',
    );
  }

  Future<void> imprimir(Uint8List bytes,
      {required String nombreArchivo}) async {
    await Printing.layoutPdf(
      name: nombreArchivo,
      onLayout: (_) async => bytes,
    );
  }

  Future<void> guardarOCompartir(
    Uint8List bytes, {
    required String nombreArchivo,
  }) =>
      Printing.sharePdf(bytes: bytes, filename: nombreArchivo);

  Future<Uint8List> _crearDocumento({
    required String titulo,
    required String subtitulo,
    required String codigo,
    required String claveQr,
    required List<(String, String)> filas,
    required String nota,
  }) async {
    final fuenteBase = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'),
    );
    final fuenteNegrita = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'),
    );
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(38),
        theme: pw.ThemeData.withFont(
          base: fuenteBase,
          bold: fuenteNegrita,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF17324A),
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(12)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'LACTORUTA TARIJA',
                    style: const pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  pw.SizedBox(height: 12),
                  pw.Text(
                    titulo,
                    style: const pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 21,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    subtitulo,
                    style: const pw.TextStyle(
                      color: PdfColor.fromInt(0xFFE4EAF0),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),
            for (final fila in filas)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 9),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: PdfColor.fromInt(0xFFE3E8E4)),
                  ),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.SizedBox(
                      width: 155,
                      child: pw.Text(
                        fila.$1,
                        style: const pw.TextStyle(
                          color: PdfColor.fromInt(0xFF5A6B75),
                          fontSize: 10,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Text(
                        fila.$2,
                        style: const pw.TextStyle(
                          color: PdfColor.fromInt(0xFF25333B),
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            pw.Spacer(),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFFF6F8F6),
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Text(
                nota,
                style: const pw.TextStyle(
                  color: PdfColor.fromInt(0xFF5A6B75),
                  fontSize: 9,
                ),
              ),
            ),
            pw.SizedBox(height: 12),
            pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: 'lr7/$claveQr',
                width: 58,
                height: 58),
            pw.SizedBox(height: 6),
            pw.Text(
              'Código de verificación local: $codigo',
              style: const pw.TextStyle(
                color: PdfColor.fromInt(0xFF5A6B75),
                fontSize: 8,
              ),
            ),
          ],
        ),
      ),
    );
    return pdf.save();
  }

  String _codigoLocal(String id, String ref) {
    final safeId = id.replaceAll('-', '').toUpperCase();
    final prefix = safeId.substring(0, math.min(8, safeId.length));
    return 'LR-$prefix-${ref.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase()}';
  }
}
