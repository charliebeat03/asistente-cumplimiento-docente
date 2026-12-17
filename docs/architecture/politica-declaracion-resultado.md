# Política de declaración del resultado de una afectación

## Distinción esencial
El vencimiento de las tres horas sin confirmación no prueba que la clase no se haya realizado. El estado resultante es «Sin confirmar en plazo».

Posteriormente, el profesor puede registrar explícitamente uno de estos resultados:
- **Se ejecutó:** la aplicación clasifica la notificación según la hora real en que se registra. Si el registro cae dentro del límite, es «Ejecutada en plazo»; si ocurre después, «Ejecutada fuera de plazo».
- **No se ejecutó:** pasa a «No ejecutada» por declaración expresa del profesor, nunca por un proceso automático que simplemente detecte el vencimiento.

## Marca temporal
La hora usada para clasificar la puntualidad es la hora real de registro en la aplicación (reportedAt). No se debe permitir que una hora retroactiva escrita manualmente convierta una notificación tardía en puntual.

## API de dominio
ConfirmationPolicy.classifyReportedOutcome recibe:
- plannedStart: inicio planificado de la afectación.
- reportedAt: fecha/hora real de registro de la declaración.
- wasExecuted: declaración explícita del profesor.

La función es pura y no persiste datos. La capa de datos deberá guardar el evento, su marca temporal y el estado resultante en una transacción, preservando historial.
