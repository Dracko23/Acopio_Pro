# Documentación Técnica Integral — LactoRuta Tarija V3
## Reingeniería Funcional, Productiva y Tecnológica · Ecosistema Híbrido Offline-First (Actividad 7)

**Proyecto:** LactoRuta Tarija  
**Equipo:** PPG — Power One (`Scrum + XP`)  
**Institución:** Universidad Privada Domingo Savio (UPDS — Sede Tarija)  
**Asignatura:** Programación Web I / Aplicaciones Móviles I (`SIS-0180`) · **Docente:** Ing. Nelson Huanca Victoria  
**Rama de trabajo local:** `local/reingenieria-perfiles-act7` (sin publicación remota)  
**Fecha:** Diciembre 2026  

---

## 1. Planteamiento del Problema y Contexto Real en Tarija

La cadena productiva lechera del departamento de Tarija —concentrada en la **Provincia Méndez / municipio de San Lorenzo** (*Rancho Norte, Sella Méndez, Erquis, Canasmoro, Tomatitas*), **Cercado** (*Tolomosa, Coimata*), **Padcaya**, **Uriondo** y **Entre Ríos**— opera en condiciones rurales con cobertura 4G intermitente durante las rutas de madrugada y alta fragilidad financiera para el pequeño y mediano productor.

### Separación estricta de evidencia de negocio (2024–2026)

| Categoría | Elementos Verificados / Registrados |
|---|---|
| **Hechos documentados** | - En Tarija conviven compradores industriales privados (**PIL Tarija** y **PROLAC**, que absorben ~80 % de los productores del valle central con mayor regularidad de acopio y pago) y la planta estatal **EBA San Lorenzo** (~20 % de productores, ~7.000 L/día reportados).<br>- La banda oficial de referencia del Ministerio de Desarrollo Productivo / PRO-BOLIVIA fijó el litro de leche cruda en Tarija en **Bs 3,55/L** (con incentivos internos puntuales cercanos a Bs 3,80/L).<br>- Entre 2024 y 2026 los insumos de alimentación bovina sufrieron alzas fuertes (sacos de balanceado reportados pasando de ~Bs 80 a >Bs 170).<br>- En octubre de 2025 EBA suspendió temporalmente el acopio en San Lorenzo por escasez de combustible y retrasos institucionales, reanudándolo luego bajo cronograma ajustado. |
| **Declaraciones de productores** | - La Asociación de Productores Lecheros de San Lorenzo y la FDPT reportaron hojas de costos reales superiores a **Bs 4,50–5,10/L** frente al precio regulado.<br>- Dirigentes del sector reportaron pérdidas diarias estimadas de entre **Bs 32.000 y Bs 45.000** durante crisis de insumos/acopio y retrasos de pagos de EBA de hasta 2 meses (montos reclamados alrededor de Bs 700.000).<br>- Demandas sectoriales de actualización/liberación de banda de precios y diversificación hacia quesería artesanal. |
| **Hipótesis de diseño (configurables)** | - **Ningún precio ni norma comercial se fija de forma rígida en código:** todas las tarifas por comprador (`EBA San Lorenzo`, `PIL Tarija`, `PROLAC`, `Quesería Local`, `Venta Directa`), criterios de recepción y rendimientos de quesería (`L/kg` o `L/L`) son **configurables** y muestran nota explícita de validación en campo.<br>- La temperatura por sí sola nunca se presenta como garantía sanitaria total; el acopiador verifica checklist configurable de calidad (alcohol 72°, densidad, higiene, ausencia de antibióticos). |

**Fuentes consultadas:** Reportes de *La Voz de Tarija*, *El Andaluz*, *Visión 360*, *Ahora Digital*, *El Periódico*, *PRO-BOLIVIA* y portales de *EBA* / *PIL Tarija*. *(Nota: portales con bloqueo automatizado a scrapers se contrastaron vía fuentes secundarias indexadas y se marcan para validación directa en campo).*

