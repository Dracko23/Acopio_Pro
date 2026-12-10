# 01. Contexto, Problemática en Tarija y Objetivos — LactoRuta Tarija (V1)

**Proyecto:** LactoRuta Tarija — *«Control y trazabilidad de la leche desde el productor hasta el centro de acopio»*  
**Asignatura:** Aplicaciones Móviles I (`SIS-0180`) · **UPDS Sede Tarija** · **Docente:** Ing. Nelson Huanca Victoria  
**Equipo:** Grupo **`PPG — Power One`**

---

## 1. Diagnóstico Real del Acopio Lechero en Tarija

El departamento de Tarija cuenta con cuencas productivas lecheras relevantes en los municipios de **San Lorenzo** (comunidades de *Tomatitas, Coimata, Erquis, Canasmoro* y zonas aledañas), **Cercado** (*Tolomosa, San Jacinto*) y **Padcaya**, con una producción departamental reportada en torno o superior a 19 millones de litros de leche cruda anuales según estadísticas sectoriales vinculadas al INE, MDRyT y PRO-BOLIVIA (PROLECHE), bajo vigilancia sanitaria de SENASAG.

Durante las rutas de recolección de leche cruda se presentan desafíos operativos concretos que afectan directamente la inocuidad y la transparencia del acopio:

1. **Conectividad móvil intermitente o inexistente en rutas rurales:** Los recorridos por comunidades de San Lorenzo, Cercado y Padcaya atraviesan tramos sin señal 4G estable, haciendo inviables los sistemas dependientes de internet permanente.
2. **Registro manual en cuadernos o mensajería informal:** Anotar entregas en papel favorece inconsistencias, dificultad para consultar historiales por productor y desacuerdos al momento de consolidar las liquidaciones quincenales *(dinámica operativa sujeta a validación de frecuencia exacta mediante entrevistas locales)*.
3. **Riesgo de contaminación de tanques fríos por falta de control sanitario oportuno:** Mezclar un lote con temperatura fuera de rango o prueba de alcohol positiva compromete el volumen completo de la cisterna o tanque receptor.
4. **Falta de trazabilidad por lote:** Sin un código estructurado que vincule jornada, ruta, productor, recolector y controles de calidad, resulta complejo auditar el origen de una entrega observada o rechazada.

---

## 2. Actores Reales del Sistema

| Actor | Rol Operativo | Valor Aportado por LactoRuta Tarija (V1) |
|---|---|---|
| **Recolector de ruta** | Registra entregas, volumen en litros, tipo de envase y control sanitario inicial durante el recorrido rural. | Captura ágil 100 % sin conexión en SQLite, validación inmediata y trazabilidad automática por lote (`LR-TJ-AAAAMMDD-NNN`). |
| **Responsable de calidad** | Evalúa temperatura (°C), prueba de alcohol y densidad; documenta rechazos y refuerza protocolos en campo. | Historial completo de controles (1 a `0..*` por entrega) y módulo *Verificación Operativa de Calidad* (Active Recall). |
| **Administrador de centro de acopio** | Supervisa jornadas, litros útiles aceptados vs. litros rechazados y consultas por fecha, productor o estado. | Consolidación diaria clara y registros auditables preparados para etapas posteriores de liquidación. |
| **Productor lechero** | Entrega leche cruda en su comunidad y requiere respaldo claro sobre cantidades y observaciones registradas. | Mayor transparencia en los registros de volumen y decisiones sanitarias sobre su producción. |

---

## 3. Objetivo General y Objetivos Específicos

### Objetivo General
Desarrollar y validar la primera versión funcional (**V1**) de **LactoRuta Tarija**, una aplicación móvil *offline-first* en Flutter con persistencia local relacional SQLite/Drift, interfaz declarativa Material 3, arquitectura reactiva UDF (`flutter_bloc`) y módulo de **Active Recall** para optimizar el registro, la trazabilidad y el control sanitario del acopio lechero en Tarija.

### Objetivos Específicos
1. **Persistencia Local Offline-First (Actividad 5):** Traducir el modelo de dominio de Actividad 3 (7 entidades base más `Jornada`) a una base SQLite/Drift de 10 tablas con integridad referencial (`PRAGMA foreign_keys = ON`, `ON DELETE CASCADE`), CRUD completo, búsqueda/filtros y supervivencia comprobada tras cierre y reinicio de la aplicación.
2. **Arquitectura Reactiva y UI Declarativa (`UI = f(Estado)`):** Implementar una interfaz en español pensada para teléfonos Android de gama media/baja gobernada por un ciclo cerrado UDF (`Vista → Evento → BLoC → Estado inmutable Equatable → UI`) sin consultas SQL en la capa visual.
3. **Refuerzo Sanitario en Campo (Active Recall):** Integrar el módulo *Verificación Operativa de Calidad* que obliga a evocar protocolos de cadena de frío, prueba de alcohol, densidad e higiene antes de revelar el criterio de referencia y persiste cada autoevaluación en SQLite.
4. **Calidad de Ingeniería y Alineación ODS:** Validar el producto mediante pruebas automatizadas (`flutter analyze` y `flutter test`: 15/15 pruebas), flujo colaborativo **Scrum + XP** en GitHub y aporte directo a los **ODS 8 y ODS 9**.

### Alineación con los Objetivos de Desarrollo Sostenible (ODS)
- **ODS 8 (Trabajo decente y crecimiento económico):** Registros verificables de volumen útil, entregas observadas/rechazadas y controles de calidad que promueven transparencia económica rural entre productores y centros de acopio.
- **ODS 9 (Industria, innovación e infraestructura):** Infraestructura móvil resiliente *offline-first* diseñada para operar en dispositivos Android de gama media y baja en comunidades rurales sin conectividad continua.

---

## 4. Alcance V1 vs. Evolución Incremental

| Fase / Etapa | Alcance Funcional y Técnico | Estado |
|---|---|---|
| **Etapa 1 / V1 (Actual — Actividad 5)** | App móvil Flutter 100 % offline-first (`mobile_app/`): SQLite/Drift (10 tablas), CRUD completo de entregas/productores/controles de calidad, búsqueda y filtros, resumen en tiempo real de litros aceptados vs. rechazados, separación `estadoOperativo` vs. `estadoSync = 'PENDIENTE'`, UDF (`AcopioBloc`, `ActiveRecallBloc`), Active Recall persistido y 15 pruebas automatizadas. | **Implementado y verificado** |
| **Etapa 2** | Gestión avanzada de rutas, apertura/cierre formal de jornadas e historial consolidado por productor. | Planificado |
| **Etapa 3** | API REST segura y sincronización diferida idempotente por `UUID` (`PENDIENTE → SINCRONIZADO`). | Planificado |
| **Etapa 4** | Captura fotográfica de evidencias sanitarias, lectura de códigos QR y evaluación de sensores compatibles. | Planificado |
| **Etapa 5** | Seguridad avanzada, módulo de liquidaciones quincenales y despliegue productivo. | Planificado |
