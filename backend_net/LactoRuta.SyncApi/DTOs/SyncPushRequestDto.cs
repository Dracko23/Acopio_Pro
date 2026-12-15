namespace LactoRuta.SyncApi.DTOs;

/// <summary>
/// Lote de registros locales enviado desde Flutter en POST /api/sync/push.
/// </summary>
public record SyncPushRequestDto(
    List<ProductorSyncDto>? Productores,
    List<EntregaSyncDto>? Entregas
);