---

## 2. Justificación y Alineación ODS

- **ODS 8 (Trabajo decente y crecimiento económico):** Protege el ingreso familiar lechero transparentando el costo real por litro producido, la antigüedad de cuentas por cobrar y la rentabilidad real de transformar leche en derivados artesanales.
- **ODS 9 (Industria, innovación e infraestructura):** Implementa infraestructura de software resiliente **Offline-First de 3 nodos** capaz de operar sin conectividad rural y converger sin duplicados ni pérdida de trazabilidad hacia la planta central.

---

## 3. Objetivos

- **Objetivo general:** Transformar LactoRuta Tarija en un sistema móvil + backend offline-first comprensible para productores, acopiadores, queseros y nuevos emprendedores de Tarija, cumpliendo íntegramente la rúbrica de la Actividad 7.
- **Objetivos específicos:**
  1. Reestructurar la aplicación en **4 perfiles operativos** con selector instantáneo y separación estricta entre **Modo DEMO** y **Modo Operativo Real**.
  2. Garantizar trazabilidad financiera auditable (tarifas históricas inmutables, pagos respaldados por recibo y bloqueo de edición de liquidaciones pagadas al perfil Acopiador).
  3. Mantener intacta la sincronización bidireccional **3 Nodos** (`PostgreSQL 18 <-> ASP.NET Core <-> Flutter Drift`) con `UUID v4`, `UpdatedAtMs` Epoch UTC (LWW), `Soft Delete` e idempotencia.
  4. Validar usabilidad en pantalla Android pequeña (`360x800`), análisis estático limpio y cobertura automatizada (`30/30` pruebas).

---

## 4. Usuarios y 4 Perfiles Operativos

1. **Perfil 1 — Productor Ganadero:** Inicio en lenguaje cotidiano (*"¿Cuánto gané este mes?"*, *"¿Cuánto me deben?"*), producción diaria de ordeño (mañana/tarde y destino), hato individual con historial sanitario/partos/CMT, gastos por 10 categorías con costo real por litro producido vs. resultado estimado, y entregas/cuentas por cobrar con antigüedad de deuda y pagos auditables.
2. **Perfil 2 — Acopiador / Recolector:** Operación rápida con una mano en ruta: puntos asignados con botón *"Marcar llegada"*, recepción rápida de litros, temperatura + prueba de alcohol + criterios configurables por comprador, rechazo con motivo obligatorio, emisión de comprobante digital local, importación masiva CSV en `Isolate.run()` y consola de sincronización 3 nodos.
3. **Perfil 3 — Planta / Quesería:**
   - *Recepción comercial:* configuración de tarifas y criterios por comprador (sin alterar liquidaciones previas), aprobación de liquidaciones y registro de pagos/abonos con comprobante.
   - *Quesería artesanal:* registro de lotes para **Queso criollo**, **Queso fresco**, **Yogurt** y **Dulce de leche**, controlando leche usada, rendimiento real vs. configurado, cuajo/cultivos, sal/ingredientes, envases, mano de obra, gas/energía, mermas, inventario disponible con salidas de venta, costo unitario y margen estimado.
4. **Perfil 4 — Aprende y comienza:** Espacio independiente utilizable sin datos cargados: **14 guías prácticas** con fuentes, fechas y nota veterinaria visible; **glosario interactivo** con buscador (18 términos); y **simulador financiero de inicio en Bs.** con inversión estimada, flujo mensual y punto de equilibrio.

---

## 5. Requisitos Funcionales (RF)

