# Guía de Despliegue en Producción — LactoRuta Tarija (`LactoRuta.SyncApi`)

> **Estado actual:** El backend ASP.NET Core 9 (`backend_net/LactoRuta.SyncApi/`) y PostgreSQL 18 han sido verificados **únicamente en laboratorio local aislado** (Linux + socket Unix). **No existe un despliegue público HTTPS activo.**

## 1. Requisitos de infraestructura mínima

- Servidor Linux (Ubuntu 24.04 LTS o superior) o Windows Server con acceso HTTPS (puerto `443`).
- Dominio con certificado TLS válido (p. ej. Let's Encrypt gestionado por Caddy o Nginx).
- PostgreSQL 16 o 18 en red privada (puerto `5432` **nunca** expuesto a Internet).
- .NET 9 Runtime (`ASP.NET Core Runtime`).
- Disco con monitoreo y almacenamiento externo cifrado para respaldos diarios.

## 2. Variables de entorno obligatorias (nunca en Git)

```bash
export ASPNETCORE_ENVIRONMENT=Production
export ConnectionStrings__PostgreSql="Host=127.0.0.1;Port=5432;Database=lactoruta_central;Username=lactoruta_app;SSL Mode=Require"
export LACTORUTA_PG_PASSWORD="<secreto-largo-unico>"
export LegacyLab=false
```

- Con `ASPNETCORE_ENVIRONMENT=Production`, `Program.cs` **desactiva automáticamente Swagger, la política CORS abierta de laboratorio y los controladores heredados `LegacyLab`**.
- **Nota de CORS para clientes web:** si en el futuro se despliega un cliente web, añade una política CORS restringida exclusivamente al dominio HTTPS autorizado. La app móvil Android nativa no requiere CORS abierto.

## 3. Reverse proxy HTTPS recomendado (ejemplo Caddy)

```caddyfile
api.ejemplo-lactoruta.org {
    reverse_proxy 127.0.0.1:5050
    header Strict-Transport-Security "max-age=31536000; includeSubDomains"
    header X-Content-Type-Options "nosniff"
    header X-Frame-Options "DENY"
}
```

## 4. Verificación en la app móvil (`networkSecurityConfig`)

`mobile_app/android/app/src/main/res/xml/network_security_config.xml` exige **HTTPS por defecto** (`cleartextTrafficPermitted="false"`). HTTP solo se permite explícitamente para `127.0.0.1`, `localhost` y `10.0.2.2` en pruebas locales.

## 5. Respaldo y restauración

### PostgreSQL (servidor central)

```bash
# Respaldo consistente en formato custom comprimido
pg_dump -h 127.0.0.1 -U lactoruta_app -Fc -f "/respaldos/lactoruta_$(date +%Y%m%d).dump" lactoruta_central

# Restauración verificada en base limpia (no sobrescribir producción sin probar antes)
createdb -h 127.0.0.1 -U postgres lactoruta_restore_check
pg_restore -h 127.0.0.1 -U postgres -d lactoruta_restore_check "/respaldos/lactoruta_YYYYMMDD.dump"
```

### SQLite (teléfono Android — cambio o pérdida de equipo)

- Actualmente **no existe respaldo automático remoto de la base SQLite sin cuenta de sincronización**.
- Para usuarios **sin cuenta central**: exportar manualmente comprobantes PDF y recorridos (`Trabajo de campo → Exportar`), o copiar la base desde un respaldo local autorizado bajo supervisión técnica.
- Para usuarios **con cuenta de organización (`JornadaSync`)**: al vincular un nuevo teléfono con la misma cuenta, organización y finca autorizada, el intercambio `/api/v62` recupera las revisiones previamente confirmadas en PostgreSQL.
- Antes de migrar una copia SQLite en laboratorio: `LAB_RESPALDO=/ruta/copia.sqlite flutter test tool/migracion_copia_test.dart`.

## 6. Lista de verificación previa a producción pública

- [ ] Keystore Release privado custodiado (vigencia ≥ 25 años, respaldo cifrado fuera de Git).
- [ ] Dominio real con TLS 1.2/1.3 y renovación automática verificada.
- [ ] Rotación de credenciales y cuentas de usuario con tokens únicos de alta entropía.
- [ ] Respaldo diario `pg_dump` probado con restauración trimestral y alerta de fallo.
- [ ] Monitoreo de salud, espacio en disco, errores `5xx` y logs sin datos personales ni tokens.
- [ ] Piloto de campo de 7 días con productores reales y validación en 2+ Android físicos.
- [ ] Revisión legal de privacidad, retención de fotos/audios y autorización de cartografía MBTiles.
