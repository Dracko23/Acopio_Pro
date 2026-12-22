# Reporte Definitivo de Publicación — LactoRuta Tarija V1.0 (`v1.0.0-rc.1`)

**Fecha de publicación:** 21 de diciembre de 2026  
**Nota de integridad de rama:** Este reporte se genera *después* de fusionar `PR #14`, aprobar CI en `main` y publicar la Release `v1.0.0-rc.1`, por lo que se conserva sin alterar el commit etiquetado `8eb4e60` en `main`.

## 1. Enlaces oficiales verificados (`HTTP 200`)

- **Repositorio:** https://github.com/Dracko23/Acopio_Pro (público, descripción y 14 *topics* aplicados)
- **Rama `develop`:** https://github.com/Dracko23/Acopio_Pro/tree/develop (`26f265a`)
- **Rama `main`:** https://github.com/Dracko23/Acopio_Pro/tree/main (`8eb4e60`)
- **PR #13 (`local/v9-lactoruta → develop`):** https://github.com/Dracko23/Acopio_Pro/pull/13 (fusionado)
- **PR #14 (`develop → main`):** https://github.com/Dracko23/Acopio_Pro/pull/14 (fusionado)
- **GitHub Release (`prerelease`):** https://github.com/Dracko23/Acopio_Pro/releases/tag/v1.0.0-rc.1
- **APK disponible (`Debug`):** https://github.com/Dracko23/Acopio_Pro/releases/download/v1.0.0-rc.1/app-debug.apk
- **Checksum `SHA256SUMS.txt`:** https://github.com/Dracko23/Acopio_Pro/releases/download/v1.0.0-rc.1/SHA256SUMS.txt
- **Memoria final (`PDF`):** https://github.com/Dracko23/Acopio_Pro/releases/download/v1.0.0-rc.1/MemoriaProyecto_LactoRuta_Tarija.pdf
- **Memoria editable (`DOCX` / `DOC`):** https://github.com/Dracko23/Acopio_Pro/releases/download/v1.0.0-rc.1/MemoriaProyecto_LactoRuta_Tarija.docx · https://github.com/Dracko23/Acopio_Pro/releases/download/v1.0.0-rc.1/MemoriaProyecto_LactoRuta_Tarija.doc
- **Banner y capturas verificados (`HTTP 200`):** `docs/assets/banner_lactoruta.svg`, `docs/capturas/v90/despues/hoy.png`

## 2. Commits creados en `v1.0.0-rc.1`

| Hash | Mensaje |
|---|---|
| `1569d73` | `feat(mobile): add La jornada UX, LactoIA offline, PanelV9, BitacoraV9, soil and ERA5 climate` |
| `48d5a17` | `fix(navigation): connect LactoIA, PanelV9, CentroAvisos and SimuladorCampo to MainShellScreen` |
| `7f505ee` | `test(qa): add V9 LactoIA, avisos, panel and climate tests with CapturaCampo fix` |
| `76ce6e4` | `docs(project): finalize V1.0 specs, 24 diagrams, 4 BPMN, captures, matrices and 70 defense Qs` |
| `fff57da` | `docs(readme): redesign project landing page with SVG banner and root governance docs` |
| `991fd7b` | `ci(github): add Flutter/.NET validation workflow, issue/PR templates and harden .gitignore` |
| `26f265a` | `Merge pull request #13 from Dracko23/local/v9-lactoruta` (`develop`) |
| `8eb4e60` | `Merge pull request #14 from Dracko23/develop` (`main`, tag **`v1.0.0-rc.1`**) |

## 3. Resultados de CI y pruebas

- **GitHub Actions (`CI — Flutter & .NET`):**
  - `PR #13`: `Docs & Hygiene Check` (`5s`), `.NET 9 Release Build` (`30s`), `Flutter Analyze & Test` (`2m32s`) — **3/3 aprobados**.
  - `develop` (`26f265a`): **✓ aprobado (`2m19s`)**.
  - `PR #14`: **6/6 checks aprobados** (`push` y `pull_request`).
  - `main` (`8eb4e60`): **✓ aprobado (`2m42s`)**.
- **Suite local:** `flutter analyze` `0` incidencias, **`105/105`** pruebas Flutter (**`52,3 %`** LCOV), integración Linux `+1`, `3/3` migraciones sobre copias temporales, `dotnet build -c Release` `0` warnings/`0` errores, laboratorio PG 18 aislado (`Production`) `+1` + `pg_dump -Fc` (`239 988 bytes`).

## 4. Assets publicados en la Release (`18` archivos)

1. `app-debug.apk` (`251 809 001 bytes`, SHA-256 `3a7e661ded2723d1f75e4f3332a270771b1adb2f6f8aad83e16fa94c20dd84f6`, certificado Debug v2)
2. `SHA256SUMS.txt` (`80 bytes`)
3. `MemoriaProyecto_LactoRuta_Tarija.pdf` (`1 317 322 bytes`), `.docx` (`1 394 819 bytes`), `.doc` (`1 584 128 bytes`)
4. `DistribucionAPK_LactoRuta.pdf` (`113 882 bytes`), `.docx` (`6 994 bytes`), `.doc` (`58 368 bytes`)
5. `Manual_Usuario.pdf` (`66 231 bytes`), `Manual_Tecnico.pdf` (`57 178 bytes`), `GUIA_INSTALACION_WINDOWS.pdf` (`69 184 bytes`)
6. `Guia_Defensa_LactoRuta.pdf` (`173 935 bytes`)
7. `LactoRuta_DemoDay.pptx` (`500 658 bytes`), `LactoRuta_DemoDay.pdf` (`477 039 bytes`)
8. `MATRIZ_CASOS_PRUEBA.xlsx` (`9 753 bytes`), `Matriz_Requisitos.xlsx` (`8 478 bytes`), `Diccionario_Datos.xlsx` (`51 334 bytes`)
9. `Diagramas_LactoRuta_V1_0.zip` (`5 826 418 bytes`)

## 5. Archivos excluidos por seguridad e higiene

- Excluidos por `.gitignore` (conservados intactos en disco local): `Cierre_LactoRuta_Antigravity.txt`, `Memoria_LactoRuta.doc`, `mobile_app/12.2.3`.
- Nunca rastreados ni publicados: `key.properties`, `*.jks`, `*.keystore`, `*.p12`, `.env`, `*.sqlite*`, `*.db`, `*.dump`, `*.apk`, `*.aab`, `mapping.txt`, `build/`, `bin/`, `obj/`.
- Auditoría `git ls-files`: **0 archivos sensibles**.

## 6. Estado de firma Release y pendientes reales

- **Firma Release:** pendiente de generar el keystore privado (`>= 25 años`) y `mobile_app/android/key.properties` fuera de Git. `app-debug.apk` está rotulado explícitamente como Debug.
- **Pendientes para mañana / `v1.0.0` definitiva:**
  1. Instalar el APK en teléfono físico Android, probar proyección con `scrcpy` y grabar video real de respaldo.
  2. Completar las capturas físicas en `MemoriaProyecto_LactoRuta_Tarija.docx` y `DistribucionAPK_LactoRuta.docx` (2 teléfonos en modo avión).
  3. Medir rendimiento real con Flutter DevTools (`Profile`) sobre Android físico.
  4. Confirmar con el docente el grupo de 5 integrantes frente a la pauta general de 3–4.
  5. Para producción pública (P2): servidor HTTPS, `pg_restore` ensayado en destino, `WorkManager`, cifrado SQLCipher opcional y piloto de 7 días.
