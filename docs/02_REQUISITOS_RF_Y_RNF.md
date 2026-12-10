# 02. Requisitos Funcionales (RF), No Funcionales (RNF) y Estrategia de Persistencia

**Proyecto:** LactoRuta Tarija (V1) · **Grupo:** `PPG — Power One`  
**Trazabilidad:** Alineado con las consignas de Actividad 3 y Actividad 5 y verificado 1:1 con `mobile_app/`.

---

## 1. Requisitos Funcionales Verificados (`RF-01` a `RF-13`)

| Código | Requisito Funcional | Implementación Verificada en `mobile_app/` | Prueba / Validación |
|---|---|---|---|
| **RF-01** | Registrar productores lecheros localmente sin conexión (`estadoSync = PENDIENTE`). | `lib/presentation/screens/acopio/productores_screen.dart` · `CrearProductorRapidoEvent` · `AcopioRepository.crearProductorLocal` | `test/crud_local_test.dart` |
| **RF-02** | Consultar y buscar productores por nombre, comunidad, código o ruta. | `ProductoresScreen` · `BuscarProductoresEvent` · `AcopioState.productoresFiltrados` | `test/presentation/bloc/acopio_bloc_test.dart` |
| **RF-03** | Registrar nuevas entregas de leche con código de lote único (`LR-TJ-AAAAMMDD-NNN`) y validaciones estrictas (litros `> 0`, productor obligatorio, envase sanitario, temperatura, alcohol y densidad). | `lib/presentation/screens/acopio/entrega_form_screen.dart` · `CrearEntregaEvent` · `LactoValidators` · `LoteGenerator` | `test/core/validators_test.dart` · `test/crud_local_test.dart` |
| **RF-04** | Consultar listado reactivo de entregas y resumen diario de litros útiles aceptados vs. litros rechazados. | `lib/presentation/screens/acopio/inicio_screen.dart` · `registros_screen.dart` · `AcopioState` | `test/widget/app_ui_test.dart` |
| **RF-05** | Buscar entregas en tiempo real por productor, código, comunidad, ruta o lote. | `BuscarEntregasEvent` · `AcopioState.entregasFiltradas` | `test/presentation/bloc/acopio_bloc_test.dart` |
| **RF-06** | Filtrar entregas por fecha (`Todas`, `Hoy`, `Ayer`) y estado operativo/sincronización (`Aceptadas`, `Observadas`, `Rechazadas`, `Por revisar`, `Sin sincronizar`). | `CambiarFiltroFechaEvent` · `CambiarFiltroAcopioEvent` | `test/presentation/bloc/acopio_bloc_test.dart` |
| **RF-07** | Editar entregas existentes (litros, envase, observaciones y parámetros sanitarios) conservando auditoría UTC. | `EntregaFormScreen(entregaEditar: ...)` · `ActualizarEntregaEvent` · `AcopioRepository.actualizarEntrega` | `test/crud_local_test.dart` |
| **RF-08** | Eliminar entregas mediante diálogo explícito de confirmación y borrado en cascada (`ON DELETE CASCADE`) de sus controles de calidad asociados. | `lib/presentation/screens/acopio/entrega_detail_screen.dart` · `EliminarEntregaEvent` · `AcopioRepository.eliminarEntrega` | `test/crud_local_test.dart` |
| **RF-09** | Registrar controles de calidad adicionales asociados a una entrega existente y actualizar su estado operativo. | `lib/presentation/screens/acopio/control_calidad_form_screen.dart` · `RegistrarControlCalidadEvent` | `test/crud_local_test.dart` · `acopio_bloc_test.dart` |
| **RF-10** | Consultar detalle completo de una entrega e historial cronológico de todos sus controles de calidad. | `EntregaDetailScreen` (`entrega.controlesCalidad`) | `test/crud_local_test.dart` |
| **RF-11** | Visualizar `estadoSync = PENDIENTE` estrictamente separado de `estadoOperativo` (`REGISTRADA`, `PENDIENTE_REVISION`, `ACEPTADA`, `OBSERVADA`, `RECHAZADA`). | `lib/presentation/widgets/estado_badge.dart` · `estado_operativo.dart` · `estado_sincronizacion.dart` | `test/crud_local_test.dart` |
| **RF-12** | Ejecutar el módulo **Active Recall** (*Verificación Operativa de Calidad*): situación real con norma oculta → escritura obligatoria del operario → revelación y contraste → autoevaluación (`Olvidado` / `Bien` / `Fácil`) persistida en SQLite. | `lib/presentation/screens/active_recall/capacitacion_screen.dart` · `ActiveRecallBloc` · `ActiveQualityCheckDialog` | `test/presentation/active_recall_bloc_test.dart` · `test/widget/app_ui_test.dart` |
| **RF-13** | Conservar la integridad de todos los registros CRUD y de Active Recall tras cerrar completamente y reiniciar la aplicación. | `lactoruta_tarija.sqlite` (`NativeDatabase.createInBackground`) | `test/crud_local_test.dart` (cierre `db1.close()` y reapertura `db2`) |

