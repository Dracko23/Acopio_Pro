# Experiencia Bento 2027, Usabilidad y Plan por Etapas ÔÇö AcopioPro Tarija (Etapa 1)

**Responsable:** `@vladimir865`  
**Alcance:** Lineamientos de dise├▒o UI/UX Bento 2027 optimizados para trabajo rural de madrugada, criterios de seguridad de datos y hoja de ruta incremental por etapas.

---

## 1. Principios de Dise├▒o Bento 2027 para Campo Rural
- **Identidad visual de alto contraste:** Esmeralda Profundo (`#0B3B36`) como base de confianza, Cobre (`#D95D39`) reservado para alertas sanitarias y acciones cr├¡ticas, y Alabastro (`#F6F8F7`) para legibilidad sin fatiga a plena luz o de madrugada.
- **Tarjetas Bento con jerarqu├¡a clara:** Cada tarjeta resume un ├║nico dato accionable (Litros del d├¡a, Monto estimado Bs., Lotes pendientes de env├¡o, Alertas t├®rmicas) evitando pantallas saturadas.
- **Ergonom├¡a de campo ("Modo Madrugada"):** Controles t├íctiles amplios (`>= 48 dp`) para uso con manos h├║medas o guantes y lenguaje cotidiano del rubro ("Registrar entrega", "Pendiente de env├¡o", "Conciliar tanque").
- **Trazabilidad QR en un toque:** Escaneo o generaci├│n autom├ítica de QR por bid├│n al completar una entrega sin internet.

## 2. Criterios de Usabilidad, Seguridad y Calidad
- **Resiliencia ante cortes:** Toda transacci├│n de entrega + control de calidad se confirma at├│micamente en SQLite local antes de mostrar el comprobante.
- **Protecci├│n de datos en reposo:** Credenciales y configuraci├│n de convenio resguardadas mediante almacenamiento cifrado local (`FlutterSecureStorage`) y rutas relativas para evidencias.
- **Control colaborativo:** Repositorio privado con revisi├│n de Pull Requests por `@Dracko23`, `.gitignore` limpio y separaci├│n estricta por rama personal.

## 3. Cronograma Incremental por Etapas (`etapas/`)
| Etapa | Objetivo principal | Criterio de cierre |
|---|---|---|
| **Etapa 1 ÔÇö Arquitectura y Planificaci├│n 2027** | Estructura limpia de carpetas, README visual con 6 diagramas editables y 4 documentos modulares en `develop` | Aprobaci├│n de los 4 PRs del equipo en `develop` e integraci├│n a `main` |
| **Etapa 2 ÔÇö N├║cleo M├│vil Offline-First** | Implementaci├│n Flutter (`core/data/domain/presentation`), SQLite CRUD completo + reinicio, UDF, mapa offline, tarifas Bs. y Verificaci├│n Activa | Pruebas en verde, persistencia verificada tras reinicio y evidencias reales |
| **Etapa 3 ÔÇö Sincronizaci├│n Diferida y Planta** | API REST, PostgreSQL central, upsert idempotente `UUID` y conciliaci├│n de mermas por tanque | Flujo completo campo offline ÔåÆ servidor central |
| **Etapa 4 ÔÇö Liquidaciones y Piloto Tarija** | Liquidaciones quincenales automatizadas, comprobantes digitales y expansi├│n a nuevas comunidades | Validaci├│n operativa en asociaci├│n piloto de Tarija |
