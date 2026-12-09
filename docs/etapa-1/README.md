# Etapa 1 — Diseño, Planificación y Arquitectura (AcopioPro Tarija)

Este directorio reúne los artefactos técnicos y de planificación que definen el diseño de **AcopioPro Tarija** antes de iniciar el desarrollo de software en la Etapa 2.

---

## 1. Diagramas de arquitectura y modelado (`diagramas/`)

| N.º | Artefacto | Propósito |
|---:|---|---|
| 01 | [01_actores_casos_uso.png](diagramas/01_actores_casos_uso.png) | Actores operativos y administrativos del acopio rural y casos de uso clave del producto. |
| 02 | [02_modelo_conceptual_er.png](diagramas/02_modelo_conceptual_er.png) | Entidades del dominio agroindustrial, relaciones y adaptabilidad a múltiples comunidades. |
| 03 | [03_diagrama_clases_uml.png](diagramas/03_diagrama_clases_uml.png) | Clases de dominio con atributos, operaciones de negocio, composición y estados de sincronización. |
| 04 | [04_esquema_fisico_bd.png](diagramas/04_esquema_fisico_bd.png) | Esquema relacional físico (PK UUID, FK `RESTRICT`/`CASCADE`, índices y soporte offline-first). |
| 05 | [05_arquitectura_offline_first.png](diagramas/05_arquitectura_offline_first.png) | Arquitectura por capas orientada a operación sin señal en campo y sincronización diferida. |
| — | [Diagramas_AcopioPro.drawio](diagramas/Diagramas_AcopioPro.drawio) | Fuente editable multipágina (5 pestañas) compatible con diagrams.net / draw.io. |

---

## 2. Espacios asignados para los Pull Requests del equipo (`plantillas/`)

Cada colaborador crea su rama personal desde **`develop`** y abre un Pull Request hacia **`develop`** incorporando su archivo exclusivo dentro de `docs/etapa-1/plantillas/`:

| Colaborador GitHub | Rama personal | Archivo destino |
|---|---|---|
| `@Dracko23` *(Líder)* | `Mauricio-Aramayo` | Estructura base, `README.md` y `docs/etapa-1/diagramas/*` |
| `@JosueLopez21` | `Josue-Lopez` | `docs/etapa-1/plantillas/01_requisitos_y_flujos_ux.md` |
| `@danicazon12` | `Dani-Cazon` | `docs/etapa-1/plantillas/02_reglas_negocio_y_calidad.md` |
| `delgadooropezabismark-bot` | `Bismark-Delgado` | `docs/etapa-1/plantillas/03_diccionario_de_datos.md` |
| `@vladimir865` | `Vladimir-865` | `docs/etapa-1/plantillas/04_matriz_riesgos_y_cronograma.md` |
