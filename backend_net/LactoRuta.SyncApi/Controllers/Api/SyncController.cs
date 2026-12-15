using LactoRuta.SyncApi.DTOs;
using LactoRuta.SyncApi.Repositories;
using Microsoft.AspNetCore.Mvc;

namespace LactoRuta.SyncApi.Controllers.Api;

/// <summary>
/// Controlador delgado de sincronización bidireccional (sin acoplar DbContext).
/// Toda la lógica transaccional, idempotencia y LWW vive en <see cref="ISyncRepository"/>.
/// </summary>
[ApiController]
[Route("api/sync")]
public class SyncController : ControllerBase
{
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
        var cambios = await _syncRepo.ObtenerCambiosDesdeAsync(since);
        return Ok(cambios);
    }

    /// <summary>
    /// PUSH: Recibe lotes del cliente móvil y aplica idempotencia por UUID + LWW.
    /// </summary>
    [HttpPost("push")]
    public async Task<ActionResult<SyncPushResponseDto>> Push([FromBody] SyncPushRequestDto lote)
    {
        var resultado = await _syncRepo.ProcesarLoteAsync(lote);
        return Ok(resultado);
    }
}
