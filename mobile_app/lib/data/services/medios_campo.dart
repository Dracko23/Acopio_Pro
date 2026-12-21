import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'captura_campo.dart';

/// Las copias para compartir nunca conservan el nombre ni los metadatos de origen.
class MediosCampo {
  static const segundos =
      int.fromEnvironment('VIDEO_SEGUNDOS', defaultValue: 30);
  static const limite =
      int.fromEnvironment('VIDEO_BYTES', defaultValue: 12582912);
  static Future<File?> elegir(bool video) async {
    final r = await Process.run('zenity', [
      '--file-selection',
      '--title=Elegir ${video ? 'video' : 'foto'}',
      video
          ? '--file-filter=Videos | *.mp4 *.mov *.mkv *.webm'
          : '--file-filter=Fotos | *.jpg *.png *.jpeg *.JPG *.webp'
    ]);
    if (r.exitCode == 1) return null;
    if (r.exitCode != 0) {
      throw const FormatException('No se pudo abrir el selector de archivos.');
    }
    return File((r.stdout as String).trim());
  }

  static Future<Uint8List?> fotoLinux() async {
    final f = await elegir(false);
    if (f == null) return null;
    if (await f.length() > 20000000) {
      throw const FormatException('La imagen supera los 20 MB.');
    }
    return compute(limpiarFoto, await f.readAsBytes());
  }

  static Uint8List limpiarFoto(Uint8List bytes) {
    final decoder = img.findDecoderForData(bytes);
    final info = decoder?.startDecode(bytes);
    if (info == null || info.width * info.height > 32000000) {
      throw const FormatException('Usa una foto de menor tamaño.');
    }
    var imagen = img.bakeOrientation(decoder!.decodeFrame(0)!);
    if (imagen.width > 1500 || imagen.height > 1500) {
      imagen = img.copyResize(imagen,
          width: imagen.width >= imagen.height ? 1500 : null,
          height: imagen.height > imagen.width ? 1500 : null);
    }
    imagen.exif = img.ExifData();
    imagen.iccProfile = null;
    imagen.textData = null;
    return img.encodeJpg(imagen, quality: 80);
  }

  static Future<File?> video(bool archivo) async {
    if (Platform.isLinux) {
      final f = await elegir(true);
      return f == null ? null : comprimir(f);
    }
    final ruta = await CapturaCampo.canal.invokeMethod<String>('video', {
      'archivo': archivo,
      'segundos': segundos,
      'limite': limite
    }).timeout(const Duration(minutes: 4));
    return ruta == null ? null : File(ruta);
  }

  static Future<File> comprimir(File f) async {
    final dir = await Directory.systemTemp.createTemp('clip-');
    try {
      final dest = File('${dir.path}/limpio.mp4');
      final r = await Process.run('ffmpeg', [
        '-nostdin',
        '-loglevel',
        'error',
        '-protocol_whitelist',
        'file',
        '-i',
        f.path,
        '-t',
        '$segundos',
        '-map',
        '0:v:0',
        '-map',
        '0:a:0?',
        '-map_metadata',
        '-1',
        '-map_chapters',
        '-1',
        '-vf',
        "scale=w='min(720,iw)':h='min(960,ih)':force_original_aspect_ratio=decrease:force_divisible_by=2",
        '-c:v',
        'libx264',
        '-pix_fmt',
        'yuv420p',
        '-preset',
        'veryfast',
        '-crf',
        '27',
        '-c:a',
        'aac',
        '-b:a',
        '96k',
        '-movflags',
        '+faststart',
        dest.path
      ]);
      if (r.exitCode != 0 || await dest.length() > limite) {
        throw const FormatException('Usa un video más corto o en formato MP4.');
      }
      return dest;
    } catch (_) {
      await dir.delete(recursive: true);
      rethrow;
    }
  }
}
