# Guía Obligatoria de Flujo Git y Pull Requests — LactoRuta Tarija

## 1. Niveles de Ramas del Repositorio

| Rama | Función estricta | Regla |
|---|---|---|
| `main` | Presentación oficial y versiones aprobadas por el líder | Prohibido trabajar o subir directo |
| `etapas` | Planificación, guías, diagramas base y paquetes por etapa | Se integra a `develop` mediante PR |
| `develop` | Integración del equipo (recibe los PRs de cada integrante) | Prohibido push directo |
| `feat/<nombre>-etapa-1` | Rama personal de cada integrante | Sale de `develop` y abre PR hacia `develop` |

---

## 2. Paso a Paso para Cada Integrante

1. **Clonar el repositorio (HTTPS recomendado):**
   ```bash
   git clone https://github.com/Dracko23/Acopio_Pro.git
   cd Acopio_Pro
   ```
2. **Configurar tu identidad real en Git** (debe coincidir con tu cuenta GitHub):
   ```bash
   git config user.name "Tu Nombre Real"
   git config user.email "tu-correo-de-github@ejemplo.com"
   ```
3. **Actualizar `develop` antes de crear tu rama:**
   ```bash
   git fetch origin
   git switch develop
   git pull origin develop
   ```
4. **Crear tu rama personal desde `develop`:**
   ```bash
   git switch -c feat/<tu-nombre>-etapa-1
   ```
5. **Trabajar únicamente en los archivos asignados en tu paquete** (`etapas/etapa-1/10_paquetes_integrantes/`).
6. **Revisar exactamente qué modificaste (NO usar `git add .` a ciegas):**
   ```bash
   git status
   git diff
   ```
7. **Agregar solo tus archivos asignados y crear un commit claro:**
   ```bash
   git add <ruta/exacta/de/tu/archivo>
   git commit -m "docs(etapa-1): <descripción breve de tu aporte>"
   ```
8. **Subir únicamente tu rama personal:**
   ```bash
   git push -u origin feat/<tu-nombre>-etapa-1
   ```
9. **Abrir el Pull Request en GitHub:**
   - **Base:** `develop` *(nunca `main`)*
   - **Compare:** `feat/<tu-nombre>-etapa-1`
   - **Revisor:** `@Dracko23`
   - Completar la plantilla de Pull Request y adjuntar evidencia si corresponde.

---

## 3. Cómo Actualizar tu Rama si `develop` Avanzó

```bash
git switch develop
git pull origin develop
git switch feat/<tu-nombre>-etapa-1
git merge develop
```
Si aparece algún conflicto, coordina con `@Dracko23` antes de forzar cambios. **Está prohibido usar `git push --force` o `git reset --hard`.**
