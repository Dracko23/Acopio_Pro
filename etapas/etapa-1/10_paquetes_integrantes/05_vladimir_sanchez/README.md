# Paquete 5 — Arquitectura Offline-First, UI Declarativa, Ciclo UDF, Active Recall y Propuesta UI

- **Responsable:** Vladimir Sanchez Alcoba
- **Usuario GitHub:** `@vladimir865`
- **Rama personal:** `feat/vladimir-sanchez-etapa-1`
- **Rama destino del Pull Request:** `develop`

---

## 1. Objetivo de la Tarea
Documentar la arquitectura *offline-first* en 3 capas, el ciclo cerrado de Flujo Unidireccional de Datos (UDF), el diseño funcional de *Verificación Operativa de Calidad* (Active Recall aplicado al acopio lechero) y la propuesta de identidad visual y pantallas de **LactoRuta Tarija** para teléfonos Android de gama media y baja.

## 2. Problemática que Aborda
Garantizar una interfaz intuitiva, de alto contraste y fácil comprensión en campo rural, manteniendo una arquitectura desacoplada (`UI = f(Estado)`) que permita incorporar sincronización remota y cámara en futuras etapas sin reescribir la aplicación.

## 3. Archivos Exclusivos que Debe Crear o Modificar
- **Crear:** `etapas/etapa-1/04_arquitectura/01_arquitectura_offline_udf.md`
- **Crear:** `etapas/etapa-1/06_active_recall/01_verificacion_operativa_calidad.md`
- **Crear:** `etapas/etapa-1/07_diseno_ui/01_identidad_visual_y_pantallas.md`
- **Material de referencia (solo lectura):** `04_arquitectura/README.md`, `06_active_recall/README.md`, `07_diseno_ui/README.md` y `03_modelado/diagramas/05_arquitectura_udf_offline.png`.
- **No tocar:** archivos de otras carpetas ni `README.md` raíz.

## 4. Alcance y Límites
- **Incluye:**
  - Arquitectura 3 capas, separación estricta Presentación / Dominio / Datos, estados inmutables y flujo cerrado Evento → BLoC → Repositorio → SQLite → Estado → UI.
  - Comportamiento sin internet (Etapa 1) vs. con internet y cámara/QR (planificado Etapas 3–5).
  - Ciclo Active Recall completo (situación real → criterio oculto → respuesta del operario → revelación → autoevaluación `Olvidado / Bien / Fácil` persistida), señalando que los umbrales numéricos iniciales son ejemplos configurables.
  - Guía de identidad visual (paleta agroindustrial, accesibilidad, textos en español claro) y descripción de las vistas (Inicio, Productores, Rutas, Jornadas, Entregas, Control de Calidad, Historial y Active Recall), diferenciando explícitamente lo perteneciente a Etapa 1 de los diseños propuestos para futuras etapas.
- **No incluye:** No presentar módulos de Etapas 2–5 como si estuvieran implementados.

## 5. Criterios de Aceptación
- [ ] Explica el ciclo UDF completo con ejemplos reales de eventos y estados de LactoRuta Tarija.
- [ ] Detalla el flujo de Active Recall con bloqueo de revelación ante respuesta vacía y persistencia local.
- [ ] Diferencia en tabla explícita las vistas de Etapa 1 frente a vistas propuestas para Etapas 2–5.
- [ ] El PR modifica únicamente los 3 archivos asignados y apunta a `develop`.

## 6. Evidencias que Debe Entregar
- Commit propio desde la cuenta `@vladimir865`.
- Enlace y captura del Pull Request `feat/vladimir-sanchez-etapa-1 -> develop`.

## 7. Comandos Git Exactos

```bash
git clone https://github.com/Dracko23/Acopio_Pro.git
cd Acopio_Pro
git config user.name "Vladimir Sanchez Alcoba"
git config user.email "<tu-correo-verificado-en-github>"

git fetch origin
git switch develop
git pull origin develop
git switch -c feat/vladimir-sanchez-etapa-1

# Crear y completar únicamente:
# etapas/etapa-1/04_arquitectura/01_arquitectura_offline_udf.md
# etapas/etapa-1/06_active_recall/01_verificacion_operativa_calidad.md
# etapas/etapa-1/07_diseno_ui/01_identidad_visual_y_pantallas.md

git status
git diff
git add etapas/etapa-1/04_arquitectura/01_arquitectura_offline_udf.md \
        etapas/etapa-1/06_active_recall/01_verificacion_operativa_calidad.md \
        etapas/etapa-1/07_diseno_ui/01_identidad_visual_y_pantallas.md
git commit -m "docs(etapa-1): especifica arquitectura offline-first UDF, Active Recall y propuesta UI"
git push -u origin feat/vladimir-sanchez-etapa-1
```

### Apertura del Pull Request en GitHub
- **Base:** `develop` ← **Compare:** `feat/vladimir-sanchez-etapa-1`
- **Revisor:** `@Dracko23`
- **Título:** `docs(etapa-1): arquitectura offline-first, UDF, Active Recall y diseño UI — Vladimir Sanchez`
