using LactoRuta.SyncApi.Data;
using LactoRuta.SyncApi.DTOs;
using LactoRuta.SyncApi.Models;
using Microsoft.EntityFrameworkCore;

namespace LactoRuta.SyncApi.Repositories;

/// <summary>
/// Repositorio transaccional de sincronización con idempotencia por UUID v4,
/// resolución Last-Write-Wins (LWW) usando UpdatedAtMs (Epoch UTC ms) y
/// propagación de borrado lógico (IsDeleted).
/// </summary>
public class SyncRepository : ISyncRepository
{
    private readonly ApplicationDbContext _context;

    public SyncRepository(ApplicationDbContext context) => _context = context;

    /// <summary>
    /// PULL: Devuelve todos los cambios ocurridos después de <paramref name="sinceMs"/>
    /// (incluyendo IsDeleted = true para propagar borrados lógicos al cliente).
    /// </summary>
    public async Task<SyncPullResponseDto> ObtenerCambiosDesdeAsync(long sinceMs)
    {
        var productores = await _context.Productores
            .AsNoTracking()
            .Where(p => p.UpdatedAtMs > sinceMs)
            .OrderBy(p => p.UpdatedAtMs)
            .Select(p => new ProductorSyncDto(
                p.Id,
                p.CodigoProductor,
                p.NombreCompleto,
                p.Comunidad,
                p.Telefono,
                p.UpdatedAtMs,
                p.IsDeleted))
            .ToListAsync();

        var entregas = await _context.EntregasLeche
            .AsNoTracking()
            .Where(e => e.UpdatedAtMs > sinceMs)
            .OrderBy(e => e.UpdatedAtMs)
            .Select(e => new EntregaSyncDto(
                e.Id,
                e.CodigoLote,
                e.ProductorId,
                e.ProductorNombre,
                e.Comunidad,
                e.CantidadLitros,
                e.TemperaturaCelsius,
                e.TipoEnvase,
                e.EstadoOperativo,
                e.UpdatedAtMs,
                e.IsDeleted))
            .ToListAsync();

        var timestampServidorMs = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
        return new SyncPullResponseDto(productores, entregas, timestampServidorMs);
    }

    /// <summary>
    /// PUSH: Procesa un lote de productores y entregas dentro de una transacción
    /// atómica garantizando idempotencia por UUID y resolución LWW.
    /// </summary>
    public async Task<SyncPushResponseDto> ProcesarLoteAsync(SyncPushRequestDto lote)
    {
        int insertados = 0;
        int actualizados = 0;
        int conflictosServidorGana = 0;

        await using var tx = await _context.Database.BeginTransactionAsync();

        if (lote.Productores is { Count: > 0 })
        {
            foreach (var dto in lote.Productores)
            {
                var existente = await _context.Productores
                    .FirstOrDefaultAsync(p => p.Id == dto.Id);

                if (existente is null)
                {
                    // Si el cliente lo creó y eliminó offline antes de subir, se omite
                    if (dto.IsDeleted) continue;

                    _context.Productores.Add(new ProductorEntity
                    {
                        Id = dto.Id,
                        CodigoProductor = dto.CodigoProductor,
                        NombreCompleto = dto.NombreCompleto,
                        Comunidad = dto.Comunidad,
                        Telefono = dto.Telefono,
                        UpdatedAtMs = dto.UpdatedAtMs,
                        IsDeleted = false
                    });
                    insertados++;
                }
                else
                {
                    if (dto.UpdatedAtMs > existente.UpdatedAtMs)
                    {
                        existente.CodigoProductor = dto.CodigoProductor;
                        existente.NombreCompleto = dto.NombreCompleto;
                        existente.Comunidad = dto.Comunidad;
                        existente.Telefono = dto.Telefono;
                        existente.UpdatedAtMs = dto.UpdatedAtMs;
                        existente.IsDeleted = dto.IsDeleted;
                        actualizados++;
                    }
                    else
                    {
                        conflictosServidorGana++;
                    }
                }
            }
        }

        if (lote.Entregas is { Count: > 0 })
        {
            foreach (var dto in lote.Entregas)
            {
                var existente = await _context.EntregasLeche
                    .FirstOrDefaultAsync(e => e.Id == dto.Id);

                if (existente is null)
                {
                    // Si el cliente lo creó y eliminó offline antes de subir, se omite
                    if (dto.IsDeleted) continue;

                    _context.EntregasLeche.Add(new EntregaLecheEntity
                    {
                        Id = dto.Id,
                        CodigoLote = dto.CodigoLote,
                        ProductorId = dto.ProductorId,
                        ProductorNombre = dto.ProductorNombre,
                        Comunidad = dto.Comunidad,
                        CantidadLitros = dto.CantidadLitros,
                        TemperaturaCelsius = dto.TemperaturaCelsius,
                        TipoEnvase = dto.TipoEnvase,
                        EstadoOperativo = dto.EstadoOperativo,
                        UpdatedAtMs = dto.UpdatedAtMs,
                        IsDeleted = false
                    });
                    insertados++;
                }
                else
                {
                    if (dto.UpdatedAtMs > existente.UpdatedAtMs)
                    {
                        existente.CodigoLote = dto.CodigoLote;
                        existente.ProductorId = dto.ProductorId;
                        existente.ProductorNombre = dto.ProductorNombre;
                        existente.Comunidad = dto.Comunidad;
                        existente.CantidadLitros = dto.CantidadLitros;
                        existente.TemperaturaCelsius = dto.TemperaturaCelsius;
                        existente.TipoEnvase = dto.TipoEnvase;
                        existente.EstadoOperativo = dto.EstadoOperativo;
                        existente.UpdatedAtMs = dto.UpdatedAtMs;
                        existente.IsDeleted = dto.IsDeleted;
                        actualizados++;
                    }
                    else
                    {
                        conflictosServidorGana++;
                    }
                }
            }
        }

        await _context.SaveChangesAsync();
        await tx.CommitAsync();

        return new SyncPushResponseDto(
            insertados,
            actualizados,
            conflictosServidorGana,
            DateTimeOffset.UtcNow.ToUnixTimeMilliseconds());
    }
}
