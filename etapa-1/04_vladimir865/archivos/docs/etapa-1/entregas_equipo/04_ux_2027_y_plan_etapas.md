# Experiencia Bento 2027, Usabilidad y Plan por Etapas — AcopioPro Tarija (Etapa 1)

**Responsable:** `@vladimir865`  
**Alcance:** Lineamientos de diseño UI/UX Bento 2027 optimizados para trabajo rural de madrugada, criterios de seguridad de datos y hoja de ruta incremental por etapas.

---

## 1. Principios de Diseño Bento 2027 para Campo Rural
- **Identidad visual de alto contraste:** Esmeralda Profundo (`#0B3B36`) como base de confianza, Cobre (`#D95D39`) reservado para alertas sanitarias y acciones críticas, y Alabastro (`#F6F8F7`) para legibilidad sin fatiga a plena luz o de madrugada.
- **Tarjetas Bento con jerarquía clara:** Cada tarjeta resume un único dato accionable (Litros del día, Monto estimado Bs., Lotes pendientes de envío, Alertas térmicas) evitando pantallas saturadas.
- **Ergonomía de campo ("Modo Madrugada"):** Controles táctiles amplios (`>= 48 dp`) para uso con manos húmedas o guantes y lenguaje cotidiano del rubro ("Registrar entrega", "Pendiente de envío", "Conciliar tanque").
- **Trazabilidad QR en un toque:** Escaneo o generación automática de QR por bidón al completar una entrega sin internet.

## 2. Criterios de Usabilidad, Seguridad y Calidad
- **Resiliencia ante cortes:** Toda transacción de entrega + control de calidad se confirma atómicamente en SQLite local antes de mostrar el comprobante.
- **Protección de datos en reposo:** Credenciales y configuración de convenio resguardadas mediante almacenamiento cifrado local (`FlutterSecureStorage`) y rutas relativas para evidencias.
- **Control colaborativo:** Repositorio privado con revisión de Pull Requests por `@Dracko23`, `.gitignore` limpio y separación estricta por rama personal.

## 3. Cronograma Incremental por Etapas (`etapas/`)
| Etapa | Objetivo principal | Criterio de cierre |
|---|---|---|
| **Etapa 1 — Arquitectura y Planificación 2027** | Estructura limpia de carpetas, README visual con 6 diagramas editables y 4 documentos modulares en `develop` | Aprobación de los 4 PRs del equipo en `develop` e integración a `main` |
| **Etapa 2 — Núcleo Móvil Offline-First** | Implementación Flutter (`core/data/domain/presentation`), SQLite CRUD completo + reinicio, UDF, mapa offline, tarifas Bs. y Verificación Activa | Pruebas en verde, persistencia verificada tras reinicio y evidencias reales |
| **Etapa 3 — Sincronización Diferida y Planta** | API REST, PostgreSQL central, upsert idempotente `UUID` y conciliación de mermas por tanque | Flujo completo campo offline → servidor central |
| **Etapa 4 — Liquidaciones y Piloto Tarija** | Liquidaciones quincenales automatizadas, comprobantes digitales y expansión a nuevas comunidades | Validación operativa en asociación piloto de Tarija |
