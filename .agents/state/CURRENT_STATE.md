# Estado actual de EcoMix IA

Estado verificado el 27 de noviembre de 2026 en `fix/ecomix-h01c0-ml-timeout-errors`. H01-C0-S se aplicó sobre `4dfcb07`.

El [README](../../README.md) describe el producto y la operación local. El [SAD H05](../../docs/revisiones/SAD_v1.2_Revision_H05.md) documenta la arquitectura MVC y sus integraciones.

- **Pruebas funcionales locales (H01):** `H01-B1` (`10 PASS`, `0 FAIL`, `1 BLOCKED` resuelto en B2-A), `H01-B2-A` (`12 PASS`), `H01-B2-B` (`6 PASS`), `H01-B3-A` (`5 PASS`, `1 FAIL` resuelto en `H01-C0`) y regresión `H01-C0` (`6 PASS`: `ML-A02`..`ML-A06` + `ML-C0-01`) verificadas en navegador real y SQL Server sobre `EcomixIA_QA_H01B2`.
- **Corrección ML (`H01-C0-S`):** el HTTP 422 devuelve mensajes locales para los siete campos del DTO y un aviso genérico para campos desconocidos. La recertificación con mocks obtuvo `8 PASS`, `0 FAIL`, `0 BLOCKED`. Se confirmaron el `504` con un solo POST, la correlación y las predicciones a 7 y 28 días. Compilación `Debug|Any CPU` correcta.
- **Bases de datos LocalDB (`(LocalDb)\MSSQLLocalDB`):** `EcomixIA` (`4` usuarios, `10` materiales, `16` mezclas, `60` componentes, `10` auditorías) y `EcomixIA_Trial` (`4`, `10`, `16`, `60`, `8`) conservadas intactas; base QA aislada `EcomixIA_QA_H01B2` disponible (`8` perfiles de ensayo, `16` mezclas, `60` componentes, `38` auditorías).
- **Servicios externos:** correo en modo local (`SimulatedEmailService`); inferencia remota contra Azure Container Apps pendiente de autorización expresa en `H01-B3-B`.
- **Hallazgos pendientes (para `H01-C`):**
  - *Defectos:* imagen `404.3` en `/Content/images/carousel/01-innovacion-concreto.webp`; *mojibake* UTF-8 en `/Dashboard` y `/Admin/*`; enlace `Editar` visible en `/Materiales/Details/1` para `Registrado` (bloqueado en servidor); alerta `.alert` duplicada en `/Mezclas` tras duplicar/eliminar; desborde leve del badge `"Snapshot Verificado (D-09)"` a `1280px`.
  - *Mejoras de UX:* edición en línea de cantidades de componentes (hoy requiere `Quitar` + `Agregar`); vistas amigables para `403`/`404` estándar; ocultar `validation-summary` vacío; ajuste del navbar autenticado a `1280px`; añadir `<footer>` y enlace de privacidad en portada.
- El [resultado archivado de H05-R](../../tests/Test_Results_H05_Summary.json) registra 80/80 pruebas en LocalDB el 20 de noviembre de 2026; la publicación en Azure sigue pendiente según el [informe de preparación](../../docs/AZURE_DEPLOYMENT_READINESS.md).
