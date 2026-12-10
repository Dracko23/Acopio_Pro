# 02. Requisitos, Actores, Casos de Uso e Impacto ODS

**Responsable de ampliación y formalización (Paquete 3):** **Daniel Cazon (`@danicazon12`)** — archivo a crear en su rama `feat/daniel-cazon-etapa-1`: `etapas/etapa-1/02_requisitos/01_requisitos_actores_casos_uso_ods.md`.

---

## 1. Marco Base Alineado a Actividad 3 y Actividad 5

### Actores identificados
1. **Productor lechero**
2. **Recolector de ruta**
3. **Responsable de control de calidad**
4. **Administrador de centro de acopio**

### Requisitos Funcionales base de Etapa 1 (RF01–RF13)
- **RF01–RF02:** Registrar, consultar y buscar productores localmente.
- **RF03–RF04:** Registrar entregas de leche con validaciones y consultar el listado almacenado.
- **RF05–RF06:** Buscar entregas por productor/lote/comunidad y filtrar por fecha y estado.
- **RF07–RF08:** Editar entregas existentes y eliminar entregas con confirmación explícita y borrado en cascada.
- **RF09–RF10:** Registrar controles de calidad adicionales asociados a una entrega y consultar su historial.
- **RF11:** Visualizar el estado de sincronización (`PENDIENTE`) separado del estado operativo de calidad.
- **RF12:** Ejecutar el módulo *Verificación Operativa de Calidad* (Active Recall: respuesta oculta → respuesta del usuario → revelación → autoevaluación persistente).
- **RF13:** Conservar todos los datos tras cerrar y reiniciar completamente la aplicación.

### Requisitos No Funcionales base (RNF)
- **RNF-01 (Offline-First):** Operación completa sin internet en Etapa 1.
- **RNF-02 (Persistencia ACID):** SQLite con `PRAGMA foreign_keys = ON` y claves `UUID`.
- **RNF-03 (Arquitectura UDF):** UI Declarativa separada de datos y estados inmutables.
- **RNF-04 (Validaciones):** Litros `> 0`, motivo obligatorio ante rechazo y verificación de envase sanitario.
- **RNF-05 (Usabilidad rural):** Material 3 accesible en Android gama media/baja, español claro y alto contraste.
- **RNF-06 (Control de versiones):** Trabajo por ramas y Pull Requests sin archivos temporales ni credenciales.

### Impacto ODS exigido por Actividad 3
- **ODS 8 (Trabajo decente y crecimiento económico):** Registros claros y verificables de volumen y calidad que favorecen transparencia entre productores y centros de acopio.
- **ODS 9 (Industria, innovación e infraestructura):** Infraestructura digital resiliente *offline-first* adaptada a teléfonos Android de gama media/baja en entornos rurales.
