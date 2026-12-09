# Arquitectura Comercial y Técnica — AcopioPro Tarija (Etapa 1)

**Responsable:** Carlos Mauricio Aramayo Castillo (`@Dracko23`)  
**Rama de integración:** `develop`  
**Propósito:** Definir la estructura de negocio adaptada a la realidad 2026 de Tarija, la persistencia en 3 capas, el diseño reactivo `UI Declarativa + UDF` y el enfoque operativo de **Active Recall** que guiarán el desarrollo de la Etapa 2.

---

## 1. Realidad del Sector Lechero en Tarija (2025–2026)

- **Geografía productiva:** La provincia **Méndez (San Lorenzo: Tomatitas, Coimata, Erquis, Canasmoro, Rancho Norte)** junto a **Cercado (Tolomosa, San Jacinto, Yesera)**, **Arce** y **Padcaya** concentran la producción lechera articulada en asociaciones locales y la **FDPT** (Federación Departamental de Productores de Leche de Tarija).
- **Canales reales de acopio:** Alrededor del 80 % entrega a industrias privadas/locales (**PROLAC**, **PIL**) con exigencias estrictas de inocuidad, y el resto ha comercializado con la planta estatal **EBA (San Lorenzo)**, expuesta a demoras de pago y logística.
- **Hito regulatorio 2026 (`Resolución Ministerial 175/2026`):** En marzo de 2026 se eliminó la franja estatal fija de precios (anteriormente congelada en Bs 3,55 y luego Bs 4,50 en valles). Hoy productores e industrias **negocian libremente el precio por litro** según costos reales (forraje, balanceado, sanidad contra mastitis, transporte) y **calidad comprobable**.
- **Problema operativo que resolvemos:** A las `04:30–07:30` de la madrugada no hay señal 4G continua en las comunidades rurales. El uso de cuadernos húmedos o WhatsApp genera:
  1. Riesgo de mezclar un bidón ácido (`alcohol 72 %` positivo o `> 10 °C`) y perder toda la cisterna.
  2. Mermas no explicadas entre litros anotados en finca y litros medidos en planta.
  3. Desconfianza y reclamos en las liquidaciones quincenales en Bolivianos (Bs.).
  4. Olvido de parámetros sanitarios por operarios nuevos durante la ruta sin internet.

---

## 2. Diferenciadores Comerciales de AcopioPro Tarija

| Diferenciador | Beneficio directo para asociaciones y productores | Etapa |
|---|---|---|
| **Tarifas y bonos por convenio (`RM 175/2026`)** | Catálogo editable por asociación (precio base Bs./L + bono por frío óptimo `<= 4,0 °C`), sin precios quemados en código. | Etapa 2 |
| **Semáforo sanitario en tiempo real** | Feedback inmediato al digitar temperatura/alcohol: `Óptimo (<= 4 °C)`, `Aceptable (<= 6 °C)`, `Alerta (> 8 °C)`, `Rechazo (> 10 °C o alcohol cortado)` con motivo obligatorio. | Etapa 2 |
| **Comprobante instantáneo offline** | Resumen visible al instante para el productor con sus litros aprobados, rechazos y estimado quincenal en Bs. | Etapa 2 |
| **Active Recall operativo en campo** | Evita errores humanos de madrugada sin parecer un examen escolar: confirmación activa en alertas + repaso rápido de 30 s antes de salir a ruta. | Etapa 2 |
| **UX "Modo Madrugada"** | Botones grandes para guantes/manos húmedas, alto contraste para exteriores y lenguaje cotidiano ("Registrar entrega", "Pendiente de envío"). | Etapa 2 |
| **Catálogo multi-comunidad / multi-rubro** | Comunidades, rutas y umbrales de calidad viven en tablas configurables, permitiendo escalar a Uriondo, Padcaya o nuevos rubros (uva, miel, quesos). | Etapa 2–4 |

---

## 3. Estrategia de Persistencia en 3 Capas

