# Política de Seguridad — LactoRuta Tarija

Esta es la **fuente única** de la política de seguridad del repositorio (`docs/SECURITY.md` enlaza aquí).

## 1. Controles realmente implementados

| Área | Control verificado en el repositorio | Archivo / referencia |
|---|---|---|
| **Autenticación API** | `/api/v62/*` exige token Bearer validado con SHA-256 en tiempo constante. `LegacyLab` (sin auth) está desactivado salvo `IsDevelopment() && LegacyLab=true`. | `backend_net/LactoRuta.SyncApi/JornadaApi.cs`, `Program.cs` |
| **Autorización multi-ámbito** | Validación estricta de `org`, `farm`, `user` y rol en servidor (`401` sin sesión válida, `403` cruce de ámbito/permiso, `409` revisión desfasada o estado inválido). | `JornadaApi.cs`, `RedCampo.cs` |
| **Denegación por defecto (cliente)** | `MainShellScreen._productorRestringidoPara` y `_ambitoAutorizado` devuelven `''` cuando falta `productorId` o el rol remoto es desconocido. Se eliminó el fallback `productores.first.id`. | `main_shell_screen.dart`, `gestion_ganadera_bloc.dart` |
| **Aislamiento en PDFs y consultas** | `_abrirBoletaEntrega` valida propiedad; `ResumenFinca` (`LactoIA`, `PanelV9`) filtra cada colección por `finca` exacta. | `main_shell_screen.dart`, `lacto_ia.dart` |
| **Red y TLS** | `network_security_config.xml` define `cleartextTrafficPermitted="false"` por defecto. HTTP permitido solo en `127.0.0.1`, `localhost` y `10.0.2.2`. | `mobile_app/android/app/src/main/res/xml/network_security_config.xml` |
| **Firma y R8** | `build.gradle.kts` exige `android/key.properties` válido y bloquea firmar Release con Debug. `isMinifyEnabled = true` e `isShrinkResources = true`. | `mobile_app/android/app/build.gradle.kts`, `mobile_app/tool/distribucion09.py` |
| **Protección de secretos** | `.gitignore` excluye `key.properties`, `*.jks`, `*.keystore`, `*.p12`, `.env*`, `*.sqlite*`, `*.db`, `*.dump`, `*.apk`, `*.aab`, `mapping.txt`, `*.bundle`, `*.tar.gz`. Auditoría histórica sin keystores ni `.env`. | `.gitignore` |
| **Privacidad de LactoIA** | 100 % local, sin envío externo ni ejecución SQL arbitraria; confirmación humana obligatoria para cualquier escritura. | `lacto_ia.dart`, `lacto_ia_screen.dart` |
| **Exposición mínima en Android** | `FileProvider` y `AvisoCampo` marcados `android:exported="false"`. Permisos solicitados bajo demanda. | `AndroidManifest.xml` |
| **Integridad SQLite** | `PRAGMA foreign_keys = ON`, consultas parametrizadas, migraciones idempotentes `v2→v5` con `integrity_check = ok` y rollback transaccional probado. | `app_database.dart`, `v83_cierre_test.dart` |

## 2. Riesgos abiertos antes de producción pública

1. **Cifrado en reposo SQLite:** actualmente depende del sandbox privado de Android (sin SQLCipher).
2. **Sin keystore Release privado:** falta generar `lactoruta-release.jks` fuera del repositorio (vigencia ≥ 25 años) y `mobile_app/android/key.properties`.
3. **Despliegue HTTPS público:** `LactoRuta.SyncApi` y PostgreSQL 18 solo están probados en laboratorio aislado.
4. **Auditoría en dispositivo físico:** verificar con `adb logcat` que no se impriman tokens, referencias privadas ni coordenadas exactas.
5. **Dependencias:** revisar periódicamente con `flutter pub outdated` y `dotnet list package --vulnerable`.

## 3. Reporte responsable

No publiques contraseñas, archivos `.jks`, `key.properties`, `mapping.txt`, bases `.sqlite` ni capturas con datos personales reales en *Issues* o *Pull Requests*. Reporta cualquier vulnerabilidad en privado al coordinador del equipo (`@Dracko23`).
