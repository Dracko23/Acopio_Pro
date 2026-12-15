using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace LactoRuta.SyncApi.Models;

/// <summary>
/// Entidad central de entrega de leche cruda para LactoRuta 
/// Tarija (Nodo 1/2).
/// La clave primaria (Id) se genera offline en 
/// Flutter como UUID v4 para evitar
/// colisiones y garantizar idempotencia en reintentos de red.
/// </summary>
[Table("entregas_leche_sync")]
public class EntregaLecheEntity
{
    [Key]
    public Guid Id { get; set; }

    [MaxLength(64)]
    public string CodigoLote { get; set; } = string.Empty;

    [MaxLength(64)]
    public string ProductorId { get; set; } = string.Empty;

    [MaxLength(160)]
    public string ProductorNombre { get; set; } = string.Empty;

    [MaxLength(120)]
    public string Comunidad { get; set; } = string.Empty;

    public double CantidadLitros { get; set; }

    public double TemperaturaCelsius { get; set; }

    [MaxLength(100)]
    public string TipoEnvase { get; set; } = string.Empty;

    [MaxLength(40)]
    public string EstadoOperativo { get; set; } = "REGISTRADA";

    /// <summary>
    /// Marca de tiempo universal Epoch UTC en milisegundos para Last-Write-Wins (LWW).
    /// </summary>
    public long UpdatedAtMs { get; set; }

    /// <summary>
    /// Borrado lógico (Soft Delete) propagado en PUSH y PULL.
    /// </summary>
    public bool IsDeleted { get; set; }
}
