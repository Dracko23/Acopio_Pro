<p align="center">
  <img src="docs/assets/banner_lactoruta.svg" alt="LactoRuta Tarija — Del campo al acopio, cada litro cuenta" width="100%" />
</p>

<p align="center">
  <strong>Plataforma móvil offline-first para la gestión, trazabilidad y comercialización de la producción lechera en Tarija, Bolivia.</strong>
</p>

<p align="center">
  <a href="https://github.com/Dracko23/Acopio_Pro/actions/workflows/ci.yml">
    <img src="https://github.com/Dracko23/Acopio_Pro/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI — Flutter & .NET" />
  </a>
  <a href="https://github.com/Dracko23/Acopio_Pro/releases/tag/v1.0.0-rc.2">
    <img src="https://img.shields.io/badge/release-v1.0.0--rc.2-F97316?style=flat-square" alt="Release v1.0.0-rc.2" />
  </a>
  <img src="https://img.shields.io/badge/Flutter-3.50.1-102A43?style=flat-square" alt="Flutter 3.50.1" />
  <img src="https://img.shields.io/badge/Dart-3.14.0-147D64?style=flat-square" alt="Dart 3.14.0" />
  <img src="https://img.shields.io/badge/.NET-9.0-102A43?style=flat-square" alt=".NET 9.0" />
  <img src="https://img.shields.io/badge/PostgreSQL-18_(lab)-147D64?style=flat-square" alt="PostgreSQL 18" />
  <img src="https://img.shields.io/badge/SQLite_Drift-v5_(43_tablas)-102A43?style=flat-square" alt="Drift v5" />
</p>

<p align="center">
  <a href="#acerca-del-proyecto">Acerca</a> ·
  <a href="#problema">Problema</a> ·
  <a href="#propuesta-de-valor">Propuesta</a> ·
  <a href="#objetivos">Objetivos</a> ·
  <a href="#caracteristicas-principales">Características</a> ·
  <a href="#galeria-visual">Capturas</a> ·
  <a href="#arquitectura-del-sistema">Arquitectura</a> ·
  <a href="#stack-tecnologico">Stack</a> ·
  <a href="#funcionamiento-offline-first">Offline</a> ·
  <a href="#descargar-lactoruta-tarija">Descargar</a> ·
  <a href="#instalacion-para-desarrolladores">Desarrolladores</a> ·
  <a href="#pruebas-y-calidad">Pruebas</a> ·
  <a href="#centro-de-documentacion">Documentación</a> ·
  <a href="#equipo-de-desarrollo">Equipo</a> ·
  <a href="#seguridad-licencia-y-contribuciones">Seguridad</a> ·
  <a href="#estado-del-producto-y-roadmap">Roadmap</a> ·
  <a href="https://github.com/Dracko23/Acopio_Pro/releases">Releases</a>
</p>

---

## Acerca del proyecto

**LactoRuta Tarija** (*«Del campo al acopio, cada litro cuenta»*) es un sistema móvil *offline-first* desarrollado en la **Universidad Privada Domingo Savio (UPDS), Sede Tarija** (`SIS-0180`), pensado para el trabajo cotidiano de familias productoras, recolectores de ruta, centros de acopio y queserías artesanales del Valle Central de Tarija (San Lorenzo, Cercado Rural y Padcaya).

Su diseño prioriza el funcionamiento **sin conexión a internet**, el lenguaje sencillo en bolivianos (`Bs`) y litros (`L`), la separación estricta entre litros producidos, declarados, aceptados y rechazados, y la ausencia de dependencias obligatorias de inteligencia artificial de pago.

---

## Problema

En el contexto agroindustrial del departamento de Tarija:

- Según Data Bolivia (SIIP/INE/MDRyT), la producción de leche bovina alcanzó **19.319.341 L en 2025** (`3,47 %` del total nacional).
- El Censo 2024 del INE reporta **53,9 %** de cobertura de internet en hogares rurales (frente a `76,3 %` nacional); tener internet en la vivienda no garantiza señal estable en la parcela ni durante las rutas de recolección.
- Cuando los registros se llevan en cuadernos o mensajería informal, se presentan riesgos de extravío, falta de trazabilidad por lote, diferencias entre litros declarados y aceptados, escaso control de costos y dudas sobre pagos y saldos pendientes.

*Nota metodológica:* la problemática operativa se sustenta en revisión documental oficial y bibliográfica ([docs/INVESTIGACION_TARIJA.md](docs/INVESTIGACION_TARIJA.md)). No se presentan entrevistas ni resultados de campo propios aún no ejecutados.

