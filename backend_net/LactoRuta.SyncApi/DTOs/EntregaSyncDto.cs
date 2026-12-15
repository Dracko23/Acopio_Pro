namespace LactoRuta.SyncApi.DTOs;

/// <summary>
/// DTO inmutable de sincronización para entregas de leche cruda.
/// </summary>
public record EntregaSyncDto(
    Guid Id,
    string CodigoLote,
    string ProductorId,
    string ProductorNombre,
    string Comunidad,
    double CantidadLitros,
    double TemperaturaCelsius,
    string TipoEnvase,
    string EstadoOperativo,
    long UpdatedAtMs,
    bool IsDeleted
);