| Código | Descripción | Módulo / Perfil |
|---|---|---|
| **RF-01** | Cambio rápido de perfil activo persistido en SQLite sin pérdida de datos. | Cabecera / `PerfilHeaderBar` |
| **RF-02** | Separación explícita entre Modo DEMO y Modo Operativo Real (`es_demo`). | Cabecera / `GestionGanaderaRepository` |
| **RF-03** | Registro offline de ordeño diario por turno, vacas y destino (entregada vs. en finca). | Perfil 1 (`ProductorOrdenoScreen`) |
| **RF-04** | Gestión individual del hato (código, raza, edad, estado productivo, producción opcional) y eventos sanitarios/partos/CMT. | Perfil 1 (`ProductorHatoScreen`) |
| **RF-05** | Registro de gastos ganaderos en 10 categorías con cálculo de costo real registrado `Bs/L` frente a resultado neto estimado. | Perfil 1 (`ProductorGastosScreen`) |
| **RF-06** | Entregas comerciales, catálogo configurable de compradores, cuentas por cobrar con días de mora y movimientos de pago auditables. | Perfil 1 y 3 (`ProductorPagosScreen` / `PlantaRecepcionScreen`) |
| **RF-07** | Operación en ruta del Acopiador: marcar llegada, recibir leche con criterios configurables, motivo de rechazo obligatorio y comprobante digital local. | Perfil 2 (`AcopiadorRutaScreen`) |
| **RF-08** | Importación masiva de planillas CSV en segundo plano mediante `Isolate.run()`. | Perfil 2 (`RegistrosScreen`) |
| **RF-09** | Registro de elaboraciones de quesería (4 derivados), costos detallados, mermas, costo unitario, margen y control de stock. | Perfil 3 (`PlantaQueseriaScreen`) |
| **RF-10** | Módulo educativo offline con 14 guías, glosario interactivo y simulador financiero en Bolivianos. | Perfil 4 (`AprendeScreen`) |
| **RF-11** | Sincronización bidireccional `PUSH / PULL` de 3 nodos con UUID v4, LWW Epoch UTC e idempotencia. | Perfil 2 y 3 (`SyncEngine` + `LactoRuta.SyncApi`) |

---

## 6. Requisitos No Funcionales (RNF)

- **RNF-01 (Offline-First / SSOT):** 100 % de las pantallas leen y escriben en SQLite local; HTTP `PUSH/PULL` se ejecuta estrictamente fuera de `db.transaction()`.
- **RNF-02 (Clean Architecture):** `domain/` posee `0` imports de `flutter`, `drift` o `http`; `presentation/` posee `0` imports de `drift`, `http` o `data/`.
- **RNF-03 (Usabilidad rural y Android económico):** Paleta de alto contraste solar (`#F6F7F4`, `#163E2E`, `#1E7E48`, `#B85D3B`, `#5A6560`, `#B91C1C`), controles táctiles `>= 48dp` y verificación automatizada sin `RenderFlex overflow` en `360x800`.
- **RNF-04 (Integridad financiera y de roles):** Prohibido marcar liquidaciones como `Pagado` sin `MovimientoPagoModel`; prohibido que `Acopiador` altere liquidaciones pagadas; inmutabilidad de `precio_pactado_bs` frente a cambios futuros de tarifa.
- **RNF-05 (Seguridad de configuración):** Cero contraseñas hardcodeadas en `appsettings.json`; lectura de `LACTORUTA_PG_PASSWORD` / `ConnectionStrings__PostgreSql` desde entorno y validación de tamaño de lote/UUID/cantidades en `SyncController`.

---

## 7. Arquitectura de Software (Clean Architecture + 3 Nodos)

```text
[Nodo 3: Flutter + Drift SQLite (SSOT)]
   presentation/ (BLoC UDF: AcopioBloc + GestionGanaderaBloc + 4 Perfiles UI)
         │  (solo depende de domain/)
         ▼
   domain/       (Modelos POCO, SyncStatus, Reglas puras, Contratos Repository)
         ▲
         │  (implementa contratos de domain/)
   data/         (Drift AppDatabase, SyncEngine PUSH/PULL, Isolate CSV, Repositories)
         │
         │ HTTP JSON (UUID v4, UpdatedAtMs Epoch UTC, IsDeleted) — FUERA de db.transaction()
         ▼
[Nodo 2: ASP.NET Core Web API — backend_net/LactoRuta.SyncApi]
   SyncController (delgado, 0 DbContext, validación DTO) -> ISyncRepository -> SyncRepository (ACID + LWW)
         │
         ▼
[Nodo 1: Base de Datos Central — PostgreSQL 18 (lactoruta_central) / SQL Server]
   entregas_leche_sync · productores_sync
```

