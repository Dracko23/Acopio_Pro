# Simulación web · LactoRuta Tarija V1

Prototipo navegable para revisar los flujos principales desde el punto de vista de quien recoge leche en ruta. No necesita instalar paquetes ni conectarse a un servidor.

## Abrir

Abre `index.html` en un navegador moderno. Para servir la carpeta en localhost, desde este directorio ejecuta:

```bash
python3 -m http.server 8000
```

Luego visita `http://localhost:8000`.

## Flujos incluidos

- Inicio de jornada con resumen de litros, entregas y estado operativo.
- Registro, búsqueda, filtro, edición y eliminación de entregas.
- Sugerencia de estado según temperatura, densidad y prueba de alcohol.
- Consulta de productores y comunidades de ejemplo.
- Ejercicios Active Recall: responder, revelar la guía y autoevaluarse.
- Persistencia de cambios en `localStorage` y control para simular conectividad.
- Diseño adaptable a pantalla de escritorio y teléfono.

## Módulos

`app.js` conserva una implementación de respaldo y consume los módulos cuando están presentes. Los módulos se cargan en este orden desde `index.html`:

1. `js/storage_crud.js`: colecciones de muestra, persistencia local y operaciones CRUD.
2. `js/state_filters.js`: estado de navegación, búsqueda y filtros por ruta y estado.
3. `js/ui_acopio.js`: tarjetas, formularios y clasificación sugerida de calidad.
4. `js/active_recall.js`: preguntas, comparación de respuestas y autoevaluación.

Los datos iniciales y los umbrales de calidad son demostrativos. Las entregas que se creen o editen permanecen en el navegador actual; esto no reemplaza la base SQLite de la aplicación Flutter ni sincroniza información con otros dispositivos. El monto en Bs. no se muestra porque V1 no define una tarifa por litro ni implementa liquidaciones.
