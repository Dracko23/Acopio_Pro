<div align="center">

<h1>LactoRuta Tarija</h1>
<p><strong>Plataforma agroindustrial Offline-First para la trazabilidad lechera, calidad, liquidación y quesería en el Valle Central de Tarija, Bolivia.</strong></p>

<p>
  <code>Flutter · Dart</code> &nbsp;·&nbsp;
  <code>BLoC · Clean Architecture</code> &nbsp;·&nbsp;
  <code>Drift / SQLite v5</code> &nbsp;·&nbsp;
  <code>ASP.NET Core 9</code> &nbsp;·&nbsp;
  <code>PostgreSQL</code>
</p>

<p>
  Universidad Privada Domingo Savio (UPDS) · Sede Tarija · Ingeniería de Sistemas<br/>
  Aplicaciones Móviles I (<code>SIS-0180</code>) · Equipo <strong>PPG — Power One</strong> · Versión <code>1.0.0+1</code> (V8.3)
</p>

<p>
  <a href="#empezar-en-5-minutos">Empezar en 5 minutos</a> ·
  <a href="#capturas-de-la-aplicación">Capturas</a> ·
  <a href="#arquitectura">Arquitectura</a> ·
  <a href="docs/GUIA_INSTALACION_WINDOWS.md">Guía Windows</a> ·
  <a href="docs/ARQUITECTURA.md">Diagramas</a> ·
  <a href="docs/DEFENSA_PROYECTO.md">Defensa</a>
</p>

</div>

---

## Empezar en 5 minutos

Elige tu perfil: **no necesitas instalar el backend ni tener un keystore privado para probar la app en local**.

### 1. Usuario final (solo instalar APK en Android)
1. Descarga `app-debug.apk` (pruebas) o `app-release.apk` (cuando el equipo firme con su llave privada) desde la carpeta de entrega externa.
2. Transfiere el archivo al teléfono, permite instalar desde tu explorador y ábrelo.
3. Configura tu primera finca, activa **modo avión** y registra un ordeño: todo persiste en SQLite. → [Guía rápida Android](docs/GUIA_RAPIDA_ANDROID.md)

### 2. Estudiante / desarrollador Flutter (Windows 10/11 o Linux)
```powershell
git clone --branch develop https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro\mobile_app
flutter pub get
flutter doctor -v
flutter devices
flutter run
```
En Windows también puedes ejecutar `scripts\windows\verificar_entorno.ps1` y `scripts\windows\iniciar_app.ps1`. → [Guía completa Windows](docs/GUIA_INSTALACION_WINDOWS.md)

### 3. Desarrollador Full-Stack (Backend ASP.NET Core 9 + PostgreSQL)
Solo requerido para pruebas de sincronización multi-dispositivo (`/api/v62`). → [Guía Backend Windows](docs/GUIA_BACKEND_WINDOWS.md)

---

## Sobre el proyecto

| Aspecto | Descripción |
|---|---|
| **Problemática** | En comunidades lecheras de **San Lorenzo** y **Cercado Rural**, la falta de señal 4G provoca registros en papel o WhatsApp, pérdidas de trazabilidad, diferencias entre litros declarados/aceptados y errores en liquidaciones. |
| **Objetivo general** | Proveer una aplicación móvil Offline-First con respaldo opcional en la nube que concilie producción, recepción, calidad, liquidación, cobros y quesería sin depender de conectividad continua. |
| **Objetivos específicos** | 1) Persistir todas las operaciones diarias en SQLite (`v5`, 43 tablas). 2) Separar declaraciones de recepciones y pagos verificados. 3) Garantizar aislamiento por finca y rol (denegación por defecto). 4) Sincronizar con reintentos progresivos e idempotencia mediante ASP.NET Core 9 y PostgreSQL. 5) Incorporar capacitación práctica (Active Recall), clima en caché y herramientas de campo con alternativa manual. |
| **Contexto** | Adaptada al Valle Central de Tarija (litros `L`, bolivianos `Bs`, comunidades como Erquis, Tomatitas, Coimata y Canasmoro, 11 municipios en el mapa local). |
| **Usuarios** | **Productor lechero**, **recolector / acopiador**, **centro de acopio**, **quesería artesanal** y **administrador**. |

---

## Funcionalidades principales