---

## 8. Modelo de Datos Normalizado (SQLite / Drift + PostgreSQL)

### Tablas sincronizadas con BD Central (Compatibilidad 100 % Actividad 7)
- `entregas_leche` ↔ `entregas_leche_sync` (`id` UUID v4 PK, `remote_id`, `sync_status`, `updated_at_ms` Epoch UTC, `is_deleted` Soft Delete, `cantidad_litros`, `codigo_lote_trazabilidad`, `estado_operativo`, etc.).
- `productores` ↔ `productores_sync` (`id` UUID v4 PK, `remote_id`, `sync_status`, `updated_at_ms`, `is_deleted`, `nombre_completo`, `comunidad`, etc.).

### Tablas relacionales locales V3 (`PRAGMA foreign_keys = ON`)
1. `perfiles_usuario`: perfil activo, productor activo y bandera `modo_operacion` (`demo`/`real`).
2. `catalogo_compradores_tarifas`: compradores configurables, tarifa referencial vigente y criterios JSON.
3. `animales_hato` (FK `productores(id)` `ON DELETE CASCADE`): arete, nombre, raza, nacimiento, estado productivo, producción individual opcional y total partos.
4. `eventos_sanitarios` (FK `animales_hato(id)` y `productores(id)` `ON DELETE CASCADE`): partos, vacunas, desparasitaciones, tratamientos y controles CMT.
5. `registros_ordeno` (FK `productores(id)` `ON DELETE CASCADE`): fecha, turno, litros, vacas en ordeño y destino.
6. `gastos_ganaderos` (FK `productores(id)` `ON DELETE CASCADE`): 10 categorías, descripción y monto en `Bs.`.
7. `liquidaciones_entregas` (FK `productores(id)`, `catalogo_compradores_tarifas(id)`): `precio_pactado_bs` congelado al crear la entrega, descuentos, total esperado, estado y comprobante local.
8. `movimientos_pago` (FK `liquidaciones_entregas(id)` `ON DELETE CASCADE`): respaldo auditable de cada abono parcial o cancelación total.
9. `elaboraciones_queseria`: 4 derivados, costos desglosados (leche, cuajo/cultivos, sal, envases, mano de obra, gas/energía), mermas, inventario disponible y rendimiento configurado.
10. `visitas_ruta_acopiador` (FK `productores(id)` `ON DELETE CASCADE`): marca de llegada en ruta por productor.

*(Se conservan `hatos_fincas`, `bitacora_queseria`, `controles_calidad`, `tarjetas_verificacion_calidad` y `historial_verificacion_calidad` para integridad histórica y compatibilidad de las 26 pruebas previas).*

---

## 9. Registro de Limpieza Controlada (Elementos Reemplazados / Conservados)

| Elemento | Ubicación | Acción y Justificación |
|---|---|---|
| `CapacitacionScreen` (Active Recall escolar) | `presentation/screens/active_recall/` | Retirada de la navegación activa y sustituida por el Perfil 4 real (*Aprende y comienza*). El BLoC/repositorio se conserva para no romper `active_recall_bloc_test.dart`. |
| `QueseriaCostosScreen` (pestaña única V2) | `presentation/screens/queseria/` | Reemplazada en navegación por módulos dedicados de Perfil 1 (`ProductorGastosScreen`) y Perfil 3 (`PlantaQueseriaScreen` con mermas, 4 derivados e inventario). Se conserva `CalculadorQueseriaCostosUseCase` para `queseria_costos_test.dart`. |
| `Password=postgres` en `appsettings.json` | `backend_net/LactoRuta.SyncApi/appsettings.json` | Retirada del archivo versionado; ahora se inyecta por variable de entorno `LACTORUTA_PG_PASSWORD` o `ConnectionStrings__PostgreSql`. |

