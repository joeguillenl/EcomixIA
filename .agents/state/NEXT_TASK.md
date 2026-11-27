# Próxima tarea

**Pendiente de autorización · H01-B3-A — Validación local del simulador ML.** Verificar formularios, restricciones, preparación de datos, mensajes de validación y tratamiento de errores de `/Mezclas/Simulador` en entorno local (`EcomixIA_QA_H01B2`), sin consumir servicios Azure.

Usa la [matriz de trazabilidad H05](../../docs/auditoria/Matriz_Trazabilidad_H05.md) como referencia. La inferencia real contra Azure ML queda reservada para **H01-B3-B** (pendiente de autorización expresa) y las correcciones de hallazgos UI/UX se realizarán posteriormente en **H01-C**.

## Criterios de aceptación

- Verificar carga de `/Mezclas/Simulador`, validaciones de rango/campos requeridos en cliente y servidor y ausencia de errores de consola/red locales.
- Comprobar precarga segura desde mezcla propia vs rechazo `Safe Denial` (D-01/D-08) al intentar precargar una mezcla ajena o sin propietario.
- Verificar manejo controlado de errores/timeouts locales sin emitir solicitudes facturables al endpoint remoto de Azure ML ni alterar código fuente ni bases originales.
