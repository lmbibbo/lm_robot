# Plan — Backtest LmRobot-M1, enero 2024

Estado: **pendiente** (guardado el 2026-11-13, se retoma el 2026-11-14).
Objetivo: medir la instancia M1 con su perfil por defecto sobre AUDCAD, enero 2024,
y contrastar la impresión de que "da muy poca ganancia".

## 1. Qué se va a correr

| Parámetro | Valor |
|---|---|
| Expert | `lm_robot\EA\LmRobot-M1` (defaults del código, sin `.set`) |
| Símbolo / período | `AUDCAD`, gráfico `M1` |
| Rango | `2024.01.01` → `2024.02.01` |
| Depósito / divisa / apalancamiento | 10.000 USD, 1:100 |
| Modelo | `Model=0` (Every tick) — a confirmar contra `Model=2` |
| Estrategia | `Strategy=ALL` (3 slots, una cuenta) |
| Ejecución | `ExecutionMode=0`, `Visual=0`, `ShutdownTerminal=1` |
| Reporte | `lm_robot_m1_jan2024.htm` |

Perfil M1 (defaults de `EA/LmRobot-M1.mq5`): señal/RSI en M1, ATR H1,
`RiskPct=1.0` con `RiskMode=AUTO` (`AutoRiskMaxPct=2.0`), `SlPips=30`,
`TpPips=8`, `GridStepPips=8`, `MaxGridSteps=8`, `LotMultiplier=1.4`,
`MaxBasketLossPct=20`, `DailyLossLimitPct=6`, `EntryCooldownSeconds=1800`,
sesión 8–17, `MaxSpreadPips=3`, `MaxAtrPips=15`, `MagicNumber=202611040`.

## 2. Evidencia disponible (test Q1 ya corrido el 2026-11-13 18:43)

Corrida manual previa: `2024.01.01 → 2024.04.01`, `Model=2` (Open prices only,
"OnTick executed on the bar begin only"), AUDCAD M1, 10.000 USD.

| Métrica | Valor |
|---|---:|
| Net | **−2.073,78** |
| Balance final | 7.926,22 (−20,74 %) |
| DD máximo (equidad) | 50,19 % |
| Órdenes / cierres | 559 / 346 |
| Pasos de grid máx. | 3 |
| Días con límite diario tocado | 14 |
| `limits_respected` / `aggregate_respected` | SI / SI |

Atribución por estrategia:

| Estrategia | Net | DD máx. | Vol. máx. |
|---|---:|---:|---:|
| Scalper Pro | −1.726,78 | 2.534,11 | 2,00 |
| Fibonacci Focus | +782,79 | 1.773,31 | 2,00 |
| TrendMaster | −1.129,79 | 2.434,48 | 2,00 |

Corte de enero (CSV diario de esa misma corrida): la equidad pasa de
**10.000 a 7.191,32 (−28,1 %)** entre el 2024-01-02 y el cierre del 2024-01-31,
con 8 días tocando el guard del 6 % (03, 05, 17, 19, 23, 24, 26 y 31 de enero).

> Conclusión provisional: en enero el problema no es "poca ganancia", es una
> **pérdida fuerte**. El test de enero solo debe confirmar el signo, el DD y
> cuánto pesa el modelo de ejecución (`Model=2` vs Every tick).

## 3. Bloqueo actual

MT5 (FBS) está abierto (`terminal64.exe`), y MT5 no permite lanzar otro test por
línea de comandos mientras la instancia corre: el segundo proceso sale de
inmediato sin generar reporte. Hace falta cerrar el terminal antes de lanzar.

El `.ini` ya está preparado en:

```
C:\Users\palob\AppData\Roaming\MetaQuotes\Terminal\776D2ACDFA4F66FAF3C8985F75FA9FF6\run_M1_202401.ini
```

Copia versionada en el repo: `reportes/sets/mt5/run_M1_202401.ini`.

## 4. Pasos para retomar

1. Confirmar que se puede cerrar MT5 (hay cuenta demo con posiciones abiertas;
   las posiciones viven en el servidor y no se pierden al cerrar el cliente).
2. Recompilar la instancia (ya compila 0 errores / 0 warnings):
   ```
   powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Source EA\LmRobot-M1.mq5
   ```
3. Lanzar el test:
   ```
   & 'C:\Program Files\FBS MetaTrader 5\terminal64.exe' /config:'C:\Users\palob\AppData\Roaming\MetaQuotes\Terminal\776D2ACDFA4F66FAF3C8985F75FA9FF6\run_M1_202401.ini'
   ```
   Debe terminar solo (`ShutdownTerminal=1`, ~5–30 s para un mes M1).
4. Leer resultados:
   - Reporte: `<datos>\lm_robot_m1_jan2024.htm`
   - Log del tester: `<datos>\Tester\logs\<fecha>.log`
   - CSV de resumen y diario: `...\Terminal\Common\Files\lm_robot_run_Portafolio_ALL_AUDCAD_M1_<timestamp>.csv`
5. Repetir con `Model=2` (Open prices only) para aislar el efecto del modelo.

## 5. Qué evaluar en el resultado

- Signo y magnitud del net de enero; comparar con el corte enero del Q1 (−28,1 %).
- PF, número de trades y volumen operado.
- `limits_respected`, `aggregate_respected`, días con `daily_limit_hits`.
- Atribución por magic: ¿Scalper sigue siendo el lastre?
- Canastas por día vs `EntryCooldownSeconds=1800`: ¿el cooldown corta de más o
  de menos?
- Coste del spread con `TpPips=8` y `MaxSpreadPips=3` (~37 % del objetivo).
- Diferencia `Model=0` vs `Model=2` (sensibilidad a la ejecución intrabar).

## 6. Variantes previstas (después del baseline)

1. Una estrategia por corrida (`Strategy=1/2/3`) para aislar el motor.
2. `TpPips` 8 → 12/15 y `GridStepPips` 8 → 12.
3. `EntryCooldownSeconds` 1800 → 900 y 3600.
4. `RiskPct` 1.0 vs 0.5 con el mismo resto del perfil.
5. Repetir enero en H1 con la referencia (`LmRobot-H1`) como control.

## 7. Entorno

- Terminal: FBS MetaTrader 5, datos en `...\Terminal\776D2ACDFA4F66FAF3C8985F75FA9FF6`.
- Histórico AUDCAD M1 disponible desde 2023-01; ticks reales solo desde 2024-09.
  Para enero 2024 el "Every tick" es sintético (generado desde M1).
- OpenSpec: `openspec/specs/backtest-harness` describe el harness de métricas.
