# Spec Delta

## ADDED Requirements

### Requirement: Estado de mercado del bróker

El sistema DEBE exponer si el símbolo admite operaciones en el momento actual, combinando la conexión del terminal, los permisos de trading de la cuenta y del terminal, el modo de trading del símbolo y su horario de sesión de trading. El cálculo DEBE usar la hora del servidor de trading y NO DEBE enviar órdenes ni modificar posiciones.

#### Scenario: Sesión de trading abierta

- **WHEN** el terminal está conectado, la cuenta y el terminal permiten operar, el símbolo tiene modo de trading habilitado y la hora del servidor cae dentro de una sesión de trading del día
- **THEN** el estado de mercado del bróker es abierto

#### Scenario: Fuera del horario del símbolo

- **WHEN** la hora del servidor está fuera de todas las sesiones de trading del día, por ejemplo en fin de semana
- **THEN** el estado de mercado del bróker es cerrado

#### Scenario: Sesión que cruza la medianoche

- **WHEN** el símbolo declara una sesión cuyo inicio es mayor que su fin, por ejemplo de 22 a 06
- **THEN** el estado es abierto para las horas posteriores al inicio y para las anteriores al fin, y cerrado en el resto

#### Scenario: Terminal desconectado o sin permiso

- **WHEN** el terminal no está conectado, la cuenta no permite operar o el trading automático está deshabilitado
- **THEN** el estado de mercado del bróker es cerrado

#### Scenario: Símbolo no operable

- **WHEN** el modo de trading del símbolo está deshabilitado o solo permite cerrar posiciones
- **THEN** el estado de mercado del bróker es cerrado

### Requirement: Estado de la ventana horaria del EA

El sistema DEBE exponer si el filtro de sesión del EA permite abrir entradas, informando si el filtro está habilitado y su ventana configurada. El estado DEBE usar la misma regla que decide las entradas y NO DEBE alterar la gestión de posiciones abiertas.

#### Scenario: Filtro deshabilitado

- **WHEN** `UseSessionFilter` es falso
- **THEN** la ventana del EA se informa como abierta, sin importar la hora

#### Scenario: Dentro de la ventana

- **WHEN** el filtro está habilitado y la hora del servidor cae dentro de `SessionStartHour`–`SessionEndHour`
- **THEN** la ventana del EA se informa como abierta

#### Scenario: Fuera de la ventana

- **WHEN** el filtro está habilitado y la hora del servidor cae fuera de `SessionStartHour`–`SessionEndHour`
- **THEN** la ventana del EA se informa como cerrada

#### Scenario: Ventana que cruza la medianoche

- **WHEN** el filtro está habilitado con una ventana cuyo inicio es mayor que su fin
- **THEN** la ventana se informa como abierta en las horas que cruzan la medianoche y cerrada en el resto