---

## Propuesta de valor

| Beneficiario | Valor aportado por LactoRuta Tarija |
|---|---|
| **Pequeño productor** | Registra ordeños sin señal, separa leche entregada vs. disponible, controla gastos y hato, y consulta su saldo real en `Bs`. |
| **Recolector de ruta** | Gestiona entregas de productores autorizados y mantiene historial confiable aun en zonas sin 4G. |
| **Centro de acopio** | Documenta temperatura, densidad, prueba de alcohol y motivo obligatorio en rechazos antes de liquidar. |
| **Quesería artesanal** | Transforma únicamente litros libres en lotes trazables, calculando costos, inventario y ventas. |
| **Organización / Admin** | Gestiona cuentas, organizaciones, aislamiento por finca y conciliación de conflictos sin doble conteo. |

**Delimitación:** LactoRuta se concentra en la cadena lechera y derivados directos. No busca ser un ERP agropecuario universal ni reemplaza certificaciones oficiales de inocuidad (SENASAG).

---

## Objetivos

- **Objetivo general:** Desarrollar y validar, durante el período académico correspondiente, una aplicación móvil *offline-first* que permita registrar, controlar y consultar la producción, recolección, recepción y comercialización de leche en el sector agroindustrial de Tarija, garantizando persistencia local, trazabilidad de operaciones y continuidad funcional sin conexión a internet.
- **OE1:** Analizar y modelar los procesos agroindustriales, requisitos, reglas de negocio y estructuras de datos del sistema (`28 RF`, `14 RNF`, `18 RN`, `24` diagramas + `4 BPMN`).
- **OE2:** Implementar los flujos productivos mediante Flutter, Clean Architecture, BLoC/UDF, persistencia SQLite (`v5`, 43 tablas) y sincronización con ASP.NET Core 9 y PostgreSQL.
- **OE3:** Validar funcionalidad, resiliencia offline, usabilidad, rendimiento, seguridad y distribución mediante pruebas verificables y APK Release firmado *(Release privado y pruebas físicas pendientes)*.

**Alineación con los ODS:**
- **ODS 8 (Trabajo decente y crecimiento económico):** transparencia verificable en litros aceptados, rechazos, liquidaciones, abonos y saldos.
- **ODS 9 (Industria, innovación e infraestructura):** infraestructura digital móvil resiliente para operar en zonas rurales sin conectividad continua.

---

## Características principales

| Perfil / Área | Funcionalidades verificadas en el código | Estado |
|---|---|---|
| **Productor** | Registro rápido de ordeño, producción diaria, declaraciones, ganado, gastos, cobros, saldos, agenda, documentos e indicadores (`PanelV9`) | Implementado (lab) |
| **Recolector** | Productores autorizados, rutas, recolección, entregas, historial, incidencias y ubicación opcional | Implementado (lab) |
| **Centro de acopio** | Recepción vinculada, control de calidad (`°C`, densidad, alcohol), litros aceptados/rechazados con motivo, liquidaciones, pagos y reportes PDF | Implementado (lab) |
| **Quesería** | Recepción de leche libre, transformación, lotes, rendimiento, costos, inventario y ventas con cobro único | Implementado (lab) |
| **Transversales** | Offline-first, sincronización automática con backoff y conflictos `409`, roles y denegación por defecto, **LactoIA** local, **Active Recall** offline, `CentroAvisos`, `SimuladorCampo`, clima Open-Meteo/ERA5, suelo por origen, modo oscuro y alto contraste exterior | Implementado (lab) |
| **Hardware Android** | Cámara, QR, OCR, notas de voz, GPS opcional y lectura STT/TTS bajo demanda con alternativa manual | Parcial (validación física pendiente) |

---

## Galería visual

> **Aclaración transparente:** las siguientes imágenes son **capturas reales generadas en pruebas de widgets / compilación Linux con datos sintéticos de laboratorio**. No corresponden a fotografías de teléfonos físicos.

### Interfaz principal *La jornada* (`V1.0` / evolución interna `V9.0`)
| Inicio (`La jornada`) | Pantalla pequeña (`320×640`) | Escritorio (`1440×900`) | Asistente `LactoIA` |
| :---: | :---: | :---: | :---: |
| <img src="docs/capturas/v90/despues/hoy.png" width="190" alt="Inicio La jornada" /> | <img src="docs/capturas/v90/despues/hoy_320_640.png" width="170" alt="Vista 320x640" /> | <img src="docs/capturas/v90/despues/hoy_1440_panel.png" width="240" alt="Vista escritorio 1440" /> | <img src="docs/capturas/v90/despues/lacto_ia.png" width="190" alt="LactoIA offline" /> |