| Capa | Tecnología | Qué almacena y cómo protege los datos |
|---|---|---|
| **1. Memoria (RAM — UDF)** | `flutter_bloc` + `Equatable` (estados inmutables) | Única fuente de verdad para dibujar la pantalla (`UI = f(Estado)`): lista filtrada, búsqueda activa, KPIs del día, estado del semáforo y fase actual del Active Recall. |
| **2. Local Offline-First (Disco)** | **SQLite vía Drift** + `SharedPreferences` / `FlutterSecureStorage` + almacenamiento local de evidencias | Persiste en el teléfono las entidades (`comunidades`, `rutas_acopio`, `productores`, `recolectores`, `centros_acopio`, `entregas_leche`, `controles_calidad`, `detalles_recepcion_planta`, `tarifas_convenio`, `tarjetas_protocolo_recall`) con `UUID v4`, `PRAGMA foreign_keys = ON`, `ON DELETE CASCADE` en composición y `estado_sync = 'PENDIENTE'`. **Sobrevive al cierre total y reinicio sin señal.** |
| **3. Remota (Nube / Planta)** | API REST + PostgreSQL central *(Etapa 3)* | Sincronización diferida e **idempotente por UUID** (`PENDIENTE -> SINCRONIZADO`) al recuperar cobertura 4G/Wi-Fi, consolidando mermas por tanque y liquidaciones multi-ruta. |

---

## 4. Diseño Reactivo: UI Declarativa + Ciclo Cerrado UDF

La interfaz **nunca ejecuta SQL ni modifica listas manualmente**. Cada interacción sigue un ciclo estricto en un solo sentido:

```text
[Vista Declarativa UI = f(Estado)]
        │  despacha Evento / Intent (ej. RegistrarEntregaEvent, FiltrarLotesEvent, RevelarNormaEvent)
        ▼
[BLoC / Gestor de Estado]
        │  aplica reglas de negocio y delega CRUD al Repositorio Local (SQLite Drift)
        ▼
[Nuevo Estado Inmutable]  ──►  reconstruye automáticamente la interfaz
```

### Conjuntos de Estado Planificados para Etapa 2
1. **`AcopioState`:** `entregas`, `filtroActivo`, `terminoBusqueda`, `litrosAprobadosHoy`, `montoEstimadoBs`, `pendientesSync`, `cargando`, `mensajeError`.
2. **`CalidadRecallState`:** `tarjetas`, `indiceActual`, `respuestaUsuario`, `fase` (`oculta` → `revelada` → `completada`), `puntajeDominio`, `requiereConfirmacionActiva`.
3. **`SesionRutaState`:** `comunidadActiva`, `rutaActiva`, `tarifaBaseBs`, `bonoFrioBs`, `modoOffline`.

---

## 5. Diseño del Módulo Active Recall Operativo (No Escolar)

Cumple de forma útil y realista ambos enfoques del paradigma **Active Recall**:
1. **Confirmación Activa en Control de Calidad (durante el CRUD):** Si un operario intenta registrar una entrega con temperatura `> 8 °C` o prueba de alcohol positiva, la app bloquea el guardado momentáneamente y solicita evocar el umbral/acción correcta antes de revelar la norma oficial y confirmar la decisión.
2. **Guía Activa de Protocolo (30 s antes de iniciar ruta):** Tarjetas situacionales reales de Tarija (cadena de frío, alcohol 72 %, mastitis, densidad `1,028–1,033 g/mL`, envases de acero/aluminio, registro offline `PENDIENTE`).
   - En fase **`oculta`**, la norma oficial **no se renderiza** y el botón de revelar permanece bloqueado hasta que el usuario ingrese/seleccione su recuerdo.
   - En fase **`revelada`**, compara `"Tu recuerdo"` vs. `"Norma oficial"` + explicación práctica y exige autoevaluación (`Olvidado / Bien / Fácil`) que se guarda en SQLite para reforzar primero los protocolos olvidados.

---

## 6. Alineación con ODS y Rúbrica de Evaluación (Meta 100/100)

- **ODS 8 (Trabajo decente y crecimiento económico):** Liquidaciones transparentes en Bs., reducción de mermas y capacitación práctica de operarios rurales.
- **ODS 9 (Industria, innovación e infraestructura):** Infraestructura móvil resiliente *offline-first* optimizada para teléfonos Android de gama media/baja.
- **Hoja de ruta hacia la nota 100/100 en la primera versión funcional (Etapa 2):**
  - *35 pts:* SQLite/Drift local + CRUD completo (Create, Read con filtro/búsqueda, Update, Delete con confirmación) + persistencia tras reinicio.
  - *35 pts:* UI Declarativa + UDF estricto + Active Recall operativo en campo.
  - *30 pts:* Repositorio GitHub ordenado con commits equitativos de los integrantes + Informe de Estado en PDF con capturas reales y tabla de validación.
