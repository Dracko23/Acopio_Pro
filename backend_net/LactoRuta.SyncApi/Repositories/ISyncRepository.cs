using LactoRuta.SyncApi.DTOs;

namespace LactoRuta.SyncApi.Repositories;

/// <summary>
/// Contrato de repositorio de sincronización bidireccional (PULL/PUSH) con
/// idempotencia por UUID y resolución Last-Write-Wins (LWW) en Epoch UTC ms.
/// </summary>
public interface ISyncRepository
{
    Task<SyncPullResponseDto> ObtenerCambiosDesdeAsync(long sinceMs);

    Task<SyncPushResponseDto> ProcesarLoteAsync(SyncPushRequestDto lote);
}
