# Paquete 2 — Investigación del Problema y Contexto Lechero de Tarija

- **Responsable:** Estip Josué López Farfán
- **Usuario GitHub:** `@JosueLopez21`
- **Rama personal:** `feat/josue-lopez-etapa-1`
- **Rama destino del Pull Request:** `develop`

---

## 1. Objetivo de la Tarea
Documentar el contexto real del sector lechero en Tarija y la problemática operativa del acopio de leche, diferenciando estrictamente hechos verificables en fuentes institucionales/prensa de los supuestos de campo pendientes de validar mediante entrevista.

## 2. Problemática que Aborda
Fundamentar con rigor por qué las comunidades lecheras de Tarija (San Lorenzo, Cercado y zonas rurales) requieren un registro organizado de entregas, control de volumen, historial sanitario y operación sin señal, evitando inventar cifras o entrevistas inexistentes.

## 3. Archivos Exclusivos que Debe Crear o Modificar
- **Crear:** `etapas/etapa-1/01_definicion_proyecto/02_contexto_y_problematica_tarija.md`
- **Material de referencia (solo lectura):** `etapas/etapa-1/01_definicion_proyecto/README.md`
- **No tocar:** archivos de `02_requisitos/`, `03_modelado/`, `04_arquitectura/`, `05_persistencia/`, `06_active_recall/`, `07_diseno_ui/` ni `README.md` raíz.

## 4. Alcance y Límites
- **Incluye:** Contexto productivo de Tarija con fuentes verificables (institución/medio, fecha de consulta y enlace), análisis de la problemática de acopio (registro manual, pérdidas/inconsistencias, calidad, conectividad, liquidaciones), separación explícita con la etiqueta **«Supuesto por validar mediante entrevista»**, y un guion corto de 6–8 preguntas para futuras entrevistas de campo.
- **No incluye:** No inventar estadísticas, entrevistas, nombres de asociaciones participantes no verificados ni ahorros económicos ficticios.

## 5. Criterios de Aceptación
- [ ] El archivo `02_contexto_y_problematica_tarija.md` cita al menos 5 fuentes reales con fecha de consulta y URL válida.
- [ ] Cada problema no respaldado por fuente pública lleva explícitamente la etiqueta **«Supuesto por validar mediante entrevista»**.
- [ ] Incluye guía de entrevista de validación para recolectores y centros de acopio.
- [ ] El PR modifica únicamente el archivo asignado y apunta a `develop`.

## 6. Evidencias que Debe Entregar
- Commit propio desde la cuenta `@JosueLopez21`.
- Enlace y captura del Pull Request `feat/josue-lopez-etapa-1 -> develop` con la lista de verificación completada.

## 7. Comandos Git Exactos

```bash
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
git config user.name "Estip Josue Lopez Farfan"
git config user.email "<tu-correo-verificado-en-github>"

git fetch origin
git switch develop
git pull origin develop
git switch -c feat/josue-lopez-etapa-1

# Crear y completar únicamente:
# etapas/etapa-1/01_definicion_proyecto/02_contexto_y_problematica_tarija.md

git status
git diff
git add etapas/etapa-1/01_definicion_proyecto/02_contexto_y_problematica_tarija.md
git commit -m "docs(etapa-1): investigación de contexto y problemática lechera de Tarija"
git push -u origin feat/josue-lopez-etapa-1
```

### Apertura del Pull Request en GitHub
- **Base:** `develop` ← **Compare:** `feat/josue-lopez-etapa-1`
- **Revisor:** `@Dracko23`
- **Título:** `docs(etapa-1): contexto y problemática del acopio lechero en Tarija — Estip Josué López`
