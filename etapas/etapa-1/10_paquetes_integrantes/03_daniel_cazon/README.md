# Paquete 3 — Requisitos Funcionales, No Funcionales, Actores, Casos de Uso e Impacto ODS

- **Responsable:** Daniel Cazon
- **Usuario GitHub:** `@danicazon12`
- **Rama personal:** `feat/daniel-cazon-etapa-1`
- **Rama destino del Pull Request:** `develop`

---

## 1. Objetivo de la Tarea
Formalizar los actores, casos de uso, requisitos funcionales (RF01–RF13), requisitos no funcionales (RNF), criterios de aceptación y sustento de impacto en **ODS 8** y **ODS 9** de **LactoRuta Tarija**, alineados estrictamente a las consignas oficiales de Actividad 3 y Actividad 5.

## 2. Problemática que Aborda
Traducir las necesidades operativas del acopio lechero en especificaciones verificables y medibles que guíen la implementación y las pruebas de aceptación sin ambigüedades ni funcionalidades inventadas.

## 3. Archivos Exclusivos que Debe Crear o Modificar
- **Crear:** `etapas/etapa-1/02_requisitos/01_requisitos_actores_casos_uso_ods.md`
- **Material de referencia (solo lectura):** `etapas/etapa-1/02_requisitos/README.md` y consignas oficiales de Actividad 3 y Actividad 5.
- **No tocar:** archivos de otras carpetas ni `README.md` raíz.

## 4. Alcance y Límites
- **Incluye:** Descripción de los 4 actores (Productor, Recolector, Responsable de Calidad, Administrador de Centro de Acopio), catálogo de casos de uso de Etapa 1, matriz RF01–RF13 con prioridad y criterios de aceptación verificables, RNF (offline-first, integridad SQLite, UDF, usabilidad en Android gama media/baja, seguridad Git) y justificación concreta de ODS 8 y ODS 9.
- **No incluye:** No incluir como requisitos de Etapa 1 servicios de nube, pagos electrónicos, mapas satelitales ni IA (si se mencionan, marcarlos claramente como *Planificado para Etapas 2–5*).

## 5. Criterios de Aceptación
- [ ] Cada RF tiene código, actor, descripción, regla de validación y criterio de aceptación comprobable.
- [ ] Diferencia claramente requisitos de Etapa 1 vs. requisitos de etapas futuras.
- [ ] Explica de forma concreta el aporte a ODS 8 y ODS 9 en el dominio lechero tarijeño.
- [ ] El PR modifica únicamente el archivo asignado y apunta a `develop`.

## 6. Evidencias que Debe Entregar
- Commit propio desde la cuenta `@danicazon12`.
- Enlace y captura del Pull Request `feat/daniel-cazon-etapa-1 -> develop`.

## 7. Comandos Git Exactos

```bash
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
git config user.name "Daniel Cazon"
git config user.email "<tu-correo-verificado-en-github>"

git fetch origin
git switch develop
git pull origin develop
git switch -c feat/daniel-cazon-etapa-1

# Crear y completar únicamente:
# etapas/etapa-1/02_requisitos/01_requisitos_actores_casos_uso_ods.md

git status
git diff
git add etapas/etapa-1/02_requisitos/01_requisitos_actores_casos_uso_ods.md
git commit -m "docs(etapa-1): formaliza actores, casos de uso, RF/RNF e impacto ODS 8 y 9"
git push -u origin feat/daniel-cazon-etapa-1
```

### Apertura del Pull Request en GitHub
- **Base:** `develop` ← **Compare:** `feat/daniel-cazon-etapa-1`
- **Revisor:** `@Dracko23`
- **Título:** `docs(etapa-1): requisitos, actores, casos de uso e impacto ODS — Daniel Cazon`
