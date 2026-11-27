# Estado actual de EcoMix IA

Línea base verificada el 27 de noviembre de 2026 en rama `master`. Último commit previo `cb224eb` (`[ahead 2]` respecto a `origin/master`), tras consolidar H01-A y H01-B1.

El [README](../../README.md) describe el producto y la operación local. El [SAD H05](../../docs/revisiones/SAD_v1.2_Revision_H05.md) documenta la arquitectura MVC y sus integraciones.

- **Pruebas funcionales locales (H01):** `H01-B1` (`10 PASS`, `0 FAIL`, `1 BLOCKED` resuelto en B2-A), `H01-B2-A` (`12 PASS`, `0 FAIL`, `0 BLOCKED`) y `H01-B2-B` (`6 PASS`, `0 FAIL`, `0 BLOCKED`) completadas en navegador real y SQL Server sobre `EcomixIA_QA_H01B2`, verificando autenticación, RBAC, aislamiento IDOR, CRUD de mezclas privadas, snapshots D-09 (`CAPTURADO`) y recalculo en `/Dashboard`.
- **Bases de datos LocalDB (`(LocalDb)\MSSQLLocalDB`):** `EcomixIA` (`4` usuarios, `10` materiales, `16` mezclas, `60` componentes, `10` auditorías) y `EcomixIA_Trial` (`4`, `10`, `16`, `60`, `8`) conservadas intactas; base QA aislada `EcomixIA_QA_H01B2` disponible (`8` perfiles de ensayo, `16` mezclas, `60` componentes, `22` auditorías).
- **Servicios externos:** correo en modo local (`SimulatedEmailService`); el cliente ML hacia Azure Container Apps queda pendiente de validación local (`H01-B3-A`) y remota autorizada (`H01-B3-B`).
- **Hallazgos pendientes (para `H01-C`):**
  - *Defectos:* imagen `404.3` en `/Content/images/carousel/01-innovacion-concreto.webp`; *mojibake* UTF-8 en `/Dashboard` y `/Admin/*`; enlace `Editar` visible en `/Materiales/Details/1` para `Registrado` (bloqueado en servidor); alerta `.alert` duplicada en `/Mezclas` tras duplicar/eliminar; desborde leve del badge `"Snapshot Verificado (D-09)"` a `1280px`.
  - *Mejoras de UX:* edición en línea de cantidades de componentes (hoy requiere `Quitar` + `Agregar`); vistas amigables para `403`/`404` estándar; ocultar `validation-summary` vacío; ajuste del navbar autenticado a `1280px`; añadir `<footer>` y enlace de privacidad en portada.
- El [resultado archivado de H05-R](../../tests/Test_Results_H05_Summary.json) registra 80/80 pruebas en LocalDB el 20 de noviembre de 2026; la publicación en Azure sigue pendiente según el [informe de preparación](../../docs/AZURE_DEPLOYMENT_READINESS.md).
