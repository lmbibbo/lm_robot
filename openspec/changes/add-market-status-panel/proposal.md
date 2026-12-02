# Proposal

## Why

El panel de `LmRobot-H1` muestra canastas, riesgo y PnL, pero no explica por qué el EA no opera cuando el mercado está cerrado o cuando el filtro horario del EA está fuera de ventana. El operador solo ve que no hay entradas y debe deducir la causa mirando el reloj o la configuración.

## What Changes

- Añadir al panel dos indicadores separados: estado del mercado del bróker y estado de la ventana horaria del EA.
- El estado del mercado del bróker combina conexión del terminal, permisos de trading, modo de trading del símbolo y horario de sesión del símbolo.
- El estado de la ventana del EA refleja `UseSessionFilter`, `SessionStartHour` y `SessionEndHour`, usando la misma función `LmSessionOpen` que decide las entradas.
- El panel muestra ambos estados en modo estrategia única y en modo portafolio, sin recalcular indicadores ni recrear objetos por tick.
- Sin cambios en la lógica de entradas, gestión de canastas ni riesgo: los indicadores son informativos.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `market-context`: nuevo requisito para exponer el estado de mercado del bróker y el estado de la ventana horaria del EA como datos de solo lectura.
- `ea-runtime`: el requisito del panel incorpora las dos líneas de estado de mercado y sus escenarios de actualización.

## Impact

- `Include/LmRobot/UI/Dashboard.mqh`: campos de estado, igualdad para el dirty flag y líneas del panel.
- Nuevo helper de estado de mercado (por ejemplo `Include/LmRobot/Core/MarketStatus.mqh`) o extensión de `MarketContext`/`SessionGuard`.
- `EA/LmRobot-H1.mq5` y `EA/LmRobot-M1.mq5`: calcular el estado en cada refresco y pasarlo al panel.
- `tests/TestRunner.mq5`: cobertura de estados abierto/cerrado, fin de semana, filtro apagado y dirty flag.
- `docs/operacion.md`: describir las nuevas líneas del panel.
