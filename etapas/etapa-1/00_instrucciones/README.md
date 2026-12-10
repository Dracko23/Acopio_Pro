# Etapa 1 — Organización Académica y Técnica (LactoRuta Tarija)

**Asignatura:** Aplicaciones Móviles I (`SIS-0180`) · **UPDS Sede Tarija**  
**Docente:** Ing. Nelson Huanca Victoria  
**Actividad académica de referencia:** Continuidad de Actividad 3 (*Definición de la Intención del Producto*) y desarrollo de Actividad 5 (*Primera Versión Funcional: BD Local + UI Declarativa + UDF + Active Recall*)

---

## 1. Mapa de Carpetas de la Etapa 1

| Carpeta | Contenido y propósito | Responsable principal |
|---|---|---|
| `00_instrucciones/` | Reglas de trabajo, flujo Git y resolución de contradicciones | `@Dracko23` |
| `01_definicion_proyecto/` | Visión del producto, problemática real y contexto lechero de Tarija | `@Dracko23` + `@JosueLopez21` |
| `02_requisitos/` | Actores, casos de uso, RF/RNF, criterios de aceptación y ODS 8 y 9 | `@danicazon12` |
| `03_modelado/` | Modelo conceptual, UML, lógico 3FN, clases POCO y 5 diagramas 1:1 | `delgadooropezabismark-bot` |
| `04_arquitectura/` | Arquitectura *offline-first*, 3 capas, UI Declarativa y ciclo UDF | `@vladimir865` |
| `05_persistencia/` | SQLite/Drift, claves UUID, `ON DELETE CASCADE`, `estadoOperativo` vs `estadoSync` | `delgadooropezabismark-bot` |
| `06_active_recall/` | Diseño del módulo *Verificación Operativa de Calidad* (Active Recall) | `@vladimir865` |
| `07_diseno_ui/` | Identidad visual AgriTech, paleta y pantallas (Etapa 1 vs. futuro) | `@vladimir865` |
| `08_informe/` | Informe académico editable `.docx` (con espacios para capturas) y `.pdf` | `@Dracko23` (consolidación equipo) |
| `09_evidencias/` | Separación entre evidencias técnicas disponibles y evidencias pendientes | Todo el equipo |
| `10_paquetes_integrantes/` | 5 paquetes delimitados sin conflictos para trabajo por Pull Request | Cada integrante |

---

## 2. Registro de Contradicciones Detectadas y Decisiones Tomadas (Regla 2.10)

1. **Conformación de equipo (5 integrantes vs. 3–4 en consignas oficiales):** Las guías PDF de Actividad 3 y Actividad 5 establecen grupos de 3 a 4 personas. El repositorio cuenta con 5 colaboradores reales (`@Dracko23`, `@JosueLopez21`, `@danicazon12`, `delgadooropezabismark-bot` y `@vladimir865`). Esta diferencia se declara explícitamente para autorización del docente titular.
2. **Identidad anterior (`AcopioPro 2027`) vs. producto actual (`LactoRuta Tarija`):** Los commits previos (`0c67eb4`, `0ee537c`) contenían diagramas y paquetes bajo el nombre *AcopioPro 2027*. Se retiran esos archivos obsoletos de `main` y `etapas` para mantener coherencia 100 % con el dominio lechero de **LactoRuta Tarija** y las 7 entidades base de Actividad 3 (más `Jornada`).
3. **Separación entre rama `main` limpia y desarrollo en curso:** `main` queda exclusivamente como presentación oficial y estructura vacía `.gitkeep`; `etapas` aloja la planificación y paquetes de cada fase; `develop` integra los Pull Requests del equipo; y la base funcional Flutter construida localmente por `@Dracko23` permanece resguardada en su rama personal `feat/carlos-aramayo-etapa-1` y en respaldo externo hasta su integración ordenada.
4. **Acceso del docente al repositorio privado:** El repositorio `Dracko23/Acopio_Pro` es privado; el coordinador debe agregar al docente en GitHub antes de la evaluación.
