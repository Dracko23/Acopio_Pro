# AcopioPro Tarija

**Plataforma móvil comercial _offline-first_ para gestión de acopio agroindustrial, control de calidad en origen, conciliación de mermas y liquidaciones transparentes en el Valle Central de Tarija.**

- **Asignatura:** Aplicaciones Móviles I (`SIS-0180`) — UPDS Sede Tarija
- **Docente:** Ing. Nelson Huanca Victoria
- **Repositorio oficial:** https://github.com/Dracko23/Acopio_Pro
- **Estado actual en `main`:** Base inicial del proyecto (`README.md`, gobierno de repositorio y estructura de carpetas). La arquitectura detallada y los diagramas se encuentran en la rama **`develop`** y los paquetes de tareas por etapas en la rama **`etapas`**.

---

## 1. Problemática Real en Tarija (Contexto 2025–2026)

En las principales zonas productoras de leche del departamento de Tarija —especialmente **San Lorenzo (provincia Méndez)** y comunidades rurales de **Cercado, Arce y Padcaya**— la recolección se realiza de madrugada (`04:30` a `07:30`) por rutas donde la cobertura móvil 4G es intermitente o nula.

- **Nuevo escenario económico 2026 (`RM 175/2026`):** Al eliminarse la franja estatal fija de precios de leche cruda, productores, asociaciones y plantas procesadoras negocian libremente tarifas según costos reales y **calidad verificable**.
- **Pérdidas que controla AcopioPro Tarija:**
  1. **Contaminación de cisterna:** Un solo bidón con acidez (prueba de alcohol 72 % positiva) o temperatura `> 10 °C` arruina cientos de litros recolectados.
  2. **Mermas no conciliadas:** Diferencias sin rastro entre litros anotados en cuadernos húmedos en finca y litros medidos en tanque receptor.
  3. **Reclamos en liquidaciones quincenales:** Falta de comprobante claro en Bolivianos (Bs.) diferenciando entregas aprobadas, bonificaciones por frío óptimo (`<= 4,0 °C`) y rechazos documentados.
  4. **Parálisis sin señal 4G:** Aplicaciones dependientes de internet obligan a doble digitación en oficina.

---

## 2. Propuesta de Valor y Pilares Técnicos

1. **100 % Offline-First (3 capas de datos):**
   - **Memoria (RAM — UDF):** Estados inmutables como única fuente de verdad (`UI = f(Estado)`), filtros instantáneos y semáforo sanitario en tiempo real.
   - **Persistencia Local (SQLite / Drift + almacenamiento seguro):** Guardado atómico en el dispositivo con claves `UUID`, integridad referencial (`ON DELETE CASCADE` / `RESTRICT`) y `estado_sync = 'PENDIENTE'` que sobrevive a cierres, reinicios y falta de señal.
   - **Respaldo Remoto (Etapa 3):** Sincronización diferida idempotente por `UUID` al recuperar conectividad 4G/Wi-Fi.
2. **Active Recall Operativo en Campo (sin formato escolar):**
   - **Confirmación activa en recepción:** Ante alertas críticas (`> 8 °C` o fallo de alcohol), el operario evoca el protocolo/umbral antes de revelar la norma oficial y confirmar el registro.
   - **Repaso rápido de protocolo:** Tarjetas operativas (cadena de frío, higiene, mastitis, densidad) con respuesta oculta, comparación y autoevaluación persistida en SQLite (`Olvidado / Bien / Fácil`).
3. **Tarifas y Bonos Configurables por Convenio (`RM 175/2026`):** Sin precios rígidos en código; cada asociación define su precio base por litro y bono por calidad, adaptable además a nuevas comunidades y rubros rurales de Tarija.
4. **UX Rural ("Modo Madrugada"):** Botones amplios, alto contraste para exteriores y lenguaje cotidiano del productor.

---

## 3. Estructura Base del Repositorio

```text
Acopio_Pro/
├── .github/
│   ├── CODEOWNERS                    # Revisión obligatoria por @Dracko23
│   └── pull_request_template.md      # Plantilla estándar de Pull Request hacia develop
├── .gitignore                        # Exclusiones limpias (Flutter, Android/iOS, temporales)
├── README.md                         # Visión comercial, pilares técnicos y guía de ramas
├── docs/
│   ├── etapa-1/                      # Diseño, arquitectura, negocio Tarija y diagramas (en develop)
│   │   ├── diagramas/
│   │   └── plantillas/               # Destino de los 4 PRs de planificación del equipo
│   └── etapa-2/                      # Documentación, pruebas y evidencias de la app móvil
└── mobile_app/                       # Reservado para Etapa 2 (App Flutter SQLite + UDF + Active Recall)
```

---

## 4. Plan Incremental por Etapas

| Etapa | Enfoque | Estado |
|---|---|---|
| **Etapa 1 — Diseño, Negocio y Arquitectura** | Estructura base en `main`, arquitectura + 5 diagramas editables en `develop`, paquetes del equipo en `etapas/etapa-1/` | **En curso** |
| **Etapa 2 — App Móvil Offline-First (MVP)** | Flutter Material 3, SQLite/Drift con CRUD completo y persistencia tras reinicio, ciclo cerrado UDF, semáforo sanitario, tarifas por convenio y Active Recall operativo | Planificada |
| **Etapa 3 — Sincronización y Planta** | API REST, PostgreSQL central, sincronización diferida idempotente (`UUID`) y conciliación de mermas por tanque | Futura |
| **Etapa 4 — Liquidaciones y Escalado Comercial** | Liquidaciones quincenales automatizadas, comprobantes digitales y expansión multi-comunidad | Futura |

---

## 5. Equipo y Estrategia Oficial de Ramas

| N.º | Integrante | Usuario GitHub | Rama personal | Responsabilidad en Etapa 1 |
|---|---|---|---|---|
| 1 | Carlos Mauricio Aramayo Castillo | `@Dracko23` | `Mauricio-Aramayo` | Líder, estructura base, arquitectura y 5 diagramas |
| 2 | Estip Josué López Farfán | `@JosueLopez21` | `Josue-Lopez` | Requisitos funcionales/no funcionales y flujos UX |
| 3 | Integrante 3 *(nombre por confirmar)* | `@danicazon12` | `Dani-Cazon` | Reglas de negocio, tarifas/bonos y calidad |
| 4 | Integrante 4 *(nombre por confirmar)* | `delgadooropezabismark-bot` | `Bismark-Delgado` | Diccionario de datos y persistencia en 3 capas |
| 5 | Integrante 5 *(nombre por confirmar)* | `@vladimir865` | `Vladimir-865` | Matriz de riesgos y cronograma incremental |

### Flujo de trabajo en GitHub
- **`main` *(protegida)*:** Versión oficial aprobada. Solo `@Dracko23` integra desde `develop` mediante Pull Request.
- **`develop` *(protegida)*:** Rama de integración del equipo con la arquitectura técnica; recibe todos los Pull Requests de las ramas personales.
- **`etapas` *(sin protección)*:** Rama de distribución donde se publican las carpetas de tareas por etapa (`etapa-1/`, luego `etapa-2/`, etc.).
- **Ramas personales:** Cada integrante sale desde `develop`, extrae su archivo desde `origin/etapas`, hace commit limpio y abre Pull Request hacia **`develop`** asignando a `@Dracko23` como revisor.
