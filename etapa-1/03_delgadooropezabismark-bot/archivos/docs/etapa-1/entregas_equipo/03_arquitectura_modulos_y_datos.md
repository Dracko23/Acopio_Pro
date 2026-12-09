# Arquitectura de Módulos, Dominio y Persistencia — AcopioPro Tarija (Etapa 1)

**Responsable:** `delgadooropezabismark-bot`  
**Referencias gráficas:** [`../diagramas/04_esquema_fisico_bd.png`](../diagramas/04_esquema_fisico_bd.png) · [`../diagramas/05_arquitectura_offline_first.png`](../diagramas/05_arquitectura_offline_first.png)

---

## 1. Organización Modular (`mobile_app/` — Clean Architecture)
| Capa / Carpeta | Responsabilidad arquitectónica |
|---|---|
| `lib/core/` (`theme`, `utils`) | Paleta 2027 (`#0B3B36`, `#D95D39`, `#F6F8F7`), generador QR/lote (`TAR-SL-YYYYMMDD-NNN`) y validadores puros. |
| `lib/domain/` (`models`, `usecases`) | Entidades inmutables del dominio agroindustrial y casos de uso desacoplados de la UI y del motor SQL. |
| `lib/data/` (`local`, `remote`, `repositories`) | Persistencia SQLite (Drift), almacenamiento cifrado de sesión, cliente remoto futuro y repositorios. |
| `lib/presentation/` (`bloc`, `screens`, `widgets`) | Flujo Unidireccional (UDF): eventos → BLoC → estado inmutable → vistas declarativas (`UI = f(Estado)`). |

## 2. Entidades del Dominio, Claves PK/FK y Reglas de Integridad
| Tabla | Clave Primaria | Claves Foráneas y Regla | Uso operativo |
|---|---|---|---|
| `rutas_acopio` | `id` (`UUID`) | — | Recorridos y polígonos de cobertura por comunidad. |
| `productores` | `id` (`UUID`) | `ruta_acopio_id` (`RESTRICT`) | Padrón rural con `codigo_productor` único y coordenadas de finca. |
| `recolectores` | `id` (`UUID`) | — | Operarios móviles y código de vehículo cisterna. |
| `centros_acopio` | `id` (`UUID`) | — | Centros y plantas receptoras con capacidad y temperatura objetivo. |
| `tarifas_convenio` | `id` (`UUID`) | `centro_acopio_id` (`RESTRICT`) | Tarifa base (`Bs./L`) y bono por frío configurables (`RM 175/2026`). |
| `entregas_leche` | `id` (`UUID`) | `productor_id` (`RESTRICT`), `recolector_id` (`RESTRICT`) | Registro central offline: lote QR único, litros, GPS y `estado_sync`. |
| `controles_calidad` | `id` (`UUID`) | `entrega_leche_id` (`CASCADE`) | Composición `1:1..*`: temperatura, alcohol 72 %, densidad y motivo rechazo. |
| `detalles_recepcion_planta` | `id` (`UUID`) | `entrega_leche_id` (`CASCADE`), `centro_acopio_id` (`RESTRICT`) | Conciliación `N:M` finca-tanque para cálculo exacto de mermas. |

## 3. Persistencia Híbrida en 3 Capas
- **Memoria (RAM — UDF):** Estado inmutable en vivo para renderizado instantáneo sin consultas SQL desde la vista.
- **Local Offline-First:** SQLite con `PRAGMA foreign_keys = ON`, claves `UUID v4`, `estado_sync = 'PENDIENTE'` y caché vectorial offline (`assets/mapas_offline/`).
- **Sincronización Remota *(Etapa 3)*:** Upsert idempotente por `UUID` al recuperar conectividad 4G/Wi-Fi.