| Panel indicadores (claro) | Panel indicadores (oscuro) | Centro de avisos | Simulador A/B |
| :---: | :---: | :---: | :---: |
| <img src="docs/capturas/v90/despues/panel_indicadores.png" width="190" alt="Panel claro" /> | <img src="docs/capturas/v90/despues/panel_indicadores_oscuro.png" width="190" alt="Panel oscuro" /> | <img src="docs/capturas/v90/despues/avisos_v9.png" width="190" alt="Centro de avisos" /> | <img src="docs/capturas/v90/despues/simulador.png" width="190" alt="Simulador A/B" /> |

### Flujos adicionales, aislamiento y diseño adaptativo (`V8` / `V8.2` / `V8.3`)
| Ganado | Mapa de campo | Por cobrar (desglose) | Denegación sin finca | `360×800` oscuro + teclado |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/capturas/v8/ganado.png" width="150" alt="Ganado" /> | <img src="docs/capturas/v8/mapa.png" width="150" alt="Mapa" /> | <img src="docs/capturas/v82/por_cobrar.png" width="150" alt="Por cobrar" /> | <img src="docs/capturas/v83/denegado_sin_finca.png" width="150" alt="Denegación sin finca" /> | <img src="docs/capturas/v83/entrega_360_1_3x_oscuro_teclado.png" width="150" alt="Modo oscuro teclado" /> |

Comparativa interactiva antes/después: [docs/capturas/v90/comparativa.html](docs/capturas/v90/comparativa.html).

---

## Caso de negocio demostrativo

> *Caso sintético validado mediante pruebas automatizadas (`mobile_app/test/ciclo_lechero_test.dart`), **no** representa una transacción de un cliente real.*

```mermaid
flowchart LR
    O["Ordeño: 30 L"] --> D["Declaración: 25 L<br/>(no crea deuda)"]
    O --> Q["Leche libre: 5 L<br/>→ Quesería artesanal"]
    D --> R["Recepción y calidad<br/>4 °C · 1.031 · alcohol OK"]
    R --> A["Aceptados: 23 L"]
    R --> X["Rechazados: 2 L<br/>(motivo obligatorio)"]
    A --> L["Liquidación<br/>23 L × Bs 5 = Bs 115"]
    L --> P["Pago parcial: Bs 50"]
    L --> S["Saldo pendiente: Bs 65"]
```

Este flujo impide el doble conteo (los `5 L` transformados no se suman a la entrega), bloquea liquidar litros no aceptados o rechazados, rechaza sobrepagos (`Bs 65,01`) y conserva trazabilidad completa tras cerrar y reabrir SQLite.

---

## Arquitectura del sistema

```mermaid
flowchart TD
    UI["Flutter — Presentation (La jornada, formularios, pantallas)"] --> BLOC["BLoC / Cubit — Eventos y estados inmutables"]
    BLOC --> DOM["Domain — Modelos puros y casos de uso"]
    DOM --> REPO["Contratos de repositorio"]
    DATA["Data — Repositorios, mappers y servicios"] --> REPO
    DATA --> DB[("SQLite / Drift v5 (43 tablas)")]
    DATA --> SYNC["JornadaSync (cola, backoff y conflictos 409)"]
    SYNC <--> API["ASP.NET Core 9 (/api/v62, Bearer SHA-256)"]
    API <--> PG[("PostgreSQL (org / finca / rol)")]
```

- **Clean Architecture + BLoC/UDF:** las dependencias apuntan hacia `domain/`; las pantallas reaccionan a estados inmutables (`UI = f(Estado)`). Conceptualmente comparte el flujo unidireccional de MVI, aunque algunas vistas coordinan servicios auxiliares (`JornadaSync`, `FutureBuilder`).
- **Aislamiento y conflictos:** `/api/v62` valida `org`, `farm`, `user` y rol (`401`, `403`, `409`). Ante conflictos de revisión conserva ambas versiones en `decisiones_entrega`.
- **Active Recall:** módulo dedicado en `Mi campo → Capacitación → Practicar sin internet` (`ActiveRecallBloc` + `CapacitacionScreen`), independiente de `LactoIA` y de las notificaciones.
- **Esquemas completos:** [24 diagramas SVG/PNG + 4 modelos BPMN](docs/diagramas/v90/README.md) y [arquitectura Mermaid](docs/ARQUITECTURA.md).

