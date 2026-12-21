import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/services/medios_campo.dart';

/// Se ejecuta solo en el laboratorio Linux con FFmpeg y FFprobe disponibles.
void main() {
  test(
      'La copia comprimida se reproduce y omite los metadatos privados de origen',
      () async {
    final temp = await Directory.systemTemp.createTemp('video-v8-');
    addTearDown(() => temp.delete(recursive: true));
    final fuente = File('${temp.path}/ficticio.mp4');
    final r = await Process.run('ffmpeg', [
      '-nostdin',
      '-v',
      'error',
      '-f',
      'lavfi',
      '-i',
      'color=c=green:s=320x240:r=10:d=1',
      '-metadata',
      'title=PrivadoV8',
      '-metadata',
      'location=+00.000+000.000/',
      '-c:v',
      'libx264',
      '-threads',
      '1',
      fuente.path
    ]);
    expect(r.exitCode, 0, reason: r.stderr.toString());
    Future<String> etiquetas(File f) async {
      final s = await Process.run(
          'ffprobe', ['-v', 'error', '-show_format', '-of', 'json', f.path]);
      expect(s.exitCode, 0);
      return jsonEncode(jsonDecode(s.stdout as String)['format']['tags']);
    }

    expect(await etiquetas(fuente), contains('PrivadoV8'));
    expect(await etiquetas(fuente), contains('location'));
    final copia = await MediosCampo.comprimir(fuente);
    addTearDown(() => copia.parent.delete(recursive: true));
    expect(await copia.length(), inInclusiveRange(1, MediosCampo.limite));
    final valores = await etiquetas(copia);
    expect(valores, isNot(contains('PrivadoV8')));
    expect(valores, isNot(contains('location')));
    final abrir = await Process.run('ffmpeg',
        ['-nostdin', '-v', 'error', '-i', copia.path, '-f', 'null', '-']);
    expect(abrir.exitCode, 0);
    expect(await fuente.exists(), isTrue);
  });
}
