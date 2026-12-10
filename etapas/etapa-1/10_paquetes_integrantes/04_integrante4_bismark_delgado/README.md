# Paquete 4 — Modelo de Datos, Relaciones, Clases POCO y Persistencia Local SQLite

- **Responsable:** Bismark Delgado
- **Usuario GitHub:** `delgadooropezabismark-bot`
- **Rama personal:** `feat/bismark-delgado-etapa-1`
- **Rama destino del Pull Request:** `develop`

---

## 1. Objetivo de la Tarea
Documentar en detalle el modelo de datos de **LactoRuta Tarija** (continuidad de las 7 entidades de Actividad 3 + ampliación justificada `Jornada` y soporte Active Recall), sus claves primarias/foráneas, multiplicidades, agregación, composición (`ON DELETE CASCADE`), relaciones N:M, clases POCO y estrategia de persistencia local SQLite con `estadoSync = PENDIENTE`.

## 2. Problemática que Aborda
Asegurar trazabilidad sin pérdidas entre productores, rutas, jornadas, entregas y controles de calidad, garantizando que el modelo de dominio se traduzca 1:1 a SQLite sin relaciones circulares ni inconsistencias al reiniciar el teléfono.

## 3. Archivos Exclusivos que Debe Crear o Modificar
- **Crear:** `etapas/etapa-1/03_modelado/01_modelo_dominio_y_clases_poco.md`
- **Crear:** `etapas/etapa-1/05_persistencia/01_estrategia_sqlite_y_sync.md`
- **Material de referencia (solo lectura):** `etapas/etapa-1/03_modelado/README.md`, `etapas/etapa-1/03_modelado/diagramas/` y `etapas/etapa-1/05_persistencia/README.md`.
- **No tocar:** archivos de otras carpetas ni `README.md` raíz.

## 4. Alcance y Límites
- **Incluye:**
  - Tabla de trazabilidad de las 7 entidades de Actividad 3 + justificación formal de `Jornada` y tablas de Active Recall.
  - Especificación de PK, FK, restricciones `UNIQUE`, multiplicidades, agregación (`RutaAcopio -> Productor`), composición (`EntregaLeche -> ControlCalidad` con `ON DELETE CASCADE`) y clases asociativas N:M (`DetalleRecepcionPlanta` y `EntregaLeche`).
  - Diccionario de datos de las 10 tablas SQLite, 6 índices, separación estricta entre `estadoOperativo` y `estadoSync = PENDIENTE`, y procedimiento verificable de prueba de persistencia tras cierre y reinicio.
- **No incluye:** No crear entidades sin justificación; no diseñar servidores remotos ni scripts de sincronización cloud todavía (solo explicar cómo `UUID` y fechas UTC preparan la Etapa 3).

## 5. Criterios de Aceptación
- [ ] Coherencia 1:1 con los 5 diagramas en `03_modelado/diagramas/`.
- [ ] Explicación clara de agregación, composición (`ON DELETE CASCADE`) y clase asociativa N:M.
- [ ] Explicación clara de `estadoOperativo` vs. `estadoSync = PENDIENTE` y prueba de reinicio en SQLite.
- [ ] El PR modifica únicamente los 2 archivos asignados y apunta a `develop`.

## 6. Evidencias que Debe Entregar
- Commit propio desde la cuenta `delgadooropezabismark-bot`.
- Enlace y captura del Pull Request `feat/bismark-delgado-etapa-1 -> develop`.

## 7. Comandos Git Exactos

```bash
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
git config user.name "Bismark Delgado"
git config user.email "<tu-correo-verificado-en-github>"

git fetch origin
git switch develop
git pull origin develop
git switch -c feat/bismark-delgado-etapa-1

# Crear y completar únicamente:
# etapas/etapa-1/03_modelado/01_modelo_dominio_y_clases_poco.md
# etapas/etapa-1/05_persistencia/01_estrategia_sqlite_y_sync.md

git status
git diff
git add etapas/etapa-1/03_modelado/01_modelo_dominio_y_clases_poco.md etapas/etapa-1/05_persistencia/01_estrategia_sqlite_y_sync.md
git commit -m "docs(etapa-1): especifica modelo de datos, clases POCO y estrategia SQLite"
git push -u origin feat/bismark-delgado-etapa-1
```

### Apertura del Pull Request en GitHub
- **Base:** `develop` ← **Compare:** `feat/bismark-delgado-etapa-1`
- **Revisor:** `@Dracko23`
- **Título:** `docs(etapa-1): modelado de datos, clases POCO y persistencia local — Bismark Delgado`
