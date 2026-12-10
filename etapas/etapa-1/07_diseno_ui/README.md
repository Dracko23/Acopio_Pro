# 07. Identidad Visual, UX Rural y Mapa de Pantallas (Trazabilidad 1:1)

**Responsable de especificación detallada (Paquete 5):** **Vladimir Sanchez Alcoba (`@vladimir865`)** — archivo exclusivo a crear en su rama `feat/vladimir-sanchez-etapa-1`: `etapas/etapa-1/07_diseno_ui/01_identidad_visual_y_pantallas.md`.

---

## 1. Identidad Visual AgriTech (`mobile_app/lib/core/theme/app_theme.dart`)

La paleta definida en `LactoColors` y `AppTheme` transmite **agroindustria, confianza, limpieza, facilidad de uso y control operativo** en teléfonos Android de gama media y baja:

| Rol cromático | Color HEX | Uso en interfaz |
|---|---|---|
| Verde Agroindustrial Primario | `#174D3A` | Barras superiores, encabezados y botones principales |
| Verde Secundario | `#23865A` | Estados `Aceptada` e indicadores de dominio |
| Azul Frescura / Confianza | `#2878B8` | Insignias `estadoSync: PENDIENTE` y pistas técnicas |
| Turquesa Acento | `#4CB7A5` | Separadores de trazabilidad y métricas |
| Ámbar Alerta | `#E6A23C` | Entregas `Observada` y advertencias térmicas |
| Rojo Crítico | `#C83D3D` | Entregas `Rechazada` y confirmación de borrado |
| Fondo Claro | `#F4F8F5` | Superficie general de bajo cansancio visual |

---

## 2. Mapa de Pantallas: Archivos Reales en Etapa 1 vs. Propuestas Futuras

| Vista / Módulo | Archivo real (`mobile_app/lib/`) o etapa prevista | Estado actual |
|---|---|---|
| Arranque y contenedor de 4 pestañas | `main.dart` · `presentation/screens/main_shell_screen.dart` | Construido en `feat/carlos-aramayo-etapa-1` (pendiente PR a `develop`) |
| Inicio operativo (KPIs diarios + accesos rápidos) | `presentation/screens/inicio_screen.dart` · `widgets/kpi_card.dart` | Construido en `feat/carlos-aramayo-etapa-1` |
| Productores (listado, búsqueda y alta rápida local) | `presentation/screens/productores_screen.dart` | Construido en `feat/carlos-aramayo-etapa-1` |
| Entregas e historial (búsqueda + filtro fecha/estado) | `presentation/screens/registros_screen.dart` · `widgets/entrega_card.dart` | Construido en `feat/carlos-aramayo-etapa-1` |
| Formulario Create / Update de entrega | `presentation/screens/entrega_form_screen.dart` | Construido en `feat/carlos-aramayo-etapa-1` |
| Detalle de entrega, historial controles y confirmación Delete | `presentation/screens/entrega_detail_screen.dart` · `widgets/estado_badge.dart` | Construido en `feat/carlos-aramayo-etapa-1` |
| Control de calidad adicional | `presentation/screens/control_calidad_form_screen.dart` | Construido en `feat/carlos-aramayo-etapa-1` |
| Verificación Operativa de Calidad (Active Recall) | `presentation/screens/capacitacion_screen.dart` · `widgets/active_quality_check_dialog.dart` | Construido en `feat/carlos-aramayo-etapa-1` |
| Gestión avanzada de Rutas y apertura/cierre de Jornadas | — | **Diseño propuesto para Etapa 2** (no implementado) |
| Panel de Sincronización Cloud y reportes compartidos | — | **Diseño propuesto para Etapa 3** (no implementado) |
| Cámara (evidencias fotográficas / QR) y Liquidaciones | — | **Diseño propuesto para Etapas 4–5** (no implementado) |
