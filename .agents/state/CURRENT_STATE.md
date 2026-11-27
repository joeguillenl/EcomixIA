# Estado actual de EcoMix IA

Línea base verificada el 27 de noviembre de 2026 en rama `master`. Último commit local `05d5f51` (1 commit por delante de `origin/master`), tras consolidar los documentos de agentes sobre `1c751ee`.

El [README](../../README.md) describe el producto y la operación local. El [SAD H05](../../docs/revisiones/SAD_v1.2_Revision_H05.md) documenta la arquitectura MVC y sus integraciones.

- Compilación `Debug|Any CPU` exitosa (`0` errores, `0` advertencias) y arranque local verificado en IIS Express (`https://localhost:44357/` con `GET /` en `200 OK` y redirección de `/Materiales` a login para anónimos según D-02).
- Base de datos `EcomixIA` conectada y `ONLINE` en `(LocalDb)\MSSQLLocalDB` (`10` materiales, `16` mezclas, `10` eventos de auditoría, `2` roles y `4` cuentas de prueba registradas).
- Correo configurado por defecto con `SimulatedEmailService` para desarrollo local. La activación y validación de un proveedor SMTP/HTTP real siguen pendientes.
- El cliente HTTP de inferencia ML apunta a Azure Container Apps y tiene clave configurada en `Web.Secrets.config`; su disponibilidad viva en servicio externo sigue pendiente de verificación autorizada.
- El [resultado archivado de H05-R](../../tests/Test_Results_H05_Summary.json) registra 80/80 pruebas en LocalDB el 20 de noviembre de 2026.
- La publicación web en Azure sigue pendiente. El [informe de preparación](../../docs/AZURE_DEPLOYMENT_READINESS.md) usa un presupuesto histórico de USD 20 al mes. La planificación futura debe evaluar el objetivo de USD 10 con una suscripción de estudiante.