---

## 10. Matriz de Trazabilidad de Actividad 7

| Requisito Oficial | Solución Real Implementada | Archivo / Ruta | Prueba Asociada | Estado |
|---|---|---|---|---|
| BD Central + Web API ASP.NET Core delgada | PostgreSQL `lactoruta_central` + `SyncController` (0 `DbContext`) + `ISyncRepository` + DTOs `record` | `backend_net/LactoRuta.SyncApi/Controllers/Api/SyncController.cs` | `dotnet build -c Release` + Escenarios 2, 3, 4 | **Verificado** |
| Identidad global `UUID v4` offline | `Uuid().v4()` en Dart → `Guid Id` en C# sin colisiones | `app_database.dart` · `EntregaLecheEntity.cs` | `sync_engine_lww_test.dart` | **Verificado** |
| Estándar temporal `UpdatedAtMs` Epoch UTC + LWW | Comparación estricta `long`/`int` Epoch UTC ms en `PUSH` y `PULL` | `SyncRepository.cs` · `sync_engine.dart` | `sync_engine_lww_test.dart` + Escenario 4 | **Verificado** |
| Borrado lógico `IsDeleted` propagado | `SyncStatus.pendingDelete` + `isDeleted = true` + filtrado reactivo `isDeleted == false` | `sync_engine.dart` · `acopio_repository_impl.dart` | Escenario 4 live (`psql IsDeleted = t`) | **Verificado** |
| HTTP fuera de `db.transaction()`, lotes dentro | `http.post`/`http.get` ejecutados antes de abrir `db.transaction()` | `mobile_app/lib/data/services/sync_engine.dart` | `sync_engine_lww_test.dart` | **Verificado** |
| 4 perfiles rurales + Modo DEMO/Real + `360x800` | Productor, Acopiador, Planta/Quesería y Aprende en 1 sola app | `main_shell_screen.dart` · `perfil_header_bar.dart` | `perfiles_v3_test.dart` · `app_ui_test.dart` | **Verificado** |
| Validación en dispositivo físico Android + video Drive | Pendiente ejecutar APK en teléfono Android real y grabar video 3 min | `Consolidacion_OfflineFirst_PPG_PowerOne.docx` | Ejecución en dispositivo físico | **Pendiente** |

---

## 11. Seguridad y Preparación para Producción (Real vs. Pendiente)

### Implementado y verificado en local
- Validación de dominio (`DomainValidationException`) y validación de entrada en `SyncController` (tamaño máximo de lote `500`, rechazo de `Guid.Empty`, litros negativos o `UpdatedAtMs <= 0`).
- Eliminación de contraseñas hardcodeadas en `appsettings.json` (soporte `LACTORUTA_PG_PASSWORD`).
- Reglas de negocio por rol: un `Acopiador` no puede modificar liquidaciones ya pagadas; ninguna liquidación se cierra sin `MovimientoPagoModel`.
- Aislamiento de registros por `productor_id` y separación de datos demostrativos (`es_demo`).

### Pendiente para despliegue comercial en producción (infraestructura externa)
- **Transporte cifrado HTTPS/TLS** obligatorio con certificado válido (hoy opera en HTTP local para pruebas de emulador/LAN).
- **Autenticación y autorización real (JWT / OAuth2 + RBAC en API)** para reemplazar el selector local de perfil en despliegues multiusuario reales.
- **Rate limiting y firewall/WAF** en reverse proxy (Nginx / IIS / Cloudflare) frente a abuso de `/api/sync/push`.
- **Cifrado de SQLite en reposo (SQLCipher)** y respaldos automatizados cifrados de PostgreSQL en servidor productivo.

