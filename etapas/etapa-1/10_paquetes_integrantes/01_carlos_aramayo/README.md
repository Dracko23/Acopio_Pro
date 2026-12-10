# Paquete 1 — Coordinación, Visión del Producto, Integración y Documentación General

- **Responsable:** Carlos Mauricio Aramayo Castillo *(Product Owner / Líder)*
- **Usuario GitHub:** `@Dracko23`
- **Rama personal:** `feat/carlos-aramayo-etapa-1`
- **Rama destino del Pull Request:** `develop`

---

## 1. Objetivo de la Tarea
Consolidar la visión estratégica del producto **LactoRuta Tarija**, definir los límites claros de la Etapa 1 frente a etapas futuras, coordinar la revisión e integración de los Pull Requests de los cuatro compañeros hacia `develop` y mantener actualizado el informe general editable `.docx` y `.pdf`.

## 2. Problemática que Aborda
Evitar dispersión de alcance, contradicciones entre la Actividad 3 y la Actividad 5 o entregas descoordinadas entre los 5 integrantes, garantizando una visión de producto agroindustrial real, coherente y defendible ante el docente.

## 3. Archivos Exclusivos que Debe Crear o Modificar
- **Crear:** `etapas/etapa-1/01_definicion_proyecto/01_vision_y_alcance_producto.md`
- **Actualizar al integrar los 4 PRs del equipo:** `etapas/etapa-1/08_informe/InformeEstado_v1_LactoRuta_Tarija.docx` y `.pdf`
- **Integrar en `develop` mediante PR (cuando se autorice la etapa de código):** base Flutter verificada (`mobile_app/`) resguardada en su rama personal.
- **No tocar:** los archivos exclusivos asignados a `@JosueLopez21`, `@danicazon12`, `delgadooropezabismark-bot` y `@vladimir865`.

## 4. Alcance y Límites
- **Incluye:** Visión, propuesta de valor, beneficiarios, alcance de Etapa 1 vs. Etapas 2–5, revisión de PRs y consolidación del informe.
- **No incluye:** No hacer commits con autoría de otros compañeros; no subir directamente trabajo experimental a `main` ni a `develop`; no incluir funcionalidades de nube/IA/pagos en Etapa 1.

## 5. Criterios de Aceptación
- [ ] `01_vision_y_alcance_producto.md` responde con claridad las 10 preguntas clave del producto sin inventar métricas ni entrevistas.
- [ ] Queda documentada la conformación real de 5 integrantes (pendiente confirmación del docente) y la incorporación del docente como colaborador del repo privado.
- [ ] Todos los commits provienen de la cuenta `@Dracko23` a través de su rama personal y Pull Request hacia `develop`.

## 6. Evidencias que Debe Entregar
- Enlace al Pull Request de `feat/carlos-aramayo-etapa-1` hacia `develop`.
- Capturas de revisión/aprobación de los Pull Requests del equipo en GitHub.
- Informe consolidado editable `.docx` con capturas reales pegadas y versión `.pdf` exportada.

## 7. Comandos Git Exactos

```bash
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
git config user.name "Carlos Mauricio Aramayo Castillo"
git config user.email "<tu-correo-verificado-en-github>"

git fetch origin
git switch develop
git pull origin develop
git switch -c feat/carlos-aramayo-etapa-1

# Crear/editar únicamente tus archivos asignados y revisar estado:
git status
git diff
git add etapas/etapa-1/01_definicion_proyecto/01_vision_y_alcance_producto.md
git commit -m "docs(etapa-1): consolida visión del producto y alcance de LactoRuta Tarija"
git push -u origin feat/carlos-aramayo-etapa-1
```

### Apertura del Pull Request en GitHub
- **Base:** `develop` ← **Compare:** `feat/carlos-aramayo-etapa-1`
- **Título:** `docs(etapa-1): visión del producto, alcance e integración — Carlos Aramayo`