---

## Stack tecnológico

| Tecnología | Responsabilidad | Versión verificada |
|---|---|---|
| **Flutter** | Framework móvil / escritorio multiplataforma | `3.50.1` (stable) |
| **Dart** | Lenguaje principal de cliente y pruebas | `3.14.0` (`>=3.5.0 <4.0.0`) |
| **flutter_bloc / equatable** | Gestión de estado UDF / estados inmutables | `^9.1.1` / `^2.0.7` |
| **Drift / sqlite3** | Persistencia relacional local *offline-first* | `^2.32.0` / `^3.0.0` (`schemaVersion = 5`) |
| **ASP.NET Core / EF Core** | API REST `/api/v62` e integración central | `net9.0` (SDK local `10.0.405`) · EF `9.0.1` |
| **Npgsql / PostgreSQL** | Base de datos central por organización | Npgsql `9.0.3` · PostgreSQL `18` (lab) |
| **Gradle / AGP / Kotlin** | Compilación Android, R8 y canales nativos | Gradle `9.5.0` · AGP `9.3.1` · Kotlin `2.4.20` |
| **Android SDK / Java** | Herramientas Android y firma APK | SDK `36.0.0` · Java `21` |
| **Git / GitHub Actions** | Control de versiones e integración continua | Git `2.53.0` · `ci.yml` |
| **DevTools / bloc_test** | Depuración, perfilado y pruebas automatizadas | DevTools `2.61.0` · `bloc_test ^10.0.0` |

---

## Funcionamiento offline-first

1. El usuario registra la operación (ordeño, declaración, recepción, calidad, gasto, cobro o lote).
2. La transacción se guarda inmediatamente en **SQLite** local (`"Guardado en el teléfono"`).
3. La interfaz se reconstruye a partir del estado actualizado.
4. La operación queda en cola durable (`revisiones_jornada` / `cola_fotos`).
5. Al recuperar señal, `JornadaSync` intercambia cambios automáticamente (`"Recibido por el centro"` solo tras HTTP `200`).
6. Ante caídas aplica espera progresiva (`30→60→120→240→300 s`); ante conflictos `409` archiva ambas versiones (`"Hay una diferencia que revisar"`).

**Límite honesto en Android:** la sincronización automática corre mientras la app está abierta o al reanudar (`Timer` + `AppLifecycleListener`). No promete ejecución inmediata si Android cierra el proceso (Doze); integrar `WorkManager` es una evolución futura.

---

## LactoIA

**LactoIA** es un asistente **determinista 100 % offline** (`mobile_app/lib/domain/usecases/lacto_ia.dart`) apoyado en una biblioteca local de 18 fichas (`assets/lactoia/biblioteca.json`, `11 KB`, búsqueda FTS5 con respaldo):

- Responde consultas sobre la finca activa (producción, entregas, rechazos, cobros, saldos, gastos, animales y agenda) con aislamiento estricto.
- Bloquea intentos de SQL arbitrario, borrados y acceso a otras fincas.
- **Exige confirmación humana obligatoria** antes de guardar ordeños, gastos, entregas o recordatorios.
- **No es** un modelo generativo LLM, **no** emite diagnósticos veterinarios clínicos y **no** envía consultas a APIs externas de pago. El dictado/lectura en voz alta depende del motor STT/TTS e idioma instalados en cada teléfono Android.

---

## Descargar LactoRuta Tarija

