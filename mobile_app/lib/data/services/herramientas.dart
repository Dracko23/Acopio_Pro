import 'dart:async';
import 'package:flutter/services.dart';

class Herramientas {
  static const canal = MethodChannel('lactoruta/herramientas');
  static Future<T?> pedir<T>(String nombre, [Object? argumento]) =>
      canal.invokeMethod<T>(nombre, argumento);
  static Future<bool> permiso(String tipo) async =>
      (await pedir<bool>('autorizar', tipo)) == true;
  static Future<String> permisoEstado(String tipo) async {
    try {
      return await pedir<String>('permisoEstado', tipo) ?? 'denegado';
    } catch (_) {
      return 'denegado';
    }
  }

  static Future<bool> abrirAjustes() async {
    try {
      return (await pedir<bool>('abrirAjustes')) == true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> abrirUbicacion() async {
    try {
      return (await pedir<bool>('abrirUbicacion')) == true;
    } catch (_) {
      return false;
    }
  }
  static Future<Map<String, bool>> capacidades() async {
    try {
      return await canal.invokeMapMethod<String, bool>('capacidades') ?? {};
    } on MissingPluginException {
      return const {};
    } on PlatformException {
      return const {};
    }
  }

  static Future<void> detener(String que) async {
    try {
      await pedir<void>(que);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}
