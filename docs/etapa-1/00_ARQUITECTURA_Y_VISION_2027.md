# Arquitectura Modular y Visión 2027 — AcopioPro Tarija (Etapa 1)

**Coordinador y Arquitecto:** Carlos Mauricio Aramayo Castillo (`@Dracko23`)  
**Repositorio:** `Dracko23/Acopio_Pro` *(Privado — acceso habilitado para el equipo y el docente)*  
**Estado:** **Etapa 1 — Arquitectura, Diseño y Planificación 2027** *(estructura modular lista, sin código fuente prematuro)*

---

## 1. Realidad del Sector Productivo en Tarija (2025–2027)

En la cuenca lechera del Valle Central de Tarija —específicamente en **San Lorenzo (provincia Méndez: Tomatitas, Coimata, Erquis, Canasmoro, Rancho Norte)** y comunidades rurales de **Cercado (Tolomosa, San Jacinto, Yesera)**, además de **Arce y Padcaya**— las rutas de recolección operan de madrugada (`04:30` a `07:30`) en zonas sin cobertura móvil 4G continua.

- **Libre negociación por calidad (`RM 175/2026`):** Al dejarse sin efecto la franja estatal fija de precios de leche cruda en Bolivia, productores, asociaciones y plantas procesadoras (como **PROLAC** y **PIL**) negocian precios en función de costos reales y **calidad verificable**.
- **Pérdidas económicas que ataca AcopioPro Tarija:**
  1. **Contaminación de cisterna (`2.000 L`):** Un solo bidón con acidez (coagulación en prueba de alcohol al 72 %) o temperatura `> 10,0 °C` inutiliza toda la carga recolectada durante la madrugada.
  2. **Mermas no conciliadas:** Diferencias sin rastro entre litros anotados en cuadernos húmedos en finca y litros medidos al descargar en tanque receptor de planta.
  3. **Conflictos en liquidaciones quincenales (`Bs.`):** Falta de transparencia sobre entregas aprobadas, bonificaciones por cadena de frío óptima (`<= 4,0 °C`) y rechazos justificados.
  4. **Parálisis tecnológica sin señal 4G:** Aplicaciones dependientes de internet obligan a doble digitación en oficina.
- **Escalabilidad territorial y multisectorial:** Las comunidades, rutas, tarifas y parámetros de calidad se diseñan como catálogos administrables, permitiendo extender la solución a **Uriondo, Padcaya** o adaptarla a cadenas **vitivinícolas y frutícolas** del departamento.

---

## 2. Novedades Tecnológicas — Visión 2027

1. **Módulo Geográfico / Mapa Offline del Valle Central (`MBTiles` + GPS sin 4G):**
   - Visualización cartográfica local de rutas (*San Lorenzo Norte*, *Valle Coimata*, *Cercado Rural*), pines de productores, **geocercas automáticas (150 m)** para validar la ubicación de entrega sin señal, **mapa de calor de volumen recolectado** y alertas sanitarias georreferenciadas por comunidad.
2. **Control Económico y Pérdidas Evitadas (`Bs.`):**
   - Catálogo configurable de tarifas y bonos por convenio (`RM 175/2026`), cálculo inmediato de liquidación estimada en Bolivianos y prevención temprana de contaminación de cisternas de `2.000 L`.
3. **Verificación Activa de Inocuidad en Campo:**
   - Semáforo sanitario en tiempo real (`<= 4,0 °C` óptimo con bono, `<= 6,0 °C` aceptable, `> 8,0 °C` alerta, `> 10,0 °C` o alcohol positivo rechazo obligatorio con motivo).
   - Protocolo interactivo obligatorio que exige al operario **evocar el umbral y la acción sanitaria antes de revelar la norma oficial** y confirmar lotes críticos, fortaleciendo la operación de campo en personal nuevo.
4. **Trazabilidad QR Finca → Tanque Planta:**
   - Código único por entrega y bidón (`TAR-SL-YYYYMMDD-NNN`) respaldado por `UUID v4`, vinculando productor, coordenadas GPS, evaluación sanitaria, cisterna y conciliación de merma en tanque destino.

