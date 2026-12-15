import 'estado_sincronizacion.dart';

/// Estado granular de sincronización offline-first (Actividad 7).
///
/// Se almacena en Drift mediante `intEnum<SyncStatus>()`:
/// - `0`: `synced` (confirmado con el servidor central)
/// - `1`: `pendingInsert` (creado offline con UUID v4)
/// - `2`: `pendingUpdate` (modificado offline tras haberse sincronizado)
/// - `3`: `pendingDelete` (borrado lógico `isDeleted = true` pendiente de PUSH)
enum SyncStatus {
  synced,
  pendingInsert,
  pendingUpdate,
  pendingDelete;

  bool get estaSincronizado => this == SyncStatus.synced;

  EstadoSincronizacion toEstadoSincronizacion() => estaSincronizado
      ? EstadoSincronizacion.sincronizado
      : EstadoSincronizacion.pendiente;
}
