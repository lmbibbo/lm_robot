# Spec Delta

## MODIFIED Requirements

### Requirement: Panel de estado de canasta

El panel DEBE mostrar, por estrategia activa, la dirección de la canasta, el volumen total, el precio promedio ponderado, el próximo nivel de grid, el presupuesto de riesgo consumido, el resultado del día, el riesgo vivo usado para dimensionar, la modalidad de riesgo activa (`manual` o `auto`), los controles `+`/`-` que ajustan el riesgo en modo manual y un botón que alterna la modalidad en caliente. En modo `ALL` DEBE mostrar una fila por estrategia y una fila agregada, con un único control de riesgo para la instancia. Además DEBE mostrar, una vez por instancia, el estado de mercado del bróker y el estado de la ventana horaria del EA. El panel NO DEBE recalcular indicadores ni recrear objetos en cada tick.

#### Scenario: Actualización eficiente

- **WHEN** no cambió ningún valor relevante del panel
- **THEN** el panel no se redibuja

#### Scenario: Panel en modo portafolio

- **WHEN** `Strategy=ALL` y las tres estrategias tienen canastas abiertas
- **THEN** el panel muestra tres filas, una por estrategia, y una fila con el agregado

#### Scenario: Riesgo visible en modo manual

- **WHEN** el panel se dibuja con `RiskMode=Manual`
- **THEN** muestra el riesgo vivo con dos decimales y en porcentaje, la modalidad `(manual)`, los botones `-` y `+` habilitados según el rango y el botón de modo con la etiqueta `Modo: Manual`

#### Scenario: Riesgo visible en modo automático

- **WHEN** el panel se dibuja con `RiskMode=Auto`
- **THEN** muestra el riesgo automático con dos decimales y en porcentaje, la modalidad `(auto)`, los botones `-` y `+` atenuados y el botón de modo con la etiqueta `Modo: Auto`

#### Scenario: Riesgo manual fuera del rango operable

- **WHEN** el modo es manual y el riesgo vivo está fuera de 0.5–10, por ejemplo porque el input es 0.08
- **THEN** el panel muestra el valor, la leyenda de fuera de rango y los botones `-` y `+` permanecen deshabilitados

#### Scenario: Estado de mercado visible

- **WHEN** el panel se dibuja con el mercado del bróker abierto o cerrado
- **THEN** muestra una línea `Mercado: Abierto` o `Mercado: Cerrado` según corresponda

#### Scenario: Ventana del EA visible

- **WHEN** el panel se dibuja con el filtro de sesión habilitado
- **THEN** muestra una línea con el estado `Ventana EA: Abierta` o `Ventana EA: Cerrada` y la ventana configurada

#### Scenario: Filtro de sesión deshabilitado

- **WHEN** el panel se dibuja con `UseSessionFilter=false`
- **THEN** la línea de la ventana del EA indica que no hay filtro

#### Scenario: Estado de mercado en modo portafolio

- **WHEN** `Strategy=ALL` y el panel muestra varias filas de estrategia
- **THEN** el estado de mercado y la ventana del EA aparecen una sola vez para la instancia, no repetidos por fila

#### Scenario: Cambio de estado sin cambio de canasta

- **WHEN** el mercado del bróker o la ventana del EA cambia de estado sin que cambien las canastas ni el riesgo
- **THEN** el panel se redibuja para reflejar el nuevo estado
