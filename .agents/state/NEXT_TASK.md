# Próxima tarea

**Pendiente de autorización · H01-B3-B — Verificación controlada de inferencia en Azure ML.** Ejecutar una validación acotada del simulador `/Mezclas/Simulador` contra el endpoint real de Azure Container Apps (1 caso canónico y 1 caso de restricción de dominio `422`), midiendo latencia de arranque en frío, código HTTP y manejo de errores sin reintentos duplicados.

H01-C0-S completó la recertificación local con 8 de 8 casos aprobados. Antes de iniciar H01-B3-B, confirmar la autorización expresa y el uso controlado del endpoint Azure bajo el presupuesto D-06. Los hallazgos generales de UI/UX quedan reservados para **H01-C**.

## Criterios de aceptación

- Verificar respuesta real `200 OK` de Azure ML en una dosificación válida, con métricas MPa, ratios y metadatos reales.
- Verificar rechazo controlado `422` o timeout `504` sin duplicación de solicitudes ni exposición de claves o URLs privadas.
- Registrar latencia, código HTTP y evidencias en `EcomixIA_QA_H01B2` manteniendo intactas `EcomixIA` y `EcomixIA_Trial`.
