# Requisitos del Producto y Flujos UX — AcopioPro Tarija (Etapa 1)

**Responsable:** `@JosueLopez21`  
**Alcance:** Especificación de requisitos funcionales, no funcionales y diseño de navegación comercial previa al desarrollo de la Etapa 2.

---

## 1. Requisitos Funcionales Priorizados

| Código | Requisito | Actor | Impacto en negocio | Etapa |
|---|---|---|---|---|
| **RF-01** | Gestión administrable de comunidades y rutas de acopio | Administrador | Permite incorporar nuevas comunidades de Tarija sin cambios de código | Etapa 2 |
| **RF-02** | Registro rápido de entregas en finca sin conexión (código de lote único) | Operario de recolección | Elimina pérdida de registros en cuadernos de papel en rutas sin señal 4G | Etapa 2 |
| **RF-03** | Registro obligatorio de control de calidad por entrega | Operario / Calidad | Evita mezclar leche alterada con el resto de la cisterna | Etapa 2 |
| **RF-04** | Búsqueda y filtrado de lotes por productor, comunidad y estado | Operario / Administrador | Reduce tiempos de consulta y reclamos en campo | Etapa 2 |
| **RF-05** | Sincronización diferida de registros pendientes al recuperar señal | Operario / Sistema | Asegura continuidad operativa offline-first sin duplicación (UUID) | Etapa 3 |
| **RF-06** | Conciliación de recepción y cálculo automático de mermas en planta | Administrador | Detecta diferencias de volumen entre campo y tanque receptor | Etapa 3 |
| **RF-07** | Emisión de liquidaciones quincenales y comprobantes por productor | Administrador / Productor | Transparenta pagos y reduce errores administrativos | Etapa 4 |

## 2. Requisitos No Funcionales Clave
- **Operación sin señal (Offline-First):** 100 % de las funciones de campo operan sobre almacenamiento local persistente.
- **Usabilidad en campo:** Interfaz de alto contraste, tipografía legible en exteriores y lenguaje cotidiano comprensible para operarios rurales.
- **Integridad de datos:** Claves UUID generadas localmente, relaciones referenciales estrictas y transacciones atómicas.
- **Portabilidad y ligereza:** Optimizada para teléfonos Android de gama media y baja utilizados en zonas rurales.

## 3. Arquitectura de Navegación Comercial Propuesta (Etapa 2+)
1. **Inicio:** resumen diario de volumen acopiado, entregas registradas, rechazos y estado de cola de envío.
2. **Acopio:** listado de lotes con búsqueda, filtros por comunidad/calidad y flujo ágil de registro en 3 pasos.
3. **Productores:** padrón local adaptable a nuevas comunidades y consulta rápida de historial.
4. **Planta y Reportes *(Etapas 3–4)*:** conciliación de mermas por tanque y resumen para liquidaciones quincenales.