---

## 2. Requisitos No Funcionales Verificados (`RNF-01` a `RNF-06`)

| Código | Categoría | Criterio Técnico Cumplido en V1 |
|---|---|---|
| **RNF-01** | Disponibilidad *Offline-First* | 100 % de las operaciones CRUD, validaciones y ejercicios de Active Recall operan sin acceso a internet ni servidores remotos. |
| **RNF-02** | Arquitectura Reactiva UDF | Separación estricta `Presentación / Dominio / Datos`, estados inmutables `Equatable`, flujo unidireccional (`UI = f(Estado)`) y cero consultas SQL en widgets. |
| **RNF-03** | Integridad Relacional SQLite | Motor SQLite/Drift con claves primarias `UUID v4`, `PRAGMA foreign_keys = ON`, `ON DELETE RESTRICT` en catálogos, `ON DELETE CASCADE` en composición y 6 índices de consulta. |
| **RNF-04** | Rendimiento en Dispositivo | Operaciones de base de datos ejecutadas en segundo plano (`NativeDatabase.createInBackground`) evitando bloqueos en el hilo de renderizado UI. |
| **RNF-05** | Seguridad Local (*Data-at-Rest*) | Base de datos alojada en el directorio privado de soporte de la aplicación (`getApplicationSupportDirectory()`) y control estricto en `.gitignore` sin credenciales ni archivos `.sqlite` versionados. |
| **RNF-06** | Usabilidad Rural y Compatibilidad | Material 3 en español claro, paleta agroindustrial de alto contraste para exteriores (`#174D3A / #23865A / #2878B8 / #F4F8F5`), botones accesibles (`>= 48 dp`) y soporte fluido en Android gama media y baja sin overflows. |

---

## 3. Estrategia de Persistencia de Datos

| Capa de Almacenamiento | Tecnología | Rol en LactoRuta Tarija | Justificación Técnica |
|---|---|---|---|
| **Estado en Memoria (Reactivo)** | `flutter_bloc` + `Equatable` | Estado de sesión, filtros activos, resultados de búsqueda y fase actual de Active Recall. | Garantiza reconstrucciones deterministas (`UI = f(Estado)`) y pruebas unitarias puras sin efectos colaterales. |
| **Persistencia Relacional Local** | **SQLite mediante Drift** (`lactoruta_tarija.sqlite`) | Entidades transaccionales del dominio lechero (10 tablas) y cola offline (`estado_sync = 'PENDIENTE'`). | Soporta transacciones ACID, integridad referencial real (`FK`, `CASCADE`), índices locales y escalabilidad directa hacia sincronización idempotente por `UUID` en Etapa 3. |
| **Configuración / Archivos (Etapas Futuras)** | Almacenamiento local de preferencias y evidencias privadas | Preferencias ligeras del operario y futuras fotografías/QR de recepción (Etapa 4). | Mantiene los archivos binarios pesados fuera de la base relacional SQLite, guardando únicamente su referencia. |
