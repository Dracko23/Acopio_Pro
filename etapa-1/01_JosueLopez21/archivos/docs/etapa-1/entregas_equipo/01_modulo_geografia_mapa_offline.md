# Módulo Geográfico y Mapa Offline — AcopioPro Tarija (Etapa 1 · Visión 2027)

**Responsable:** `@JosueLopez21`  
**Referencia visual:** [`../diagramas/06_mapa_geografico_y_modulos_2027.png`](../diagramas/06_mapa_geografico_y_modulos_2027.png)

---

## 1. Propósito del Módulo Geográfico Offline
Las rutas lecheras del Valle Central de Tarija operan de madrugada (`04:30`–`07:30`) en zonas sin cobertura 4G. El módulo geográfico permite al operario visualizar mapas vectoriales locales (`assets/mapas_offline/` en formato `MBTiles`), ubicar fincas de productores con GPS sin internet y detectar focos de alerta sanitaria directamente en el mapa.

## 2. Rutas Georreferenciadas Iniciales (Valle Central de Tarija)
| Ruta | Comunidades cubiertas | Centro receptor objetivo |
|---|---|---|
| **Ruta San Lorenzo Norte** | Tomatitas, Erquis, Canasmoro | Centro Comunitario San Lorenzo (`3.500 L · 4,0 °C`) |
| **Ruta Valle Coimata** | Coimata, Rancho Norte, San Mateo | Planta Láctea Valle Central Tarija (`12.000 L · 3,8 °C`) |
| **Ruta Cercado Rural** | Tolomosa, San Jacinto, Yesera | Planta Láctea Valle Central Tarija (`12.000 L · 3,8 °C`) |

## 3. Capas Funcionales en el Mapa
1. **Pines de productores y geocercas automáticas (150 m):** Al ingresar al perímetro de la finca, la app preselecciona al productor y registra latitud/longitud GPS sin conexión.
2. **Mapa de calor de volumen recolectado:** Muestra visualmente las comunidades de mayor aporte diario y quincenal para optimizar recorridos y combustible.
3. **Alertas sanitarias georreferenciadas:** Resalta en color Cobre (`#D95D39`) las fincas o entregas con temperatura `> 8,0 °C` o fallo en prueba de alcohol 72 %, permitiendo asistencia técnica focalizada.
4. **Escalabilidad territorial:** Las zonas, polígonos y rutas se almacenan como catálogos locales para incorporar fácilmente **Uriondo, Padcaya** o nuevas cadenas (vitivinícola y frutícola).
