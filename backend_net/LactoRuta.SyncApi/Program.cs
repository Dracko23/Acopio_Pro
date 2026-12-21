using LactoRuta.SyncApi.Data;
using LactoRuta.SyncApi.Repositories;
using Microsoft.EntityFrameworkCore;
using Microsoft.OpenApi.Models;

var builder = WebApplication.CreateBuilder(args);

// Proveedor de base de datos central configurable (PostgreSql por defecto o SqlServer)
var provider = builder.Configuration["DatabaseProvider"] ?? "PostgreSql";
builder.Services.AddDbContext<ApplicationDbContext>(options =>
{
    if (provider.Equals("SqlServer", StringComparison.OrdinalIgnoreCase))
    {
        var sqlServerConn = builder.Configuration.GetConnectionString("SqlServer")
            ?? throw new InvalidOperationException("Falta ConnectionStrings:SqlServer en appsettings.json.");
        options.UseSqlServer(sqlServerConn);
    }
    else
    {
        var postgresConn = builder.Configuration.GetConnectionString("PostgreSql")
            ?? throw new InvalidOperationException("Falta ConnectionStrings:PostgreSql en appsettings.json o variable de entorno.");
        var envPass = Environment.GetEnvironmentVariable("LACTORUTA_PG_PASSWORD");
        if (!string.IsNullOrWhiteSpace(envPass) &&
            !postgresConn.Contains("Password=", StringComparison.OrdinalIgnoreCase))
        {
            postgresConn = $"{postgresConn.TrimEnd(';')};Password={envPass}";
        }
        options.UseNpgsql(postgresConn);
    }
});

// Inyección de dependencias estricta: SyncController solo depende de ISyncRepository
builder.Services.AddScoped<ISyncRepository, SyncRepository>();

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "LactoRuta Tarija — Sync Web API (Actividad 7)",
        Version = "v1",
        Description = "Nodo intermediario ASP.NET Core Offline-First (UUID v4, Epoch UTC LWW y Soft Delete)."
    });
});

// CORS abierto para pruebas locales con emulador Android (10.0.2.2) y red LAN
builder.Services.AddCors(options =>
{
    options.AddPolicy("LocalSyncPolicy", policy =>
        policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod());
});

var app = builder.Build();

// Auto-creación limpia de tablas al iniciar en entorno local / Windows
using (var scope = app.Services.CreateScope())
{
    var logger = scope.ServiceProvider.GetRequiredService<ILogger<Program>>();
    var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
    try
    {
        db.Database.EnsureCreated();
        logger.LogInformation("Base de datos central ({Provider}) verificada correctamente.", provider);
    }
    catch (Exception ex)
    {
        logger.LogWarning(ex,
            "No se pudo conectar con {Provider} al arrancar. Verifica cadena de conexión en appsettings.json.",
            provider);
    }
}

// Swagger habilitado en entorno local para pruebas de Idempotencia y LWW
if(app.Environment.IsDevelopment()){
app.UseSwagger();
app.UseSwaggerUI(c =>
{
    c.SwaggerEndpoint("/swagger/v1/swagger.json", "LactoRuta SyncApi v1");
    c.RoutePrefix = "swagger";
});

app.UseCors("LocalSyncPolicy");
}
app.MapJornada();
// El protocolo histórico no autentica usuarios. Solo se habilita en un laboratorio local explícito.
if (app.Environment.IsDevelopment() && app.Configuration.GetValue<bool>("LegacyLab")) app.MapControllers();

app.Run();