- **Ciclo lechero trazable:** Ordeño → Declaración → Recepción → Calidad → Liquidación → Cobro → Saldo (verificado con el caso `30 L → 25 L decl. → 23 L acept. / 2 L rech. + 5 L quesería → Bs 115 → Bs 50 → Bs 65`).
- **Control de calidad y evidencia sanitaria:** Temperatura (`°C`), densidad (`g/mL`), prueba de alcohol y motivo obligatorio en rechazos. Nunca afirma `"Sano"` / `"Libre de mastitis"` sin un evento `MASTITIS_CMT` realizado y fechado (`"Sin evaluación registrada"` en caso contrario).
- **Transformación en quesería y finanzas:** Lotes, inventario vendible, ventas con cobro único, gastos, balance y estado de cuenta en PDF.
- **Gestión de finca y campo:** Hato por arete/QR, mediciones individuales separadas del ordeño colectivo, notas de voz privadas, recorridos GPS/GeoJSON, medición manual de parcelas, visor MBTiles ráster opcional y clima Open-Meteo con caché de 6 h.
- **Capacitación (Active Recall):** Práctica sin internet con respuesta oculta, revelación y autoevaluación persistida en SQLite.
- **Comunidad y noticias:** Publicaciones con filtros por municipio, fotos/clips y titulares RSS en caché offline.

---

## Capturas de la aplicación

> Capturas reales generadas desde pruebas de widgets y compilación Linux con datos sintéticos de laboratorio (no provienen de teléfonos físicos).

### Vistas principales (V8)
| Inicio | Mi campo | Ganado | Ordeño |
| :---: | :---: | :---: | :---: |
| ![Inicio](docs/capturas/v8/hoy.png) | ![Mi campo](docs/capturas/v8/campo.png) | ![Ganado](docs/capturas/v8/ganado.png) | ![Ordeño](docs/capturas/v8/ordeno.png) |

| Mapa de campo | Comunidad | Registrar | Panel Linux |
| :---: | :---: | :---: | :---: |
| ![Mapa](docs/capturas/v8/mapa.png) | ![Comunidad](docs/capturas/v8/comunidad.png) | ![Registrar](docs/capturas/v8/registrar.png) | ![Panel Linux](docs/capturas/v8/panel_linux.png) |

### Estabilización, aislamiento y diseño adaptativo (V8.2 / V8.3)
| Productor aislado | Por cobrar (desglose) | 320×640 · 1.5× | 360×800 · oscuro + teclado | Denegación sin finca |
| :---: | :---: | :---: | :---: | :---: |
| ![Productor aislado](docs/capturas/v82/productores_aislado.png) | ![Por cobrar](docs/capturas/v82/por_cobrar.png) | ![320px](docs/capturas/v83/entrega_320_1_5x_claro.png) | ![Oscuro teclado](docs/capturas/v83/entrega_360_1_3x_oscuro_teclado.png) | ![Sin finca](docs/capturas/v83/denegado_sin_finca.png) |

---

## Arquitectura y tecnologías

| Capa | Tecnologías reales |
|---|---|
| **Cliente móvil / escritorio** | Flutter, Dart `>=3.5.0`, `flutter_bloc`, `equatable`, Material 3 (identidad azul petróleo `#0F2942` y terracota `#D95D39`, claro y oscuro) |
| **Persistencia local** | Drift `^2.32.0` + SQLite (`schemaVersion => 5`, 43 tablas, migraciones `v2→v5` sin pérdida de datos) |
| **Concurrencia** | `Isolate.run()` (importación CSV/JSON y verificación MBTiles), `StreamController.broadcast`, `Future` y manejo de excepciones |
| **Backend opcional** | ASP.NET Core 9 (`backend_net/LactoRuta.SyncApi/`), Entity Framework Core, Npgsql |
| **Base central** | PostgreSQL 16/18 (`jornadas_v62`, `fotos_v62`, comunidad y endpoints `/api/v62/*`) |
| **Nativo Android** | Kotlin (`CamaraCampo.kt`, `CampoAndroid.kt`, `Herramientas.kt`), ML Kit (QR/OCR), `FileProvider`, `AlarmManager`, permisos bajo demanda |

### Funcionamiento Offline-First y sincronización automática
- Cada operación se guarda inmediatamente en SQLite dentro de transacciones atómicas (`"Guardado en el teléfono"`).
- `JornadaSync` intercambia cambios automáticamente cada `30 s` con la app abierta, al reanudar o recuperar conexión (`"Recibido por el centro"` solo tras HTTP `200`, nunca por simple presencia de Wi-Fi).
- Ante caídas de red aplica **espera progresiva** (`30 s → 60 s → 120 s → 240 s → 300 s`) con mensaje cotidiano: `"Se enviará cuando vuelva la conexión"`.
- Ante conflictos `409`, archiva ambas versiones en `decisiones_entrega` y avisa: `"Hay una diferencia que revisar"`.
- **Seguridad:** denegación por defecto cuando falta finca o rol remoto (`MainShellScreen._productorRestringidoPara`, `GestionGanaderaState`), verificación en PDFs, Bearer SHA-256 en tiempo constante en `/api/v62/*` y `networkSecurityConfig` que exige HTTPS en Release (HTTP permitido solo en `localhost`/`10.0.2.2` o compilaciones Debug).

Consulta todos los diagramas Mermaid (17 en total) en [docs/diagramas/README.md](docs/diagramas/README.md) y [docs/ARQUITECTURA.md](docs/ARQUITECTURA.md).