---

## 3. Arquitectura de 3 Capas de Datos y Flujo Unidireccional (UDF)

| Capa de Datos | Tecnología Planificada (Etapa 2+) | Rol Exacto en el Sistema |
|---|---|---|
| **1. Memoria (RAM — UDF)** | `flutter_bloc` + estados inmutables (`Equatable`) | Única fuente de verdad para renderizar `UI = f(Estado)`: panel Bento 2027, filtros instantáneos, semáforo en vivo, capas del mapa y fase de verificación activa. **Cero consultas SQL en la vista.** |
| **2. Local Offline-First (Disco)** | **SQLite (Drift)** + almacenamiento cifrado (`FlutterSecureStorage`) + caché cartográfica (`assets/mapas_offline/`) | Persiste entidades relacionales con claves `UUID v4`, `PRAGMA foreign_keys = ON`, `ON DELETE CASCADE` en composición (`Entrega -> ControlCalidad`) y `estado_sync = 'PENDIENTE'`. Sobrevive a cierre total, reinicio y falta de señal. |
| **3. Remota (Consolidación)** | API REST + PostgreSQL central *(Etapa 3)* | Sincronización diferida **idempotente por UUID** al recuperar cobertura 4G/Wi-Fi (`PENDIENTE -> SINCRONIZADO`), conciliando mermas multi-ruta y liquidaciones. |

---

## 4. Clean Architecture Modular (`mobile_app/` — Estructura Limpia)

La carpeta `mobile_app/` queda estructurada desde Etapa 1 únicamente con `.gitkeep` (sin código fuente prematuro), dejando separadas las responsabilidades para la Etapa 2:
- `assets/mapas_offline/` y `assets/iconos/`: recursos locales vectoriales y gráfica de alto contraste para exteriores.
- `lib/core/` (`theme`, `utils`): sistema visual 2027 (`#0B3B36`, `#D95D39`, `#F6F8F7`), generador de lote QR y validadores sanitarios.
- `lib/data/` (`local`, `remote`, `repositories`): base SQLite local, cliente de sincronización diferida futura y repositorios desacoplados.
- `lib/domain/` (`models`, `usecases`): entidades puras del dominio agroindustrial y casos de uso sin dependencia de UI ni SQL.
- `lib/presentation/` (`bloc`, `screens`, `widgets`): gestores de estado UDF, pantallas declarativas y componentes reutilizables.
- `test/` (`data`, `domain`, `presentation`): pruebas unitarias, de persistencia local y de flujo unidireccional.

---

## 5. Catálogo de Diagramas de Arquitectura (`diagramas/`)

1. [`01_actores_casos_uso.png`](diagramas/01_actores_casos_uso.png) — Actores reales y 12 casos de uso comerciales.
2. [`02_modelo_conceptual_er.png`](diagramas/02_modelo_conceptual_er.png) — Modelo conceptual Entidad-Relación del dominio.
3. [`03_diagrama_clases_uml.png`](diagramas/03_diagrama_clases_uml.png) — Clases de dominio, métodos y `EstadoSincronizacion`.
4. [`04_esquema_fisico_bd.png`](diagramas/04_esquema_fisico_bd.png) — Esquema físico relacional `UUID` (`RESTRICT` / `CASCADE`).
5. [`05_arquitectura_offline_first.png`](diagramas/05_arquitectura_offline_first.png) — Arquitectura por capas móvil + plataforma central futura.
6. [`06_mapa_geografico_y_modulos_2027.png`](diagramas/06_mapa_geografico_y_modulos_2027.png) — Visión 2027: Mapa Geográfico Offline del Valle Central de Tarija, Control Económico (Bs.), Verificación Activa y Trazabilidad QR.
7. [`Diagramas_AcopioPro.drawio`](diagramas/Diagramas_AcopioPro.drawio) — Archivo fuente multipágina editable (6 pestañas compatibles con `diagrams.net`).
