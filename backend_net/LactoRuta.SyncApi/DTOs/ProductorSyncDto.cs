namespace LactoRuta.SyncApi.DTOs;

/// <summary>
/// DTO inmutable de sincronización para productores lecheros de Tarija.
/// </summary>
public record ProductorSyncDto(
    Guid Id,
    string CodigoProductor,
    string NombreCompleto,
    string Comunidad,
    string Telefono,
    long UpdatedAtMs,
    bool IsDeleted
);