---

## Compilación, pruebas y calidad

```bash
# Desde mobile_app/
flutter pub get
flutter analyze
flutter test --coverage
flutter test integration_test/jornada_test.dart -d linux
flutter build apk --debug          # No requiere keystore privado

# Backend desde la raíz del repo
dotnet build backend_net/LactoRuta.SyncApi --configuration Release
```

**Firma Release:** requiere `mobile_app/android/key.properties` apuntando a un keystore privado externo al repo (vigencia ≥ 25 años). `build.gradle.kts` habilita R8 + `shrinkResources` y bloquea firmar Release con Debug. Script interactivo: `scripts/android/crear_keystore_interactivo.sh`. Verificación: `python3 mobile_app/tool/distribucion09.py --censurado`.

### Estado real verificado (V8.3)
- `flutter analyze`: **0 incidencias**
- `flutter test --coverage`: **95+ pruebas aprobadas** (cobertura LCOV verificada en [docs/ROADMAP.md](docs/ROADMAP.md))
- `integration_test/jornada_test.dart -d linux`: **aprobado**
- `dotnet build -c Release`: **0 warnings, 0 errores**
- Migraciones `v2→v5`, `v3→v5` (copia real), `v4→v5`, `v5→v5` (copias reales) y rollback simulado: **aprobados**
- Laboratorio aislado PostgreSQL 18 + API .NET Release (`tool/api_lab.py`): **aprobado**

---

## Estructura del repositorio

```text
Acopio_Pro/
├── backend_net/LactoRuta.SyncApi/   # API ASP.NET Core 9 + EF Core + PostgreSQL
├── mobile_app/
│   ├── android/                     # Configuración Gradle, R8, Kotlin y networkSecurityConfig
│   ├── assets/                      # Fuentes, contornos municipales y fotos CC0
│   ├── integration_test/            # Prueba integral en Linux
│   ├── lib/
│   │   ├── core/                    # Tema M3, utilidades y módulos DI
│   │   ├── data/                    # Drift/SQLite v5, mappers, repositorios y servicios
│   │   ├── domain/                  # Modelos puros, contratos y casos de uso
│   │   └── presentation/            # BLoC/Cubit, pantallas y widgets responsivos
│   ├── test/                        # Suite de pruebas unitarias, dominio y widgets
│   └── tool/                        # Laboratorios aislados, capturas y verificador APK
├── scripts/
│   ├── android/                     # Asistente interactivo de keystore privado
│   └── windows/                     # Scripts PowerShell de entorno, app y backend
└── docs/                            # Arquitectura, diagramas, guías, defensa y capturas
```

---

## Limitaciones actuales y pendientes

- **Firma Release privada:** falta generar/registrar `android/key.properties` del equipo para compilar `app-release.apk` con `apksigner` y `mapping.txt`.
- **Dispositivos físicos Android:** pendientes las pruebas de campo en dos teléfonos reales en modo avión (cámara, audio, GPS, notificaciones, actualización `adb install -r` sin desinstalar y piloto de 7 días en Tarija).
- **Segundo plano restringido:** mientras Android detenga el proceso (Doze), no se garantiza sincronización inmediata; se reanuda al abrir la app o volver de suspensión.

---

## Equipo PPG — Power One y documentación

**Docente:** Ing. Nelson Huanca Victoria · **Asignatura:** Aplicaciones Móviles I (`SIS-0180`) · **UPDS Sede Tarija**

| Integrante | Usuario GitHub | Rol |
|---|---|---|
| Carlos Mauricio Aramayo Castillo | `@Dracko23` | Coordinador / Tech Lead |
| Vladimir Sanchez Alcoba | `@vladimir865` | Co-Líder Técnico |
| Estip Josué López Farfán | `@JosueLopez21` | Desarrollo |
| Daniel Cazon | `@danicazon12` | Desarrollo |
| Bismark Delgado | `delgadooropezabismark-bot` | Desarrollo |

**Documentación completa:**
[Guía Windows](docs/GUIA_INSTALACION_WINDOWS.md) ·
[Guía Android](docs/GUIA_RAPIDA_ANDROID.md) ·
[Backend Windows](docs/GUIA_BACKEND_WINDOWS.md) ·
[Solución de problemas](docs/SOLUCION_PROBLEMAS.md) ·
[Arquitectura](docs/ARQUITECTURA.md) ·
[Diagramas (17)](docs/diagramas/README.md) ·
[Matriz académica](docs/MATRIZ_REQUISITOS.md) ·
[Pruebas offline](docs/PRUEBAS_OFFLINE.md) ·
[Defensa (40 preguntas)](docs/DEFENSA_PROYECTO.md) ·
[Guion demo (10 min)](docs/GUION_DEMOSTRACION.md) ·
[Roadmap](docs/ROADMAP.md)