Descargas disponibles en **[GitHub Releases (`v1.0.0-rc.1`)](https://github.com/Dracko23/Acopio_Pro/releases/tag/v1.0.0-rc.1)**:

- **`app-debug.apk` (disponible para pruebas internas):** APK universal firmado con certificado Debug v2 (`251 809 001 bytes`, SHA-256 `3a7e661ded2723d1f75e4f3332a270771b1adb2f6f8aad83e16fa94c20dd84f6`).
- **`app-release.apk` (aún NO disponible):** pendiente de generar el keystore privado del equipo (`>= 25 años`). Nunca se renombra un APK Debug como Release.

**Verificación de integridad en Windows (PowerShell):**
```powershell
Get-FileHash .\app-debug.apk -Algorithm SHA256
```
Compara el hash con `SHA256SUMS.txt`. Tras instalar en Android, configura una finca de prueba (*Finca Laboratorio*), activa **modo avión** y prueba todas las funciones locales sin internet. → [Guía rápida Android](docs/GUIA_RAPIDA_ANDROID.md).

---

## Instalación para desarrolladores

> **No necesitas instalar PostgreSQL ni .NET** para desarrollar o probar las funciones *offline-first* de la app móvil.

### Cliente Flutter (Windows 10/11 o Linux)
```bash
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro/mobile_app
flutter pub get
flutter doctor -v
flutter run
```
En Windows también están disponibles `scripts\windows\verificar_entorno.ps1` e `scripts\windows\iniciar_app.ps1`. → [Guía completa Windows](docs/INSTALACION_WINDOWS.md).

### Backend ASP.NET Core 9 + PostgreSQL *(opcional)*
```bash
cd backend_net/LactoRuta.SyncApi
dotnet restore
dotnet build --configuration Release
dotnet run
```
Configura la conexión local mediante variables de entorno (nunca subas contraseñas ni `.env` al repositorio). → [Guía Backend Windows](docs/GUIA_BACKEND_WINDOWS.md) y [Despliegue en producción](docs/DESPLIEGUE_PRODUCCION.md).

---

## Pruebas y calidad

Fecha de última ejecución verificada en laboratorio Ubuntu (`26.04.1 LTS`, `7,1 GiB` RAM, Gradle `max=2` workers): **21 de diciembre de 2026** (`v1.0.0-rc.1`).

| Verificación | Resultado real |
|---|---|
| `flutter analyze` | `No issues found! (4,2 s)` |
| `flutter test --coverage --timeout 30s -r compact` | **`105 / 105 All tests passed!`** |
| Cobertura LCOV | **`12 347 / 23 607 líneas (52,3 %)`** |
| Integración Linux (`integration_test/jornada_test.dart`) | **`+1: All tests passed!`** |
| Migraciones SQLite en copias (`v3→v5`, `v5→v5`) | **`3 / 3 aprobadas`** |
| `dotnet build -c Release` | **`0 Warning(s), 0 Error(s)`** |
| Laboratorio PG 18 aislado + API Release (`Production`) | **`+1: All tests passed!`** (`401/403/409`, conflictos y fotos) |
| Respaldo PostgreSQL (`pg_dump -Fc`) | **`239 988 bytes`** en clúster aislado (`pg_restore` pendiente en servidor destino) |
| APK Debug universal | Verificado con `aapt` y `apksigner` (esquema v2) |
| APK Release firmado + R8 | **Pendiente** (falta `android/key.properties` y keystore `>= 25 años`) |
| Validación en 2 Android físicos y DevTools (`Profile`) | **Pendiente** (`0` dispositivos conectados en `adb devices -l`) |

Consulta el detalle en [docs/pruebas/V1_0_RESULTADOS.md](docs/pruebas/V1_0_RESULTADOS.md) y [docs/entrega/MATRIZ_CASOS_PRUEBA.xlsx](docs/entrega/MATRIZ_CASOS_PRUEBA.xlsx).

---

## Centro de documentación

| Documento | Enlace |
|---|---|
| Memoria final del proyecto (`PDF` / `DOCX` / `DOC`) | [Assets en Release `v1.0.0-rc.1`](https://github.com/Dracko23/Acopio_Pro/releases/tag/v1.0.0-rc.1) |
| Índice público de entregables | [docs/entrega/INDICE_ENTREGABLES_V1_0.md](docs/entrega/INDICE_ENTREGABLES_V1_0.md) |
| Informe Actividad 09 (`PDF`) | [docs/entrega/DistribucionAPK_LactoRuta.pdf](docs/entrega/DistribucionAPK_LactoRuta.pdf) |
| Manual de usuario | [MD](docs/MANUAL_USUARIO.md) · [PDF](docs/entrega/Manual_Usuario.pdf) |
| Manual técnico | [MD](docs/MANUAL_TECNICO.md) · [PDF](docs/entrega/Manual_Tecnico.pdf) |
| Requisitos funcionales (`28`) / no funcionales (`14`) / reglas (`18`) | [RF](docs/REQUISITOS_FUNCIONALES.md) · [RNF](docs/REQUISITOS_NO_FUNCIONALES.md) · [RN](docs/REGLAS_NEGOCIO.md) |
| Diccionario de datos | [MD](docs/DICCIONARIO_DATOS.md) · [XLSX](docs/entrega/Diccionario_Datos.xlsx) |
| Investigación de Tarija y modelo de negocio | [Investigación](docs/INVESTIGACION_TARIJA.md) · [Modelo de negocio](docs/MODELO_NEGOCIO.md) |
| Matrices de requisitos, casos y trazabilidad | [Requisitos XLSX](docs/entrega/Matriz_Requisitos.xlsx) · [Pruebas XLSX](docs/entrega/MATRIZ_CASOS_PRUEBA.xlsx) · [Trazabilidad](docs/MATRIZ_TRAZABILIDAD.md) |
| Diagramas (24 SVG/PNG + 4 BPMN) | [docs/diagramas/v90/README.md](docs/diagramas/v90/README.md) |
| Guía de instalación Windows y solución de problemas | [Instalación](docs/INSTALACION_WINDOWS.md) · [PDF](docs/entrega/GUIA_INSTALACION_WINDOWS.pdf) · [Problemas](docs/SOLUCION_PROBLEMAS.md) |
| Seguridad, despliegue y pruebas offline | [SECURITY.md](SECURITY.md) · [Despliegue](docs/DESPLIEGUE_PRODUCCION.md) · [Pruebas offline](docs/PRUEBAS_OFFLINE.md) |
| Defensa (70 preguntas), guion y presentación | [Guía PDF](docs/entrega/Guia_Defensa_LactoRuta.pdf) · [Defensa MD](docs/DEFENSA_PROYECTO.md) · [Guion](docs/entrega/Guion_DemoDay.md) · [PPTX](docs/entrega/LactoRuta_DemoDay.pptx) |
| Changelog y Roadmap | [CHANGELOG.md](CHANGELOG.md) · [ROADMAP.md](ROADMAP.md) |

---

## Equipo de desarrollo

**Universidad Privada Domingo Savio (UPDS) · Sede Tarija**<br/>
Facultad de Ingeniería · Ingeniería de Sistemas · Aplicaciones Móviles I (`SIS-0180`) · **Docente:** Ing. Nelson Huanca Victoria · **Grupo:** `PPG — Power One`

| Integrante | Usuario GitHub | Rol |
|---|---|---|
| Carlos Mauricio Aramayo Castillo | `@Dracko23` | Coordinador / Tech Lead |
| Vladimir Sanchez Alcoba | `@vladimir865` | Co-Líder Técnico |
| Estip Josué López Farfán | `@JosueLopez21` | Desarrollo |
| Daniel Cazon | `@danicazon12` | Desarrollo |
| Bismark Delgado | `delgadooropezabismark-bot` | Desarrollo |

*Nota transparente:* la pauta académica general sugiere equipos de 3 a 4 integrantes; el equipo real está integrado por 5 personas con ramas propias en el repositorio (confirmación formal pendiente con el docente).

---

## Seguridad, licencia y contribuciones

- **Seguridad:** consulta [SECURITY.md](SECURITY.md) para controles implementados, riesgos abiertos y reporte responsable.
- **Contribuciones:** revisa [CONTRIBUTING.md](CONTRIBUTING.md) y [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
- **Licencia:** pendiente de definición formal por el equipo titular (no se asigna MIT, GPL u otra licencia de forma automática).

---

## Estado del producto y roadmap

| Nivel | Estado | Detalle |
|---|---|---|
| **Preparación académica** | **Listo** | Documentación, matrices, diagramas, 55+70 preguntas, presentación de 3 láminas, **`109/109` pruebas (`52,01 %` LCOV)**, integración Linux y `.NET Release 0/0`. |
| **Distribución instalable** | **Candidata (`v1.0.0-rc.2`)** | `app-debug.apk` `1.0.0+2` (`222,801 MB`) verificado y probado en **Samsung `SM-M105M`** (`v1.0.0-rc.1` se conserva intacta); pendiente keystore Release privado (`>= 25 años`) y `app-release.apk` con R8/`apksigner`. |
| **Producción pública** | **Pendiente** | Faltan pruebas completas en 2 teléfonos Android físicos en modo avión (incluidos cámara, voz y GPS), DevTools `Profile`, despliegue HTTPS, `pg_restore` en servidor destino, `WorkManager`, cifrado local SQLCipher opcional y piloto de campo de 7 días. |

Consulta el historial completo de hitos en [ROADMAP.md](ROADMAP.md) y [docs/ROADMAP.md](docs/ROADMAP.md).
