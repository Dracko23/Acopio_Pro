namespace LactoRuta.SyncApi.DTOs;

/// <summary>
/// Respuesta de GET /api/sync/pull?since={sinceMs} con todos los cambios posteriores
/// a la marca Epoch UTC (incluyendo registros con IsDeleted = true).
/// </summary>
public record SyncPullResponseDto(
    List<ProductorSyncDto> Productores,
    List<EntregaSyncDto> Entregas,
    long TimestampServidorMs
);
