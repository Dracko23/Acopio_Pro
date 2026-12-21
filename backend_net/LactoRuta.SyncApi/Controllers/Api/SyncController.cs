using LactoRuta.SyncApi.DTOs;
using LactoRuta.SyncApi.Repositories;
using Microsoft.AspNetCore.Mvc;

namespace LactoRuta.SyncApi.Controllers.Api;

/// <summary>
/// Controlador delgado de sincronización bidireccional (sin acoplar DbContext).
/// Valida integridad básica de entrada y delega toda la lógica transaccional,
/// idempotencia por UUID y LWW en <see cref="ISyncRepository"/>.
/// </summary>
[ApiController]
[Route("api/sync")]
public class SyncController : ControllerBase
{
    private const int MaxBatchSize = 500;
    private readonly ISyncRepository _syncRepo;

    public SyncController(ISyncRepository syncRepo) => _syncRepo = syncRepo;

    /// <summary>
    /// Verificación rápida de conectividad y reloj Epoch UTC del servidor.
    /// </summary>
    [HttpGet("health")]
    public IActionResult Health() =>
        Ok(new
        {
            status = "ok",
            service = "LactoRuta.SyncApi",
            timestampServidorMs = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds()
        });

    /// <summary>
    /// PULL: Devuelve cambios de productores y entregas posteriores a <paramref name="since"/>.
    /// </summary>
    [HttpGet("pull")]
    public async Task<ActionResult<SyncPullResponseDto>> Pull([FromQuery] long since = 0)
    {
        if (since < 0)
        {
            return BadRequest(new { error = "El parámetro 'since' debe ser >= 0 (Epoch UTC ms)." });
        }

        var cambios = await _syncRepo.ObtenerCambiosDesdeAsync(since);
        return Ok(cambios);
    }

    /// <summary>
    /// PUSH: Recibe lotes del cliente móvil y aplica idempotencia por UUID + LWW.
    /// </summary>
    [HttpPost("push")]
    public async Task<ActionResult<SyncPushResponseDto>> Push([FromBody] SyncPushRequestDto? lote)
    {
        if (lote is null)
        {
            return BadRequest(new { error = "El cuerpo del lote PUSH es obligatorio." });
        }

        var totalEntregas = lote.Entregas?.Count ?? 0;
        var totalProductores = lote.Productores?.Count ?? 0;
        if (totalEntregas + totalProductores > MaxBatchSize)
        {
            return BadRequest(new { error = $"El lote excede el máximo permitido de {MaxBatchSize} registros." });
        }

        if (lote.Entregas is not null)
        {
            foreach (var entrega in lote.Entregas)
            {
                if (entrega.Id == Guid.Empty)
                    return BadRequest(new { error = "Cada entrega debe incluir un UUID v4 válido." });
                if (!entrega.IsDeleted && entrega.CantidadLitros < 0)
                    return BadRequest(new { error = $"CantidadLitros negativa inválida en lote {entrega.CodigoLote}." });
                if (entrega.UpdatedAtMs <= 0)
                    return BadRequest(new { error = $"UpdatedAtMs inválido en lote {entrega.CodigoLote}." });
            }
        }

        if (lote.Productores is not null)
        {
            foreach (var prod in lote.Productores)
            {
                if (prod.Id == Guid.Empty)
                    return BadRequest(new { error = "Cada productor debe incluir un UUID v4 válido." });
                if (prod.UpdatedAtMs <= 0)
                    return BadRequest(new { error = $"UpdatedAtMs inválido en productor {prod.NombreCompleto}." });
            }
        }

        var resultado = await _syncRepo.ProcesarLoteAsync(lote);
        return Ok(resultado);
    }
}
