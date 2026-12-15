using LactoRuta.SyncApi.Models;
using Microsoft.EntityFrameworkCore;

namespace LactoRuta.SyncApi.Data;

public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    public DbSet<EntregaLecheEntity> EntregasLeche => Set<EntregaLecheEntity>();
    public DbSet<ProductorEntity> Productores => Set<ProductorEntity>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<EntregaLecheEntity>(entity =>
        {
            entity.HasKey(e => e.Id);
            entity.HasIndex(e => e.UpdatedAtMs);
            entity.HasIndex(e => e.CodigoLote);
        });

        modelBuilder.Entity<ProductorEntity>(entity =>
        {
            entity.HasKey(p => p.Id);
            entity.HasIndex(p => p.UpdatedAtMs);
            entity.HasIndex(p => p.CodigoProductor);
        });
    }
}
