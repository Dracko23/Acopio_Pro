namespace LactoRuta.SyncApi.DTOs;

/// <summary>
/// Resultado auditable del procesamiento idempotente + LWW en POST /api/sync/push.
/// </summary>
public record SyncPushResponseDto(
    int Insertados,
    int Actualizados,
    int ConflictosServidorGana,
    long TimestampServidorMs
);
