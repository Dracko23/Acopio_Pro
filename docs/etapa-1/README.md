# Etapa 1 — Diseño, Negocio y Arquitectura (`AcopioPro Tarija`)

Esta carpeta concentra la base arquitectónica y documental oficial de **Etapa 1** en la rama `develop`, diseñada para construir en la **Etapa 2** una aplicación móvil **Flutter Offline-First** comercialmente viable en Tarija y alineada al 100 % con los criterios de evaluación de la asignatura (`SIS-0180`).

## Contenido disponible en `develop`

1. **[`00_ARQUITECTURA_Y_NEGOCIO_TARIJA.md`](00_ARQUITECTURA_Y_NEGOCIO_TARIJA.md):**
   - Análisis real del sector lechero en Tarija 2025–2026 (`RM 175/2026`, cuenca San Lorenzo / Cercado, PROLAC, PIL, EBA y FDPT).
   - Propuesta comercial: tarifas/bonos configurables por convenio, semáforo sanitario en vivo, comprobante offline y UX rural "modo madrugada".
   - Estrategia formal de **3 capas de datos** (Memoria RAM / Local Offline-First / Remota).
   - Especificación de **UI Declarativa (`UI = f(Estado)`) + Ciclo Cerrado UDF** y **Active Recall operativo en campo**.
2. **[`diagramas/`](diagramas/):**
   - `01_actores_casos_uso.png` — Actores reales y 12 casos de uso comerciales.
   - `02_modelo_conceptual_er.png` — Modelo Entidad-Relación (incluye comunidades y liquidaciones).
   - `03_diagrama_clases_uml.png` — Clases de dominio, métodos y `EstadoSincronizacion`.
   - `04_esquema_fisico_bd.png` — Esquema relacional `UUID` (`ON DELETE RESTRICT` / `CASCADE`).
   - `05_arquitectura_offline_first.png` — Arquitectura móvil por capas + plataforma central futura.
   - `Diagramas_AcopioPro.drawio` — Fuente multipágina editable (5 pestañas compatibles con `diagrams.net`).
3. **[`plantillas/`](plantillas/):**
   - Carpeta reservada para recibir mediante **Pull Request hacia `develop`** los 4 aportes individuales publicados en la rama **`etapas`** (`etapa-1/`):
     - `01_requisitos_y_flujos_ux.md` (`@JosueLopez21` — rama `Josue-Lopez`)
     - `02_reglas_negocio_y_calidad.md` (`@danicazon12` — rama `Dani-Cazon`)
     - `03_diccionario_de_datos.md` (`delgadooropezabismark-bot` — rama `Bismark-Delgado`)
     - `04_matriz_riesgos_y_cronograma.md` (`@vladimir865` — rama `Vladimir-865`)
