# Tasks

## 1. Helper de estado de mercado

- [x] 1.1 Crear `Include/LmRobot/Core/MarketStatus.mqh` con `MarketStatus`, `LmSessionWindowContains` y `LmBrokerOpenFrom`, y verificar que `TestRunner` compila con los nuevos tipos.
- [x] 1.2 Agregar tests de ventana normal, ventana que cruza medianoche, fin de semana sin sesiones, terminal desconectado y modo de trading deshabilitado; verificar que los casos pasan en `TestRunner`.
- [x] 1.3 Implementar `LmReadMarketStatus` leyendo conexión, permisos, modo del símbolo y `SymbolInfoSessionTrade`, con respaldo por modo de trading cuando el símbolo no publica sesiones semanales; verificar con un test de integración que devuelve un estado coherente para el símbolo del tester.

## 2. Panel

- [x] 2.1 Agregar `marketOpen`, `marketStatusKnown`, `sessionFilterEnabled` y `eaSessionOpen` a `DashboardState`, inicializarlos en `LmResetDashboardState`, compararlos en `LmDashboardStateEquals` e implementar `LmSetDashboardMarketStatus`; verificar que un cambio de estado provoca redibujo y que un estado repetido lo evita.
- [x] 2.2 Implementar `LmMarketStatusLine` y `LmEaSessionLine` y añadirlas a `LmDashboardLines` en modo único y portafolio; verificar que los tests de contenido y los conteos 11 (único) y `rowCount + 6` (portafolio) pasan.
- [x] 2.3 Documentar las nuevas líneas en `docs/operacion.md` y verificar que el texto coincide con las etiquetas del panel.

## 3. Conexión con los EAs

- [x] 3.1 En `EA/LmRobot-H1.mq5`, calcular el estado en `RefreshPanel`, pasarlo al panel, refrescar una vez en `OnInit` y agregar `EventSetTimer(30)`/`OnTimer` con limpieza en `OnDeinit`; verificar que compila sin errores.
- [x] 3.2 Replicar la conexión en `EA/LmRobot-M1.mq5` y verificar que compila sin errores.
- [x] 3.3 Ejecutar el runner de tests y el script de build del proyecto, y verificar que no hay fallos ni advertencias nuevas.

## 4. Verificación de integración

- [x] 4.1 Ejecutar el EA en el tester con una sesión de símbolo abierta y otra cerrada, y verificar que el panel muestra `Mercado: Abierto`/`Mercado: Cerrado` y la línea de la ventana del EA sin congelarse al cerrar la sesión.
- [x] 4.2 Verificar en modo `Strategy=ALL` que las dos líneas aparecen una sola vez y que el panel sigue actualizándose solo cuando cambia un valor relevante.
