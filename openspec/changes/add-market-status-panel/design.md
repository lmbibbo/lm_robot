# Design

## Context

Ver `proposal.md` - Why. El panel se construye en `LmBuildDashboardState` / `LmBuildPortfolioDashboardState` y se dibuja con dirty flag en `CDashboard::Update`. Hoy `DashboardState` no transporta estado de mercado y `LmDashboardLines` tiene un conteo fijo de líneas que los tests verifican. `LmSessionOpen` ya implementa la ventana horaria del EA y se usa en `Runtime` para bloquear entradas.

Restricción importante: cuando el mercado está cerrado no llegan ticks, así que un estado calculado solo en `OnTick` quedaría congelado en "Abierto" justo después del cierre.

## Goals / Non-Goals

**Goals:**

- Calcular el estado del mercado del bróker y la ventana del EA una vez por refresco y mostrarlos en el panel.
- Mantener el cálculo testeable sin depender del horario real del bróker.
- Conservar el dirty flag: solo redibujar cuando cambie un estado relevante.
- Mantener el comportamiento de trading intacto.

**Non-Goals:**

- Detectar mercados detenidos por noticias, subastas o falta de liquidez más allá del modo de trading y las sesiones del símbolo.
- Cambiar la lógica de entradas, el filtro de sesión o la gestión de canastas.
- Persistir el estado entre reinicios.

## Decisions

### Decisión 1: helper de estado separado del panel

Crear `Include/LmRobot/Core/MarketStatus.mqh` con:

- `struct MarketStatus { bool connected; bool tradeAllowed; bool brokerOpen; bool sessionFilterEnabled; bool eaSessionOpen; }`.
- Una función pura `LmSessionWindowContains(minuteOfDay, fromMinute, toMinute)` que resuelve ventanas normales y cruces de medianoche.
- Una función pura `LmBrokerOpenFrom(connected, tradeAllowed, tradeMode, sessionOpen)` para poder testear la combinación sin tocar el terminal.
- `MarketStatus LmReadMarketStatus(symbol, serverTime, sessionConfig)` que lee `TerminalInfoInteger`, `AccountInfoInteger`, `SymbolInfoInteger` y `SymbolInfoSessionTrade`, y delega en las funciones puras.

Alternativa considerada: calcular todo dentro de `Dashboard.mqh`. Se descarta porque el panel dejaría de ser una proyección pura y porque los tests tendrían que simular el terminal.

### Decisión 2: el panel recibe el estado ya calculado

Mantener las firmas actuales de `LmBuildDashboardState` y `LmBuildPortfolioDashboardState` para no romper llamadores ni tests, y añadir:

```cpp
void LmSetDashboardMarketStatus(DashboardState &state, const MarketStatus &status);
```

Los EAs llaman al builder y luego al setter antes de `CDashboard::Update`. `DashboardState` gana `marketOpen`, `marketStatusKnown`, `sessionFilterEnabled` y `eaSessionOpen`; `LmResetDashboardState` los inicializa y `LmDashboardStateEquals` los compara para que el dirty flag reaccione a los cambios de estado.

Alternativa considerada: agregar parámetros a los builders. Se descarta porque obliga a tocar todas las llamadas de test y complica los defaults.

### Decisión 3: semántica del estado del bróker

El mercado del bróker está abierto solo si se cumplen todas:

- `TERMINAL_CONNECTED` es verdadero.
- `ACCOUNT_TRADE_ALLOWED`, `ACCOUNT_TRADE_EXPERT` y `TERMINAL_TRADE_ALLOWED` son verdaderos.
- `SYMBOL_TRADE_MODE` es `FULL`, `LONGONLY` o `SHORTONLY`; `DISABLED` y `CLOSEONLY` cuentan como cerrado.
- La hora del servidor (`TimeTradeServer`) cae dentro de alguna sesión de `SymbolInfoSessionTrade` del día.

Las horas de sesión se interpretan en hora del servidor, igual que `LmSessionOpen`. Si el símbolo no publica ninguna sesión en toda la semana, se usa el modo de trading como respaldo para no mostrar "Cerrado" permanentemente en brókers sin calendario. Si publica sesiones pero ninguna para el día actual, se considera cerrado (fin de semana o festivo).

Alternativa considerada: usar solo `SYMBOL_TRADE_MODE`. Se descarta porque no distingue fin de semana y dejaría el indicador siempre abierto.

### Decisión 4: formato de las líneas

- Modo único: se agregan dos líneas al final, `Mercado: Abierto|Cerrado` y `Ventana EA: Abierta (8-17)|Cerrada (8-17)|sin filtro`. El panel pasa de 9 a 11 líneas.
- Modo portafolio: las mismas dos líneas aparecen una sola vez para la instancia, después de PnL y riesgo. El panel pasa de `rowCount + 4` a `rowCount + 6` líneas.

Los textos se generan con funciones pequeñas (`LmMarketStatusLine`, `LmEaSessionLine`) para que los tests verifiquen el contenido sin depender del renderer.

### Decisión 5: refresco sin ticks

Añadir `EventSetTimer(30)` en `OnInit` y `OnTimer` que solo llama a `RefreshPanel`, más `EventKillTimer` en `OnDeinit`. El dirty flag evita redibujar si nada cambió. También se llama a `RefreshPanel` al final de `OnInit` para que el estado aparezca antes del primer tick.

Alternativa considerada: refrescar solo en `OnTick`. Se descarta porque el cierre de sesión no genera ticks y el panel quedaría desactualizado.

## Risks / Trade-offs

- [Datos de sesión no disponibles en algunos brókers] → respaldo por modo de trading cuando no hay ninguna sesión semanal publicada.
- [Diferencia entre hora del servidor y hora del símbolo] → se usa `TimeTradeServer` de forma consistente con el filtro de sesión existente; si el bróker publica sesiones en otra zona, el indicador podría desviarse y habría que revisarlo con datos reales.
- [El timer agrega trabajo periódico] → 30 segundos y dirty flag; no se ejecuta lógica de trading en `OnTimer`.
- [Cambia el conteo de líneas y los tests actuales] → se actualizan los asserts de 9/6 a 11/8 y se agregan escenarios de estado.
- [Un mercado cerrado por noticias puede figurar como abierto] → aceptado como non-goal; el indicador refleja sesión y permisos, no liquidez.

## Migration Plan

No hay migración de datos. El cambio es aditivo al panel. Para revertir, se quitan las dos líneas, el timer y el helper; el trading no se ve afectado en ningún caso.