---

## 12. Pruebas Ejecutadas y Resultados Reales

- **Clean Architecture Boundary Check:** `0` imports prohibidos en `domain/` y `presentation/`.
- **`flutter analyze`:** `No issues found! (1.3s)`.
- **`flutter test --timeout 30s`:** **`30/30` pruebas pasando al 100 %**:
  - 26 pruebas heredadas conservadas y adaptadas (CRUD local, BLoC, Active Recall, CSV `Isolate.run()`, Streams/Timeout, `SyncEngine` LWW/Soft Delete, enrutamiento/quesería).
  - 4 nuevas suites en `test/perfiles_v3_test.dart` (Productor/liquidaciones/tarifa inmutable, Acopiador/bloqueo de rol/Modo DEMO-Real, Quesería mermas/inventario, Aprende 14 guías/simulador) + `test/widget/app_ui_test.dart` en pantalla Android pequeña **`360x800`**.
- **`dotnet build --configuration Release`:** `Build succeeded — 0 Warning(s), 0 Error(s)`.
- **Laboratorio del Caos en vivo (3 Nodos):**
  - Escenario 1 (API apagada): lotes `801` (`81.0 L`) y `802` (`58.0 L`) intactos tras reinicio de SQLite (`Pendiente`).
  - Escenario 2 (API encendida con `LACTORUTA_PG_PASSWORD`): `13` registros sincronizados y `7` entregas verificadas en `lactoruta_central`.
  - Escenario 3 (Idempotencia): doble `POST /api/sync/push` con mismo UUID → `insertados = 0`, `conflictosServidorGana = 1`, `COUNT(*) = 1`.
  - Escenario 4 (LWW + Soft Delete): gana `96.5 L` (`UpdatedAtMs +60s`) y desaparece `802` (`IsDeleted = t`).

---

## 13. Optimización para Android y Declaración de Entorno de Prueba

- Todas las pantallas fueron validadas mediante pruebas automatizadas en viewport **`360x800`** (Android económico) y capturas reales en **`412x892`**, garantizando controles táctiles `>= 48dp`, cero animaciones pesadas, `96px` de margen inferior ante botones flotantes y cero `RenderFlex overflow`.
- **Declaración explícita:** Las pruebas se ejecutaron en **entorno Linux de escritorio y pruebas automatizadas de Flutter (`flutter test`)** contra PostgreSQL 18 y ASP.NET Core locales. Quedan pendientes para fase de campo: instalación del APK firmado en teléfono Android físico real, verificación de conectividad LAN Wi-Fi (`http://<IP-LAN>:5050/api/sync`), consumo real de batería/almacenamiento y validación con productores de Tarija.

---

## 14. Ubicación de Evidencias Locales y Respaldos

- **Respaldo previo único e intacto:** `/home/nero/proyecto_final/backups/backup_reingenieria_act7_20261215.tar.gz`
- **Informe Oficial Actividad 7:** `/home/nero/proyecto_final/Consolidacion_OfflineFirst_PPG_PowerOne.docx` y `.pdf`
- **Evidencias PNG de alta resolución (8 placas):** `/home/nero/proyecto_final/evidencias_act7/`
- **Documentación técnica V3:** `/home/nero/proyecto_final/Acopio_Pro/docs/DOCUMENTACION_TECNICA_LACTORUTA_V3.md`

---

## 15. Conclusiones

La reingeniería de **LactoRuta Tarija V3** demuestra que es posible conservar intacta una arquitectura distribuida de ingeniería sólida (Clean Architecture, Drift SSOT, `Isolate.run()`, ASP.NET Core y sincronización LWW/Idempotente) y ponerla al servicio de una experiencia rural comprensible para los cuatro actores reales de la cadena lechera tarijeña, con controles auditables de cobro, transparencia entre datos registrados y estimados, separación honesta entre Modo DEMO y Modo Real, y verificación técnica reproducible al 100 % en entorno local.
