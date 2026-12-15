using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace LactoRuta.SyncApi.Models;

/// <summary>
/// Entidad central de productor lechero de Tarija sincronizada desde campo.
/// </summary>
[Table("productores_sync")]
public class ProductorEntity
{
    [Key]
    public Guid Id { get; set; }

    [MaxLength(48)]
    public string CodigoProductor { get; set; } = string.Empty;

    [MaxLength(160)]
    public string NombreCompleto { get; set; } = string.Empty;

    [MaxLength(120)]
    public string Comunidad { get; set; } = string.Empty;

    [MaxLength(40)]
    public string Telefono { get; set; } = string.Empty;

    /// <summary>
    /// Marca de tiempo universal Epoch UTC en milisegundos para Last-Write-Wins (LWW).
    /// </summary>
    public long UpdatedAtMs { get; set; }

    /// <summary>
    /// Borrado lógico (Soft Delete) propagado en PUSH y PULL.
    /// </summary>
    public bool IsDeleted { get; set; }
}
